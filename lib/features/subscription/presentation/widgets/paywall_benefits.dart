import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/shared/services/entitlement/free_tier.dart';
import 'package:material_ui/material_ui.dart';

/// What Pro gives, and only what the app and the AI server really do:
/// unlimited PDF downloads (the export gate lets Pro through every time),
/// the monthly AI uses (server quota) and matching any CV to a job.
class PaywallBenefits extends StatelessWidget {
  const PaywallBenefits({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String)>[
      (Icons.download_rounded, AppStrings.paywallBenefitDownloads),
      (
        Icons.auto_awesome_rounded,
        AppStrings.paywallBenefitAiUses(FreeTier.proMonthlyAiActions),
      ),
      (Icons.work_outline_rounded, AppStrings.paywallBenefitMatch),
    ];
    final tile = compact ? 28.0 : 30.0;
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s12,
        AppSpacing.s16,
        compact ? AppSpacing.s12 : AppSpacing.s14,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.paywallBenefitsLabel.toUpperCase(),
            style: AppTextStyles.label.copyWith(color: AppColors.primary),
          ),
          for (final (icon, text) in items) ...[
            SizedBox(height: compact ? AppSpacing.s6 : AppSpacing.s10),
            Row(
              children: [
                Container(
                  width: tile,
                  height: tile,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: AppRadii.iconTileRadius,
                  ),
                  child: Icon(
                    icon,
                    size: compact ? 16 : 18,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Text(
                    text,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w600,
                      fontSize: compact ? 14 : 15,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
