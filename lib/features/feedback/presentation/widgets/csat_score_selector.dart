import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Five buttons, 1 ("Not at all") to 5 ("Very"), for "How satisfied are you
/// with CvMate?".
class CsatScoreSelector extends StatelessWidget {
  const CsatScoreSelector({
    super.key,
    required this.score,
    required this.onSelected,
  });

  final int? score;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var value = 1; value <= 5; value++) ...[
              if (value > 1) const SizedBox(width: 8),
              Expanded(
                child: _ScoreButton(value: value, selector: this),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.csatLowLabel,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.muted),
            ),
            Text(
              AppStrings.csatHighLabel,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ],
    );
  }
}

class _ScoreButton extends StatelessWidget {
  const _ScoreButton({required this.value, required this.selector});

  final int value;
  final CsatScoreSelector selector;

  @override
  Widget build(BuildContext context) {
    final selected = selector.score == value;
    final onSelected = selector.onSelected;
    return Semantics(
      button: true,
      selected: selected,
      label: AppStrings.csatScoreLabel(value),
      excludeSemantics: true,
      child: SizedBox(
        height: 48,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: selected ? AppColors.primary : null,
            foregroundColor: selected ? AppColors.onPrimary : AppColors.ink,
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.lineStrong,
            ),
          ),
          onPressed: onSelected == null ? null : () => onSelected(value),
          child: Text(
            '$value',
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.onPrimary : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
