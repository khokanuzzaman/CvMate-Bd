import 'dart:async';

import 'package:careermatebd/features/feedback/data/feedback_repository.dart';
import 'package:careermatebd/features/subscription/data/paywall_exit_store.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final paywallExitSurveyProvider = Provider<PaywallExitSurvey>((ref) {
  return PaywallExitSurvey(
    store: ref.watch(paywallExitStoreProvider),
    analytics: ref.watch(analyticsServiceProvider),
    feedback: ref.watch(feedbackRepositoryProvider),
  );
});

/// The optional "why are you leaving?" sheet when the paywall is closed
/// without a purchase: at most once every [minGap]. The reason goes to
/// analytics (`paywall_exit_reason`); the optional note goes to feedback.
class PaywallExitSurvey {
  PaywallExitSurvey({
    required this.store,
    required this.analytics,
    required this.feedback,
    DateTime Function()? now,
    this.minGap = const Duration(days: 3),
  }) : _now = now ?? DateTime.now;

  final PaywallExitStore store;
  final AnalyticsService analytics;
  final FeedbackRepository feedback;
  final DateTime Function() _now;
  final Duration minGap;

  /// True at most once every [minGap]; asking also records it, so closing
  /// the sheet without an answer counts too.
  Future<bool> claimTurn() async {
    try {
      if (!store.isAvailable) {
        return false;
      }
      final last = await store.lastAskedAt();
      final now = _now();
      if (last != null && now.difference(last) < minGap) {
        return false;
      }
      await store.setLastAskedAt(now);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Logs the reason; sends a non-empty [note] as feedback. Never throws.
  Future<void> submit({
    required PaywallExitReason reason,
    required PaywallSource source,
    String note = '',
  }) async {
    unawaited(analytics.log(AnalyticsEvent.paywallExitReason(reason, source)));
    final text = note.trim();
    if (text.isEmpty) {
      return;
    }
    try {
      await feedback.send(
        FeedbackSubmission(
          category: FeedbackCategory.other,
          message: 'Paywall exit (${reason.wire}, ${source.wire}): $text',
          allowReply: false,
        ),
      );
    } catch (_) {
      // Optional; a failed send must not get in the user's way.
    }
  }
}
