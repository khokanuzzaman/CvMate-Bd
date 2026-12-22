import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Whether [label] fits on one line in a primary or secondary button [width]
/// wide with one icon, at the current text size (else it would end in "…").
bool buttonLabelFits(
  BuildContext context,
  String label, {
  required double width,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: label,
      // As the button's own Text resolves it (letter spacing, bold text).
      style: DefaultTextStyle.of(context).style.merge(AppTextStyles.button),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final labelWidth = painter.width;
  painter.dispose();
  return labelWidth + _iconSize + AppSpacing.s8 + 2 * AppSpacing.s16 <= width;
}

const double _iconSize = 18;

/// Primary action — filled `primary`, white 700 @15, radius 15, optional
/// trailing arrow. (DESIGN_TOKENS.md → PrimaryButton)
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool expanded;
  @override
  Widget build(BuildContext context) {
    return _SolidButton(
      label: label,
      onPressed: onPressed,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
      expanded: expanded,
      background: AppColors.primary,
      foreground: AppColors.onPrimary,
    );
  }
}

/// Warm hero CTA — filled `accent`, text/icon `onAccent` (never white).
/// (DESIGN_TOKENS.md → AmberCtaButton)
class AmberCtaButton extends StatelessWidget {
  const AmberCtaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool expanded;
  @override
  Widget build(BuildContext context) {
    return _SolidButton(
      label: label,
      onPressed: onPressed,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
      expanded: expanded,
      background: AppColors.accent,
      foreground: AppColors.onAccent,
    );
  }
}

/// Secondary action — surface bg, 1.5px `primary` border, `primary` text 700.
/// (DESIGN_TOKENS.md → SecondaryButton)
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.expanded = true,
    this.outlineColor = AppColors.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool expanded;

  /// Border colour (design uses a light `lineStrong` outline in footers).
  final Color outlineColor;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final content = _buttonContent(
      label: label,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
      foreground: AppColors.primary,
      expanded: expanded,
    );

    final button = Material(
      color: AppColors.surface,
      borderRadius: AppRadii.buttonRadius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppRadii.buttonRadius,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            decoration: BoxDecoration(
              borderRadius: AppRadii.buttonRadius,
              border: Border.all(color: outlineColor, width: 1.5),
            ),
            child: Center(widthFactor: expanded ? null : 1, child: content),
          ),
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class _SolidButton extends StatelessWidget {
  const _SolidButton({
    required this.label,
    required this.onPressed,
    required this.background,
    required this.foreground,
    required this.expanded,
    this.leadingIcon,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final bool expanded;
  final IconData? leadingIcon;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    final button = Material(
      color: background,
      borderRadius: AppRadii.buttonRadius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppRadii.buttonRadius,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            child: Center(
              widthFactor: expanded ? null : 1,
              child: _buttonContent(
                label: label,
                leadingIcon: leadingIcon,
                trailingIcon: trailingIcon,
                foreground: foreground,
                expanded: expanded,
              ),
            ),
          ),
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

Widget _buttonContent({
  required String label,
  required IconData? leadingIcon,
  required IconData? trailingIcon,
  required Color foreground,
  required bool expanded,
}) {
  return Row(
    mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (leadingIcon != null) ...[
        Icon(leadingIcon, size: _iconSize, color: foreground),
        const SizedBox(width: AppSpacing.s8),
      ],
      Flexible(
        child: Text(
          label,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.button.copyWith(color: foreground),
        ),
      ),
      if (trailingIcon != null) ...[
        const SizedBox(width: AppSpacing.s8),
        Icon(trailingIcon, size: _iconSize, color: foreground),
      ],
    ],
  );
}
