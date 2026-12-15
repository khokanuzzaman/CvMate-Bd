import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/features/feedback/presentation/feedback_prefill.dart';
import 'package:careermatebd/shared/services/feedback/app_failure_report.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the feedback form as a Problem with the screen and error code of
/// [failure].
void openAppFailureFeedback(BuildContext context, AppFailureReport failure) {
  context.push(
    RouteNames.feedbackPath,
    extra: FeedbackPrefill.appFailure(failure),
  );
}

/// Shows [message] with a "Tell me" action that opens the
/// feedback form prefilled with [failure] (like the link after an AI error).
void showAppFailureSnackBar(
  BuildContext context,
  String message,
  AppFailureReport failure,
) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: AppStrings.aiFailureTellUsShort,
          onPressed: () {
            if (context.mounted) {
              openAppFailureFeedback(context, failure);
            }
          },
        ),
      ),
    );
}
