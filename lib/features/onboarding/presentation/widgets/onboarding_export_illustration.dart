import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_shadows.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Welcome card 3: a PDF page with its file name and Share / Save actions.
/// Decorative, so it is hidden from semantics.
class OnboardingExportIllustration extends StatelessWidget {
  const OnboardingExportIllustration({super.key, required this.height});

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
              width: 280,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _PdfPage(),
                  const SizedBox(height: AppSpacing.s14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      _ActionPill(
                        icon: Icons.ios_share_rounded,
                        label: AppStrings.onboardingExportShare,
                        filled: true,
                      ),
                      SizedBox(width: AppSpacing.s10),
                      _ActionPill(
                        icon: Icons.download_rounded,
                        label: AppStrings.onboardingExportSave,
                        filled: false,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PdfPage extends StatelessWidget {
  const _PdfPage();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.line),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  AppStrings.onboardingExportPdf,
                  style: AppTextStyles.label.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.onboardingExportFile,
                      style: AppTextStyles.itemTitle,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: AppSpacing.s4),
                        Text(
                          AppStrings.onboardingExportReady,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.successText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s14),
          const _Line(widthFactor: 0.5, color: AppColors.inkSoft),
          const SizedBox(height: AppSpacing.s8),
          const _Line(widthFactor: 1, color: AppColors.primarySoft),
          const SizedBox(height: AppSpacing.s8),
          const _Line(widthFactor: 0.86, color: AppColors.primarySoft),
          const SizedBox(height: AppSpacing.s8),
          const _Line(widthFactor: 0.64, color: AppColors.primarySoft),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.widthFactor, required this.color});

  final double widthFactor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 7,
        decoration: BoxDecoration(
          color: color,
          borderRadius: AppRadii.pillRadius,
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.icon,
    required this.label,
    required this.filled,
  });

  final IconData icon;
  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? AppColors.onPrimary : AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s10,
      ),
      decoration: BoxDecoration(
        color: filled ? AppColors.primary : AppColors.surface,
        borderRadius: AppRadii.pillRadius,
        border: filled ? null : Border.all(color: AppColors.primary),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: AppSpacing.s6),
          Text(
            label,
            style: AppTextStyles.bodySm.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
