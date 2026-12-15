import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// A white card of [SettingsRow]s separated by hairlines. Under a row with a
/// leading icon the hairline starts where the row's text starts.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              Divider(
                height: 1,
                color: AppColors.line,
                indent: _hasLeading(children[index - 1])
                    ? SettingsRow.textIndent
                    : 0,
              ),
            child,
          ],
        ],
      ),
    );
  }

  static bool _hasLeading(Widget row) =>
      row is SettingsRow && row.leading != null;
}

/// One row: an optional [leading] icon, [label] (with an optional [subtitle])
/// and a [trailing] widget. Tappable when [onTap] is set; [enabled] false
/// mutes it. [destructive] paints the label and icon red (Log out).
///
/// Trailing by kind: [chevron] for rows that open a screen or dialog,
/// [external] for links that leave the app, a [Switch] for toggles.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.label,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
  });

  final String label;
  final String? subtitle;
  final IconData? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;
  final bool destructive;

  /// Every row is at least this tall, so a one-line row matches a row with
  /// a one-line subtitle (12 + 19 + 2 + 17 + 12).
  static const double minHeight = 62;
  static const double _iconSize = 20;
  static const double _gap = AppSpacing.s12;

  /// Where the text starts in a row with a [leading] icon.
  static const double textIndent = _iconSize + _gap;

  /// Above this text scale the [trailing] widget moves below the label.
  static const double largeTextScale = 1.3;

  /// Trailing for rows that open a screen or a dialog.
  static const Widget chevron = Icon(
    Icons.chevron_right_rounded,
    size: _iconSize,
    color: AppColors.muted2,
  );

  /// Trailing for links that open outside the app (web pages, the store).
  static const Widget external = Icon(
    Icons.open_in_new_rounded,
    size: _iconSize,
    color: AppColors.muted2,
  );

  /// The "value ›" trailing used by navigation rows.
  static Widget value(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, style: AppTextStyles.body.copyWith(color: AppColors.muted)),
        const SizedBox(width: AppSpacing.s4),
        chevron,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = destructive
        ? AppColors.danger
        : (enabled ? AppColors.ink : AppColors.muted2);
    final largeText =
        MediaQuery.textScalerOf(context).scale(1) > largeTextScale;

    final labels = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.itemTitle.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: AppTextStyles.caption),
        ],
      ],
    );

    final head = Row(
      children: [
        if (leading != null) ...[
          Icon(
            leading,
            size: _iconSize,
            color: destructive ? AppColors.danger : AppColors.muted,
          ),
          const SizedBox(width: _gap),
        ],
        Expanded(child: labels),
        if (trailing != null && !largeText) ...[
          const SizedBox(width: _gap),
          trailing!,
        ],
      ],
    );

    // Large text: a wide trailing widget (the theme selector, a switch) goes
    // below the label, lined up with the text, instead of squeezing the label
    // to one letter per line.
    final body = largeText && trailing != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              head,
              const SizedBox(height: AppSpacing.s8),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: leading != null ? textIndent : 0,
                ),
                child: trailing,
              ),
            ],
          )
        : head;

    final content = Container(
      constraints: const BoxConstraints(minHeight: minHeight),
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
      child: body,
    );

    if (onTap == null || !enabled) {
      return Semantics(enabled: enabled, label: label, child: content);
    }
    return Semantics(
      button: true,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}
