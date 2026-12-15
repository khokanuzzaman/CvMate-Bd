import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_card.dart';
import 'package:careermatebd/features/feedback/presentation/open_feedback.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:material_ui/material_ui.dart';

/// Profile: "Hi, I'm Khokan — I build CvMate", with a small avatar, opening
/// the feedback form.
class MessageDeveloperCard extends StatelessWidget {
  const MessageDeveloperCard({super.key});

  /// The developer's photo (an asset path), shown instead of the initial
  /// once one is added to the app's assets.
  static const String? photoAsset = null;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppStrings.messageDeveloper,
      child: AppCard(
        onTap: () => openFeedback(context, FeedbackEntry.profile),
        child: Row(
          children: [
            const DeveloperAvatar(photoAsset: photoAsset),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.developerCardTitle,
                    style: AppTextStyles.itemTitle.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.messageDeveloperNote,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.muted2,
            ),
          ],
        ),
      ),
    );
  }
}

/// A round avatar: [photoAsset] when given, else the initial on the brand
/// colour.
class DeveloperAvatar extends StatelessWidget {
  const DeveloperAvatar({super.key, this.photoAsset, this.size = 44});

  final String? photoAsset;
  final double size;

  @override
  Widget build(BuildContext context) {
    final photo = photoAsset;
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: AppColors.primary,
        backgroundImage: photo == null ? null : AssetImage(photo),
        child: photo == null
            ? Text(
                AppStrings.developerInitial,
                style: AppTextStyles.title.copyWith(color: AppColors.onPrimary),
              )
            : null,
      ),
    );
  }
}
