import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_shadows.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Welcome card 2: one CV bullet before and after AI, plus an
/// "English or Bangla" pill. Decorative (the card text says the same), so it
/// is hidden from semantics.
class OnboardingAiIllustration extends StatelessWidget {
  const OnboardingAiIllustration({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _BulletCard(
                    label: AppStrings.onboardingAiBefore,
                    text: AppStrings.onboardingAiBeforeText,
                    after: false,
                  ),
                  const SizedBox(height: AppSpacing.s10),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.onAccent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s10),
                  _BulletCard(
                    label: AppStrings.onboardingAiAfter,
                    text: AppStrings.onboardingAiAfterText,
                    after: true,
                  ),
                  const SizedBox(height: AppSpacing.s14),
                  const _LanguagePill(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BulletCard extends StatelessWidget {
  const _BulletCard({
    required this.label,
    required this.text,
    required this.after,
  });

  final String label;
  final String text;
  final bool after;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: after ? AppColors.surface : AppColors.surfaceAlt,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(
          color: after ? AppColors.primary : AppColors.line,
          width: after ? 2 : 1,
        ),
        boxShadow: after ? AppShadows.soft : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTextStyles.label.copyWith(
              color: after ? AppColors.primary : AppColors.muted2,
            ),
          ),
          const SizedBox(height: AppSpacing.s6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: after ? AppColors.primary : AppColors.muted2,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.bodySm.copyWith(
                    color: after ? AppColors.ink : AppColors.muted,
                    fontWeight: after ? FontWeight.w600 : null,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s8,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: AppRadii.pillRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.translate_rounded,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.s6),
          Text(
            AppStrings.onboardingAiLanguages,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.primaryDeep,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
