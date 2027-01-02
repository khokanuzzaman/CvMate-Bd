import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/widgets/section_label.dart';
import 'package:material_ui/material_ui.dart';

/// One labelled group of choices in the editor: the app's uppercase section
/// label with the control under it, like a group in More settings.
class StudioGroup extends StatelessWidget {
  const StudioGroup({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [StudioGroupTitle(title), child],
      ),
    );
  }
}

/// The label over a group, on its own: for a group whose content is a list
/// that scrolls with the page.
class StudioGroupTitle extends StatelessWidget {
  const StudioGroupTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.s4,
        bottom: AppSpacing.s8,
      ),
      child: SectionLabel(title),
    );
  }
}
