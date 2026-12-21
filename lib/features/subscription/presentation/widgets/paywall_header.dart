import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/features/subscription/presentation/widgets/paywall_outcome_art.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:careermatebd/shared/services/entitlement/free_tier.dart';
import 'package:material_ui/material_ui.dart';

/// The paywall's top: the outcome (a CV and cover letter for every job),
/// then one line on why it opened. The AI-limit variant keeps its own title.
/// On short screens the drawing is left out so the prices stay in view.
class PaywallHeader extends StatelessWidget {
  const PaywallHeader({super.key, required this.compact, required this.source});

  final bool compact;

  /// Picks the copy: "You've used your 2 free PDF downloads" only when a
  /// download was blocked, the AI-uses copy only when the AI quota ran out.
  final PaywallSource source;

  @override
  Widget build(BuildContext context) {
    final aiQuota = source == PaywallSource.aiQuota;
    final body = AppTextStyles.body.copyWith(
      color: AppColors.muted,
      fontSize: compact ? 13.5 : 15,
      height: compact ? 1.35 : 1.45,
    );
    return Column(
      children: [
        if (!compact) ...[
          const PaywallOutcomeArt(),
          const SizedBox(height: AppSpacing.s12),
        ],
        Semantics(
          header: true,
          child: Text(
            aiQuota ? AppStrings.paywallTitleAiQuota : AppStrings.paywallTitle,
            textAlign: TextAlign.center,
            style: (compact ? AppTextStyles.title : AppTextStyles.h1).copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(height: compact ? AppSpacing.s6 : AppSpacing.s10),
        if (source.isExportGate)
          Text.rich(
            TextSpan(
              style: body,
              children: [
                const TextSpan(text: AppStrings.paywallBodyPrefix),
                TextSpan(
                  text: AppStrings.paywallBodyEmphasis(FreeTier.exports),
                  style: body.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const TextSpan(text: AppStrings.paywallBodySuffix),
              ],
            ),
            textAlign: TextAlign.center,
          )
        else
          Text(
            aiQuota
                ? AppStrings.paywallBodyAiQuota(FreeTier.proMonthlyAiActions)
                : AppStrings.paywallBodyNeutral,
            textAlign: TextAlign.center,
            style: body,
          ),
        SizedBox(height: compact ? AppSpacing.s14 : AppSpacing.s18),
      ],
    );
  }
}
