import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Flow top bar — 40px back button (white card, `line` border) + Sora 700 @17
/// title + optional trailing icon action + optional step pill (`primarySoft`
/// bg, `primary` text). (DESIGN_TOKENS.md → AppTopBar)
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailingIcon,
    this.onTrailingTap,
    this.stepLabel,
    this.trailingTooltip,
    this.extraActions = const [],
    this.titleMaxLines = 1,
  });

  final String title;
  final VoidCallback? onBack;
  final IconData? trailingIcon;
  final VoidCallback? onTrailingTap;
  final String? stepLabel;

  /// Accessible name for the trailing icon button.
  final String? trailingTooltip;

  /// More icon buttons, placed before the trailing one.
  final List<AppTopBarAction> extraActions;

  /// How many lines [title] may wrap to before it is cut off with "…".
  final int titleMaxLines;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onBack != null) ...[
          _IconSquareButton(icon: Icons.chevron_left_rounded, onTap: onBack!),
          const SizedBox(width: AppSpacing.s12),
        ],
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.appBar,
            maxLines: titleMaxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (stepLabel != null) ...[
          const SizedBox(width: AppSpacing.s8),
          _StepPill(label: stepLabel!),
        ],
        for (final action in extraActions) ...[
          const SizedBox(width: AppSpacing.s8),
          _IconSquareButton(
            icon: action.icon,
            tooltip: action.tooltip,
            onTap: action.onTap,
          ),
        ],
        if (trailingIcon != null) ...[
          const SizedBox(width: AppSpacing.s8),
          _IconSquareButton(
            icon: trailingIcon!,
            tooltip: trailingTooltip,
            onTap: onTrailingTap ?? () {},
          ),
        ],
      ],
    );
  }
}

/// An extra icon button for [AppTopBar].
class AppTopBarAction {
  const AppTopBarAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
}

class _IconSquareButton extends StatelessWidget {
  const _IconSquareButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      // Visual is 40px but keep a 48 min touch target.
      width: AppSpacing.minTouchTarget,
      height: AppSpacing.minTouchTarget,
      child: Center(
        child: Material(
          color: AppColors.surface,
          borderRadius: AppRadii.iconTileRadius,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadii.iconTileRadius,
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: AppRadii.iconTileRadius,
                border: Border.all(color: AppColors.line),
              ),
              child: Icon(icon, color: AppColors.ink, size: 22),
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class _StepPill extends StatelessWidget {
  const _StepPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s10,
        vertical: AppSpacing.s6,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: AppRadii.pillRadius,
      ),
      child: Text(
        label,
        style: AppTextStyles.bodySm.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
