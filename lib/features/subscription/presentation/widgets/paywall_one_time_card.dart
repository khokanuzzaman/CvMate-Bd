import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_shadows.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/shared/services/entitlement/free_tier.dart';
import 'package:material_ui/material_ui.dart';

/// "Just this CV": the one-time purchase, with the same weight and the same
/// selected look as the Pro cards so it reads as a real choice, and a
/// "No subscription" tag. [price] comes from the store.
class PaywallOneTimeCard extends StatelessWidget {
  const PaywallOneTimeCard({
    super.key,
    required this.price,
    required this.selected,
    required this.onTap,
    required this.compact,
  });

  final String price;
  final bool selected;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final subtitle = AppStrings.paywallOneTimeSubtitle(FreeTier.oneCvAiActions);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label:
          '${AppStrings.paywallOneTimeTitle}, '
          '${AppStrings.paywallNoSubscription}, $subtitle, '
          '$price ${AppStrings.paywallOneTimeUnit}',
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  compact ? AppSpacing.s14 : AppSpacing.s18,
                  AppSpacing.s16,
                  compact ? AppSpacing.s12 : AppSpacing.s16,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadii.cardRadius,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.line,
                    width: selected ? 2 : 1,
                  ),
                  boxShadow: selected ? AppShadows.soft : null,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.paywallOneTimeTitle,
                            style: AppTextStyles.body.copyWith(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: AppTextStyles.bodySm.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          price,
                          style: AppTextStyles.title.copyWith(
                            color: AppColors.ink,
                          ),
                        ),
                        Text(
                          AppStrings.paywallOneTimeUnit,
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.muted2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Same place as the yearly card's badge.
              const Positioned(
                top: -12,
                right: 14,
                child: _NoSubscriptionTag(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoSubscriptionTag extends StatelessWidget {
  const _NoSubscriptionTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: AppColors.successSoft,
        borderRadius: AppRadii.pillRadius,
        border: Border.all(color: AppColors.surface, width: 2),
      ),
      child: Text(
        AppStrings.paywallNoSubscription.toUpperCase(),
        style: AppTextStyles.label.copyWith(
          color: AppColors.successText,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
