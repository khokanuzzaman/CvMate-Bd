import 'package:careermatebd/app/constants/app_constants.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/brand_logo_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Shared frame of the onboarding screens: brand row with an optional Skip,
/// a body, and a pinned [footer] that never scrolls away.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.body,
    required this.footer,
    this.onSkip,
    this.showBack = false,
  });

  final Widget body;
  final Widget footer;
  final VoidCallback? onSkip;

  /// A back arrow before the brand (Personalize, Start).
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.contentMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s22,
                    AppSpacing.s12,
                    AppSpacing.s12,
                    0,
                  ),
                  child: Row(
                    children: [
                      if (showBack)
                        IconButton(
                          tooltip: AppStrings.onboardingBack,
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.ink,
                          ),
                        ),
                      const BrandLogoTile(size: 36),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Text(
                          AppStrings.brandName,
                          style: AppTextStyles.title,
                        ),
                      ),
                      if (onSkip != null) OnboardingSkipButton(onTap: onSkip!),
                    ],
                  ),
                ),
                Expanded(child: body),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s22,
                    AppSpacing.s8,
                    AppSpacing.s22,
                    AppSpacing.s16,
                  ),
                  child: footer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingSkipButton extends StatelessWidget {
  const OnboardingSkipButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(
          AppSpacing.minTouchTarget,
          AppSpacing.minTouchTarget,
        ),
        foregroundColor: AppColors.muted2,
      ),
      child: Text(
        AppStrings.onboardingSkip,
        style: AppTextStyles.body.copyWith(
          color: AppColors.muted2,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
