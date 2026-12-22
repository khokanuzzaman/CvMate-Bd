import 'dart:async';

import 'package:careermatebd/features/auth/presentation/controllers/auth_session_provider.dart';
import 'package:careermatebd/shared/services/entitlement/ai_entitlement.dart';
import 'package:careermatebd/shared/services/entitlement/ai_entitlement_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The signed-in user's AI quota, or null when unknown (signed out, or the
/// server was never reached on this device). Shows the cached value first,
/// then refreshes from the server.
final aiEntitlementProvider =
    AsyncNotifierProvider<AiEntitlementController, AiEntitlement?>(
      AiEntitlementController.new,
    );

/// How long to wait between entitlement checks after a purchase: the store
/// confirms on the device before RevenueCat's webhook reaches the server, so
/// the new plan shows up a few seconds later (about 15 s in total here).
final entitlementPollDelaysProvider = Provider<List<Duration>>((ref) {
  return const [
    Duration.zero,
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 3),
    Duration(seconds: 4),
    Duration(seconds: 5),
  ];
});

/// Whether Firebase is up. False in widget tests, where nobody is signed in.
final entitlementFirebaseReadyProvider = Provider<bool>(
  (ref) => Firebase.apps.isNotEmpty,
);

/// How long to wait before trying a failed purchase check again. After the
/// last one the app waits for the next resume or start.
final entitlementRetryDelaysProvider = Provider<List<Duration>>((ref) {
  return const [
    Duration(seconds: 30),
    Duration(minutes: 2),
    Duration(minutes: 10),
  ];
});

/// The clock the start/sign-in purchase check is throttled by.
final entitlementClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Minimum time between two successful start/sign-in/resume purchase checks
/// per account; a failed check does not count. The check asks the server to
/// read the user's purchases from RevenueCat, so it should not run on every
/// app open. Six hours is a few times a day at most: a plan granted outside the app (by us, or on another device when
/// the store webhook was missed) shows up on the next open of the day, and
/// the cheap plain refresh still runs on every start and every return to
/// the app. A purchase or restore always checks, whatever this says.
const Duration kEntitlementCheckInterval = Duration(hours: 6);

/// Refreshes the plan and AI quota whenever the app comes back to the
/// foreground ([AiEntitlementController.onAppResumed]). Watched once by the
/// app root.
final aiEntitlementResumeRefreshProvider = Provider<void>((ref) {
  final listener = AppLifecycleListener(
    onResume: () =>
        unawaited(ref.read(aiEntitlementProvider.notifier).onAppResumed()),
  );
  ref.onDispose(listener.dispose);
});

class AiEntitlementController extends AsyncNotifier<AiEntitlement?> {
  String? _uid;

  Timer? _retryTimer;
  int _retries = 0;

  @override
  Future<AiEntitlement?> build() async {
    ref.onDispose(_stopRetrying); // Signed out, or another user.
    if (!ref.watch(entitlementFirebaseReadyProvider)) {
      return null; // No Firebase (widget tests): nobody is signed in.
    }
    final uid = ref.watch(currentAuthUserProvider.select((user) => user?.uid));
    _uid = uid;
    if (uid == null) {
      return null;
    }
    final repository = ref.read(aiEntitlementRepositoryProvider);
    AiEntitlement? cached;
    try {
      cached = await repository.cached(uid);
    } catch (_) {
      cached = null;
    }
    if (cached != null) {
      // Show the cached value now; the server value replaces it shortly.
      Future.microtask(_openingCheck);
      return cached;
    }
    try {
      return await repository.fetch(uid);
    } catch (_) {
      return null;
    } finally {
      Future.microtask(syncIfDue);
    }
  }

  /// This runs on app start and on every sign-in (the build re-runs when the
  /// signed-in user changes): a purchase check when one is due, else a plain
  /// refresh.
  Future<void> _openingCheck() async {
    if (!await syncIfDue()) {
      await refresh();
    }
  }

  /// The app came back to the foreground: a purchase check when one is due
  /// (which it is after a failed one), else a plain refresh.
  Future<void> onAppResumed() {
    _stopRetrying(); // Trying now; the waits start over if this fails.
    return _openingCheck();
  }

  bool _checking = false;

  /// Asks the server to read this user's purchases now, so Pro granted by
  /// the server or by RevenueCat shows without tapping Restore. Runs at most
  /// once per [kEntitlementCheckInterval] per account (the last successful
  /// time is kept next to the cached plan), and never twice at once. Returns
  /// whether a check was due; the value is then already refreshed. A failed
  /// check does not start the interval: see [_syncPurchases].
  Future<bool> syncIfDue() async {
    final uid = _uid;
    if (uid == null || _checking) {
      return false;
    }
    final now = ref.read(entitlementClockProvider)();
    _checking = true;
    try {
      DateTime? last;
      try {
        last = await ref.read(aiEntitlementRepositoryProvider).lastChecked(uid);
      } catch (_) {
        last = null;
      }
      if (last != null) {
        final age = now.difference(last);
        if (!age.isNegative && age < kEntitlementCheckInterval) {
          return false;
        }
      }
      await _syncPurchases(uid);
      return true;
    } finally {
      _checking = false;
    }
  }

  /// One purchase check. Only when the server really read the purchases does
  /// it count as done and start [kEntitlementCheckInterval]. Otherwise
  /// (offline, server error, RevenueCat unreachable) it is tried again after
  /// [entitlementRetryDelaysProvider], and on the next resume or start.
  Future<bool> _syncPurchases(String uid) async {
    final repository = ref.read(aiEntitlementRepositoryProvider);
    final now = ref.read(entitlementClockProvider)();
    var synced = false;
    try {
      final result = await repository.sync(uid);
      synced = result.synced;
      if (ref.mounted && _uid == uid) {
        state = AsyncData(result.value);
      }
    } catch (_) {
      await refresh();
    }
    if (synced) {
      try {
        await repository.markChecked(uid, now);
      } catch (_) {
        // Best-effort: without it the next start simply checks again.
      }
    }
    if (ref.mounted && _uid == uid) {
      synced ? _stopRetrying() : _retryLater();
    }
    return synced;
  }

  void _retryLater() {
    final delays = ref.read(entitlementRetryDelaysProvider);
    if (_retryTimer != null || _retries >= delays.length) {
      return;
    }
    _retryTimer = Timer(delays[_retries++], () {
      _retryTimer = null;
      unawaited(syncIfDue());
    });
  }

  void _stopRetrying() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _retries = 0;
  }

  /// Fetches the current value. Keeps the old one when the server is
  /// unreachable.
  Future<void> refresh() async {
    final uid = _uid;
    if (uid == null) {
      return;
    }
    try {
      final fresh = await ref.read(aiEntitlementRepositoryProvider).fetch(uid);
      if (ref.mounted && _uid == uid) {
        state = AsyncData(fresh);
      }
    } catch (_) {
      // Offline or server error: the cached value stays on screen.
    }
  }

  /// Right after a purchase or restore: asks the server to sync the purchase
  /// from RevenueCat and shows the result, so Pro appears at once instead of
  /// after the store webhook. Ignores [kEntitlementCheckInterval], and
  /// reopens it first, so a sync that fails here (or an app closed half-way)
  /// is made up for by the retries and the next resume or start. Returns
  /// whether the server read the purchases; when it could not, the value is a
  /// plain [refresh].
  Future<bool> syncPurchase() async {
    final uid = _uid;
    if (uid == null) {
      return false;
    }
    await _reopenCheck(uid);
    return _syncPurchases(uid);
  }

  Future<void> _reopenCheck(String uid) async {
    try {
      await ref.read(aiEntitlementRepositoryProvider).forgetChecked(uid);
    } catch (_) {
      // Best-effort, like the cache.
    }
  }

  /// The current value, waiting for the first load. Null when unknown.
  Future<AiEntitlement?> current() async {
    try {
      return await future;
    } catch (_) {
      return null;
    }
  }

  /// Refreshes until [done] holds for the server's value, waiting
  /// [entitlementPollDelaysProvider] between tries. Each try is a purchase
  /// sync ([syncPurchase]) until the server has read the purchases once;
  /// later ones poll, for when the store or the webhook is still behind.
  /// Returns whether it did. When it did not, the purchase is still missing,
  /// so the check stays due.
  Future<bool> refreshUntil(bool Function(AiEntitlement value) done) async {
    var synced = false;
    for (final delay in ref.read(entitlementPollDelaysProvider)) {
      if (delay > Duration.zero) {
        await Future<void>.delayed(delay);
      }
      if (!ref.mounted) {
        return false;
      }
      if (synced) {
        await refresh();
      } else {
        synced = await syncPurchase();
      }
      final value = state.asData?.value;
      if (value != null && done(value)) {
        return true;
      }
    }
    final uid = _uid;
    if (uid != null && ref.mounted) {
      await _reopenCheck(uid);
      _retryLater();
    }
    return false;
  }

  /// Binds one purchased export unlock to [cvId]. True when the CV is (now)
  /// unlocked; false when no unlock is left, offline or signed out.
  Future<bool> claimExportUnlock(String cvId) async {
    final uid = _uid;
    final current = await this.current();
    if (uid == null || current == null) {
      return false;
    }
    if (current.hasUnlocked(cvId)) {
      return true;
    }
    try {
      final updated = await ref
          .read(aiEntitlementRepositoryProvider)
          .claimExportUnlock(uid, cvId, current);
      if (updated == null) {
        return false;
      }
      if (ref.mounted && _uid == uid) {
        state = AsyncData(updated);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Applies `remainingActions` from an AI response without another request.
  Future<void> applyRemaining(int remaining) async {
    final uid = _uid;
    final current = state.asData?.value;
    if (uid == null) {
      return;
    }
    if (current == null) {
      await refresh();
      return;
    }
    final updated = current.withActionsLeft(remaining);
    state = AsyncData(updated);
    try {
      await ref.read(aiEntitlementRepositoryProvider).saveCached(uid, updated);
    } catch (_) {
      // The cache is best-effort.
    }
  }
}
