import 'dart:async';

import 'package:careermatebd/features/feedback/data/feedback_repository.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/survey/next_feature_survey_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final nextFeatureSurveyProvider = Provider<NextFeatureSurvey>((ref) {
  return NextFeatureSurvey(
    store: ref.watch(nextFeatureSurveyStoreProvider),
    analytics: ref.watch(analyticsServiceProvider),
    feedback: ref.watch(feedbackRepositoryProvider),
  );
});

/// The one-time "What should CvMate do next?" survey: due after the 3rd
/// successful export or 7 days after this device first checked it, shown
/// once ever. The vote goes to analytics (`next_feature_vote`); the
/// optional note goes to feedback.
class NextFeatureSurvey {
  NextFeatureSurvey({
    required this.store,
    required this.analytics,
    required this.feedback,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const int exportsBeforeAsking = 3;
  static const Duration daysBeforeAsking = Duration(days: 7);

  final NextFeatureSurveyStore store;
  final AnalyticsService analytics;
  final FeedbackRepository feedback;
  final DateTime Function() _now;

  /// True once, when the survey is due; it is then marked as shown.
  Future<bool> claimTurn() async {
    try {
      var record = await store.load();
      if (record == null || record.shown) {
        return false;
      }
      final now = _now();
      if (record.firstSeenAt == null) {
        record = record.copyWith(firstSeenAt: now);
        await store.save(record);
      }
      final due =
          record.exports >= exportsBeforeAsking ||
          now.difference(record.firstSeenAt!) >= daysBeforeAsking;
      if (!due) {
        return false;
      }
      await store.save(record.copyWith(shown: true));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Logs the vote; sends a non-empty [note] as feedback. Never throws.
  Future<void> submit(NextFeatureChoice choice, {String note = ''}) async {
    unawaited(analytics.log(AnalyticsEvent.nextFeatureVote(choice)));
    final text = note.trim();
    if (text.isEmpty) {
      return;
    }
    try {
      await feedback.send(
        FeedbackSubmission(
          category: FeedbackCategory.other,
          message: 'Next feature vote (${choice.wire}): $text',
          allowReply: false,
        ),
      );
    } catch (_) {
      // Optional; a failed send must not get in the user's way.
    }
  }
}
