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

/// The clock the start/sign-in purchase check is throttled by.
final entitlementClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Minimum time between two start/sign-in purchase checks per account. The
/// check asks the server to read the user's purchases from RevenueCat, so
/// it should not run on every app open. Six hours is a few times a day at
/// most: a plan granted outside the app (by us, or on another device when
/// the store webhook was missed) shows up on the next open of the day, and
/// the cheap plain refresh still runs on every start and every return to
/// the app. Restore stays as the manual way.
const Duration kEntitlementCheckInterval = Duration(hours: 6);

/// Refreshes the AI quota whenever the app comes back to the foreground.
/// Watched once by the app root.
final aiEntitlementResumeRefreshProvider = Provider<void>((ref) {
  final listener = AppLifecycleListener(
    onResume: () =>
        unawaited(ref.read(aiEntitlementProvider.notifier).refresh()),
  );
  ref.onDispose(listener.dispose);
});

class AiEntitlementController extends AsyncNotifier<AiEntitlement?> {
  String? _uid;

  @override
  Future<AiEntitlement?> build() async {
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

  bool _checking = false;

  /// Asks the server to read this user's purchases now, so Pro granted by
  /// the server or by RevenueCat shows without tapping Restore. Runs at most
  /// once per [kEntitlementCheckInterval] per account (the last time is kept
  /// next to the cached plan), and never twice at once. Returns whether a
  /// check was due; the value is then already refreshed. A failed check
  /// (offline, older server) falls back to a plain refresh and is tried
  /// again next time.
  Future<bool> syncIfDue() async {
    final uid = _uid;
    if (uid == null || _checking) {
      return false;
    }
    final repository = ref.read(aiEntitlementRepositoryProvider);
    final now = ref.read(entitlementClockProvider)();
    _checking = true;
    try {
      DateTime? last;
      try {
        last = await repository.lastChecked(uid);
      } catch (_) {
        last = null;
      }
      if (last != null) {
        final age = now.difference(last);
        if (!age.isNegative && age < kEntitlementCheckInterval) {
          return false;
        }
      }
      try {
        final fresh = await repository.sync(uid);
        await repository.markChecked(uid, now);
        if (ref.mounted && _uid == uid) {
          state = AsyncData(fresh);
        }
      } catch (_) {
        await refresh();
      }
      return true;
    } finally {
      _checking = false;
    }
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
  /// after the store webhook. Falls back to a plain [refresh] when the
  /// server cannot (offline, or a server without purchase sync).
  Future<void> syncPurchase() async {
    final uid = _uid;
    if (uid == null) {
      return;
    }
    try {
      final fresh = await ref.read(aiEntitlementRepositoryProvider).sync(uid);
      if (ref.mounted && _uid == uid) {
        state = AsyncData(fresh);
      }
    } catch (_) {
      await refresh();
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
  /// [entitlementPollDelaysProvider] between tries. The first try is a
  /// purchase sync ([syncPurchase]); later ones poll, for when the server
  /// could not sync and the webhook has to arrive. Returns whether it did.
  Future<bool> refreshUntil(bool Function(AiEntitlement value) done) async {
    var first = true;
    for (final delay in ref.read(entitlementPollDelaysProvider)) {
      if (delay > Duration.zero) {
        await Future<void>.delayed(delay);
      }
      if (!ref.mounted) {
        return false;
      }
      if (first) {
        first = false;
        await syncPurchase();
      } else {
        await refresh();
      }
      final value = state.asData?.value;
      if (value != null && done(value)) {
        return true;
      }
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
