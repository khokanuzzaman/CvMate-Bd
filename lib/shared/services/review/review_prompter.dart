import 'dart:async';

import 'package:careermatebd/app/constants/app_links.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/review/prompt_session.dart';
import 'package:careermatebd/shared/services/review/review_prompt_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';

/// The platform rating calls. [InAppReviewPlatform] in the app; tests fake.
abstract class ReviewPlatform {
  Future<bool> isAvailable();

  /// Asks iOS / Android to show its rating sheet. The OS decides whether it
  /// actually appears (iOS: at most 3 times a year) and never tells us.
  Future<void> requestReview();

  /// Opens the App Store page (Settings > Rate CvMate).
  Future<void> openStoreListing();
}

class InAppReviewPlatform implements ReviewPlatform {
  const InAppReviewPlatform();

  @override
  Future<bool> isAvailable() => InAppReview.instance.isAvailable();

  @override
  Future<void> requestReview() => InAppReview.instance.requestReview();

  @override
  Future<void> openStoreListing() =>
      InAppReview.instance.openStoreListing(appStoreId: AppLinks.appStoreId);
}

final reviewPlatformProvider = Provider<ReviewPlatform>((ref) {
  return const InAppReviewPlatform();
});

final reviewPrompterProvider = Provider<ReviewPrompter>((ref) {
  return ReviewPrompter(
    store: ref.watch(reviewPromptStoreProvider),
    platform: ref.watch(reviewPlatformProvider),
    analytics: ref.watch(analyticsServiceProvider),
    session: ref.watch(promptSessionProvider),
  );
});

/// When CvMate asks for a rating. Only at success moments (the 2nd and later
/// successful export, or applying an AI result to a CV), at most once every
/// [minGap], never in the first launch, never in a launch that had an error
/// ([recordError]), never within [quietAfterSetback] of the paywall and
/// never in a launch that showed the satisfaction prompt or the Home
/// "What would make CvMate better?" card ([PromptSession]).
/// Everyone is asked the same way: there is no "Do you like CvMate?"
/// pre-question (no review gating).
class ReviewPrompter {
  ReviewPrompter({
    required this.store,
    required this.platform,
    required this.analytics,
    PromptSession? session,
    DateTime Function()? now,
    this.minGap = const Duration(days: 60),
    this.quietAfterSetback = const Duration(minutes: 10),
  }) : session = session ?? PromptSession(),
       _now = now ?? DateTime.now;

  final ReviewPromptStore store;
  final ReviewPlatform platform;
  final AnalyticsService analytics;
  final PromptSession session;
  final DateTime Function() _now;
  final Duration minGap;
  final Duration quietAfterSetback;

  /// Exports needed before an export may ask.
  static const int exportsBeforeAsking = 2;

  /// In memory on purpose: a setback or an error only matters for this
  /// launch.
  DateTime? _lastSetbackAt;
  bool _hadError = false;

  /// A success that could not ask yet because a share sheet may still be
  /// on screen; the next success moment asks instead.
  ReviewTrigger? _deferred;
  bool _launchCounted = false;

  /// Once per app launch.
  Future<void> recordLaunch() async {
    if (_launchCounted) {
      return;
    }
    _launchCounted = true;
    await _update((record) => record.copyWith(launches: record.launches + 1));
  }

  /// The paywall: no rating request for a while.
  void recordSetback() => _lastSetbackAt = _now();

  /// A failed AI action or export: no rating request for the rest of this
  /// launch.
  void recordError() {
    _hadError = true;
    _deferred = null;
  }

  /// [openedShareSheet]: the export ended in the system share sheet, which
  /// `Printing.sharePdf` leaves open after it returns. A rating request then
  /// would appear over the sheet, so it waits for the next success moment.
  Future<void> onExportSucceeded({bool openedShareSheet = false}) async {
    final record = await _update(
      (record) =>
          record.copyWith(successfulExports: record.successfulExports + 1),
    );
    if (record == null || record.successfulExports < exportsBeforeAsking) {
      return;
    }
    if (openedShareSheet) {
      _deferred = ReviewTrigger.export;
      return;
    }
    await _maybeRequest(ReviewTrigger.export);
  }

  /// The user applied an AI result to a CV (tailored copy saved, a
  /// suggestion applied). Also asks for an export that was deferred.
  Future<void> onAiResultApplied() =>
      _maybeRequest(_deferred ?? ReviewTrigger.aiApplied);

  /// Settings > Rate CvMate: always allowed, it is the user's own tap.
  Future<void> openStoreListing() => platform.openStoreListing();

  Future<bool> _allowed(ReviewPromptRecord record) async {
    final now = _now();
    if (record.launches < 2 ||
        _hadError ||
        session.has(PromptKind.csat) ||
        session.has(PromptKind.feedbackAsk)) {
      return false;
    }
    final last = record.lastRequestedAt;
    if (last != null && now.difference(last) < minGap) {
      return false;
    }
    final setback = _lastSetbackAt;
    if (setback != null && now.difference(setback) < quietAfterSetback) {
      return false;
    }
    return platform.isAvailable();
  }

  Future<void> _maybeRequest(ReviewTrigger trigger) async {
    _deferred = null;
    try {
      final record = await store.load();
      if (!await _allowed(record)) {
        return;
      }
      await store.save(record.copyWith(lastRequestedAt: _now()));
      session.recordShown(PromptKind.rating);
      unawaited(analytics.log(AnalyticsEvent.reviewPromptRequested(trigger)));
      await platform.requestReview();
    } catch (_) {
      // A rating request must never get in the user's way.
    }
  }

  Future<ReviewPromptRecord?> _update(
    ReviewPromptRecord Function(ReviewPromptRecord record) change,
  ) async {
    try {
      final next = change(await store.load());
      await store.save(next);
      return next;
    } catch (_) {
      return null;
    }
  }
}
