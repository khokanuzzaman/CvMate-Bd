import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_card.dart';
import 'package:careermatebd/core/widgets/app_chip.dart';
import 'package:careermatebd/core/widgets/job_match_change.dart';
import 'package:careermatebd/features/tailoring/domain/entities/tailor_outcome.dart';
import 'package:material_ui/material_ui.dart';

/// The top of the result page: "Job match 38% → 74%" and what changed. When
/// the score did not rise it says so and lists what is still missing.
class TailorOutcomePanel extends StatelessWidget {
  const TailorOutcomePanel({super.key, required this.outcome});

  final TailorOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final match = outcome.match;
    final title = switch (match.change) {
      > 0 => AppStrings.tailorOutcomeUp(match.change),
      0 => AppStrings.tailorOutcomeSame,
      _ => AppStrings.tailorOutcomeDown,
    };

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JobMatchChange(
            before: match.before,
            after: match.after,
            animate: true,
            large: true,
          ),
          const SizedBox(height: AppSpacing.s6),
          Text(title, style: AppTextStyles.appBar),
          if (!outcome.improved) ...[
            const SizedBox(height: AppSpacing.s6),
            Text(
              outcome.stillMissing.isEmpty
                  ? AppStrings.tailorOutcomeAllCovered
                  : match.change == 0
                  ? AppStrings.tailorOutcomeNoGainBody
                  : AppStrings.tailorOutcomeDownBody,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.muted),
            ),
          ],
          if (outcome.gainedKeywords.isNotEmpty)
            _Keywords(
              label: AppStrings.tailorOutcomeGained,
              keywords: outcome.gainedKeywords,
              variant: AppChipVariant.matched,
            ),
          if (outcome.stillMissing.isNotEmpty)
            _Keywords(
              label: AppStrings.tailorOutcomeStillMissing,
              keywords: outcome.stillMissing,
              variant: AppChipVariant.missing,
            ),
        ],
      ),
    );
  }
}

class _Keywords extends StatelessWidget {
  const _Keywords({
    required this.label,
    required this.keywords,
    required this.variant,
  });

  final String label;
  final List<String> keywords;
  final AppChipVariant variant;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTextStyles.label.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: AppSpacing.s8),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final keyword in keywords)
                AppChip(label: keyword, variant: variant),
            ],
          ),
        ],
      ),
    );
  }
}
