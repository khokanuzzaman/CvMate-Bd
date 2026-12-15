import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/shared/services/ai/last_ai_failure.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';

/// What the feedback form starts with when opened from somewhere specific.
class FeedbackPrefill {
  const FeedbackPrefill({
    required this.category,
    required this.message,
    required this.entry,
  });

  /// After a failed AI action: the action name and error code, nothing the
  /// user wrote (no CV text, no job post).
  factory FeedbackPrefill.aiFailure(AiFailureReport failure) => FeedbackPrefill(
    category: FeedbackCategory.aiResult,
    message: AppStrings.feedbackAiFailurePrefill(
      failure.action.wire,
      failure.code,
    ),
    entry: FeedbackEntry.aiError,
  );

  final FeedbackCategory category;
  final String message;
  final FeedbackEntry entry;
}
