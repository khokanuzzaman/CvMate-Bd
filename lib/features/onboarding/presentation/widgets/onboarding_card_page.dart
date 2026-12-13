import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// One welcome card: a visual, a headline and one short line. Scrolls when
/// a large text size would not fit.
class OnboardingCardPage extends StatelessWidget {
  const OnboardingCardPage({
    super.key,
    required this.visual,
    required this.title,
    required this.body,
  });

  /// Builds the visual at the height the page can spare.
  final Widget Function(double height) visual;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final visualHeight = (constraints.maxHeight * 0.56).clamp(180.0, 360.0);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s22,
            AppSpacing.s16,
            AppSpacing.s22,
            AppSpacing.s8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              visual(visualHeight),
              const SizedBox(height: AppSpacing.s22),
              Semantics(
                header: true,
                child: Text(title, style: AppTextStyles.h1),
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(
                body,
                style: AppTextStyles.body.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        );
      },
    );
  }
}
