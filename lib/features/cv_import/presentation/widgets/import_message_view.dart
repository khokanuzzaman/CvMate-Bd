import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// A centred icon, title, body and buttons: the import's start, sign-in,
/// progress and problem states all use it.
class ImportMessageView extends StatelessWidget {
  const ImportMessageView({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.details = const [],
    this.actions = const [],
    this.iconColor = AppColors.primary,
    this.iconBackground = AppColors.primarySoft,
    this.busy = false,
  });

  final IconData icon;
  final String title;
  final String? body;

  /// Shown under the body (e.g. a list of points).
  final List<Widget> details;

  /// Buttons, stacked.
  final List<Widget> actions;
  final Color iconColor;
  final Color iconBackground;

  /// A spinner instead of the icon.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.s16),
          Center(
            child: busy
                ? const SizedBox.square(
                    dimension: 56,
                    child: CircularProgressIndicator(),
                  )
                : CircleAvatar(
                    radius: 32,
                    backgroundColor: iconBackground,
                    child: Icon(icon, size: 30, color: iconColor),
                  ),
          ),
          const SizedBox(height: AppSpacing.s20),
          Semantics(
            header: true,
            child: Text(
              title,
              style: AppTextStyles.h2,
              textAlign: TextAlign.center,
            ),
          ),
          if (body case final text?) ...[
            const SizedBox(height: AppSpacing.s10),
            Text(
              text,
              style: AppTextStyles.body.copyWith(color: AppColors.muted),
              textAlign: TextAlign.center,
            ),
          ],
          ...details,
          if (actions.isNotEmpty) const SizedBox(height: AppSpacing.s22),
          for (final action in actions) ...[
            action,
            const SizedBox(height: AppSpacing.s10),
          ],
        ],
      ),
    );
  }
}
