import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/text_scale_clamp.dart';
import 'package:material_ui/material_ui.dart';

/// A secondary + primary button pair. Side by side normally (secondary left,
/// primary right); stacked vertically — primary on top — once the system text
/// is large, where two labels no longer fit on one line and would truncate.
/// With [labels] it also stacks at any text size as soon as one of them would
/// be cut off side by side (long labels, narrow phones).
class AdaptiveButtonRow extends StatelessWidget {
  const AdaptiveButtonRow({
    super.key,
    required this.secondary,
    required this.primary,
    this.secondaryFlex = 1,
    this.primaryFlex = 1,
    this.labels,
  });

  final Widget secondary;
  final Widget primary;
  final int secondaryFlex;
  final int primaryFlex;

  /// The two buttons' labels, when they must never be cut off.
  final ({String secondary, String primary})? labels;

  @override
  Widget build(BuildContext context) {
    final labels = this.labels;
    if (labels == null) {
      return _buttons(stacked: isLargeText(context));
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final share =
            (constraints.maxWidth - AppSpacing.s12) /
            (secondaryFlex + primaryFlex);
        final fits =
            buttonLabelFits(
              context,
              labels.secondary,
              width: share * secondaryFlex,
            ) &&
            buttonLabelFits(
              context,
              labels.primary,
              width: share * primaryFlex,
            );
        return _buttons(stacked: isLargeText(context) || !fits);
      },
    );
  }

  Widget _buttons({required bool stacked}) {
    if (stacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          primary,
          const SizedBox(height: AppSpacing.s10),
          secondary,
        ],
      );
    }
    return Row(
      children: [
        Expanded(flex: secondaryFlex, child: secondary),
        const SizedBox(width: AppSpacing.s12),
        Expanded(flex: primaryFlex, child: primary),
      ],
    );
  }
}
