import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/shared/services/ai/last_ai_failure.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:careermatebd/shared/services/feedback/app_failure_report.dart';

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

  /// After an export, PDF, share or save failure: a bug report with the
  /// screen and the error code.
  factory FeedbackPrefill.appFailure(AppFailureReport failure) =>
      FeedbackPrefill(
        category: FeedbackCategory.bug,
        message: AppStrings.feedbackAppFailurePrefill(
          failure.screen.wire,
          failure.code,
        ),
        entry: FeedbackEntry.appError,
      );

  final FeedbackCategory category;
  final String message;
  final FeedbackEntry entry;
}
