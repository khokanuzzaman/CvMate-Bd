import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// "Job match 38% → 74%". The numbers are shown exactly as given: a rise is
/// green, no rise is neutral. With [animate] the percentages count from
/// [before] to [after] and always end on [after].
class JobMatchChange extends StatelessWidget {
  const JobMatchChange({
    super.key,
    required this.before,
    required this.after,
    this.animate = false,
    this.large = false,
  });

  final int before;
  final int after;
  final bool animate;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final improved = after > before;
    final color = improved ? AppColors.successText : AppColors.ink;
    final style = (large ? AppTextStyles.h1 : AppTextStyles.body).copyWith(
      color: color,
      fontWeight: FontWeight.w800,
    );
    final moving = animate && !MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: AppStrings.jobMatchChange(before, after),
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.s8,
        children: [
          Text(
            AppStrings.jobMatchLabel,
            style: AppTextStyles.bodySm.copyWith(color: AppColors.muted),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: before.toDouble(), end: after.toDouble()),
            duration: moving
                ? const Duration(milliseconds: 900)
                : Duration.zero,
            curve: Curves.easeOutCubic,
            builder: (context, value, _) =>
                Text('$before% → ${value.round()}%', style: style),
          ),
        ],
      ),
    );
  }
}
