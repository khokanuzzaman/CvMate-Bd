import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/features/feedback/presentation/feedback_prefill.dart';
import 'package:careermatebd/shared/services/ai/last_ai_failure.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Opens the feedback form with the failed AI action and its error code.
void openAiFailureFeedback(BuildContext context, AiFailureReport failure) {
  context.push(
    RouteNames.feedbackPath,
    extra: FeedbackPrefill.aiFailure(failure),
  );
}

/// "Something went wrong? Tell us", shown under an error while the last AI
/// request failed ([lastAiFailureProvider]); nothing otherwise.
class AiFailureFeedbackLink extends ConsumerWidget {
  const AiFailureFeedbackLink({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failure = ref.watch(lastAiFailureProvider);
    if (failure == null) {
      return const SizedBox.shrink();
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 36),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () => openAiFailureFeedback(context, failure),
        child: Text(
          AppStrings.aiFailureTellUs,
          style: AppTextStyles.bodySm.copyWith(
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}
