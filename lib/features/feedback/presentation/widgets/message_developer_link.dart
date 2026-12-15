import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/features/feedback/presentation/open_feedback.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:material_ui/material_ui.dart';

/// Home: "Got a problem or an idea? Tell the developer →", a quiet text link
/// to the feedback form.
class MessageDeveloperLink extends StatelessWidget {
  const MessageDeveloperLink({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 44),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          alignment: AlignmentDirectional.centerStart,
        ),
        onPressed: () => openFeedback(context, FeedbackEntry.home),
        child: Text(
          AppStrings.homeMessageDeveloper,
          style: AppTextStyles.bodySm.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
