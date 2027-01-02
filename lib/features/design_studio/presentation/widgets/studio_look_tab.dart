import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_card.dart';
import 'package:careermatebd/core/widgets/segmented_toggle.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/presentation/widgets/template_thumbnail.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/features/design_studio/presentation/controllers/studio_editor_controller.dart';
import 'package:careermatebd/features/design_studio/presentation/utils/studio_labels.dart';
import 'package:careermatebd/features/design_studio/presentation/widgets/studio_group.dart';
import 'package:material_ui/material_ui.dart';

/// The "Look" tab: start from a standard design, then colour, section
/// titles, top of page and spacing.
class StudioLookTab extends StatelessWidget {
  const StudioLookTab({super.key, required this.layout, required this.editor});

  final CvLayout layout;
  final StudioEditorController editor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudioGroup(
          title: AppStrings.studioStartFrom,
          child: _StartFromRow(onPick: editor.startFrom),
        ),
        StudioGroup(
          title: AppStrings.studioColour,
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.s8),
            child: Wrap(
              children: [
                for (final (index, colour) in studioColours.indexed)
                  _Swatch(
                    colour: colour,
                    name: AppStrings.studioColourNames[index],
                    selected: colour == layout.accent,
                    onTap: () => editor.setAccent(colour),
                  ),
              ],
            ),
          ),
        ),
        StudioGroup(
          title: AppStrings.studioSectionTitles,
          child: SegmentedToggle<StudioHeading>(
            options: [
              for (final value in StudioHeading.values)
                SegmentedOption(value: value, label: value.label),
            ],
            value: layout.heading,
            onChanged: editor.setHeading,
          ),
        ),
        StudioGroup(
          title: AppStrings.studioTopOfPage,
          child: SegmentedToggle<StudioHeader>(
            options: [
              for (final value in StudioHeader.values)
                SegmentedOption(value: value, label: value.label),
            ],
            value: layout.header,
            onChanged: editor.setHeader,
          ),
        ),
        StudioGroup(
          title: AppStrings.studioSpacing,
          child: SegmentedToggle<StudioDensity>(
            options: [
              for (final value in StudioDensity.values)
                SegmentedOption(value: value, label: value.label),
            ],
            value: layout.density,
            onChanged: editor.setDensity,
          ),
        ),
      ],
    );
  }
}

/// The six standard designs side by side; one tap takes a design's look.
class _StartFromRow extends StatelessWidget {
  const _StartFromRow({required this.onPick});

  final ValueChanged<CvTemplate> onPick;

  static const double _cardWidth = 104;
  static const double _pictureHeight = 64;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, template) in CvTemplate.values.indexed) ...[
            if (index > 0) const SizedBox(width: AppSpacing.s8),
            SizedBox(
              width: _cardWidth,
              child: Semantics(
                button: true,
                label: AppStrings.studioStartFromLabel(template.label),
                child: AppCard(
                  padding: const EdgeInsets.all(AppSpacing.s6),
                  onTap: () => onPick(template),
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadii.input),
                          child: Image.asset(
                            TemplateThumbnail.assetFor(template),
                            height: _pictureHeight,
                            cacheWidth: 240,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            errorBuilder: (context, error, stack) =>
                                const SizedBox(height: _pictureHeight),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s6),
                        // Scaled down rather than cut off, so the longest
                        // name ("Professional") is whole at any text size.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            template.label,
                            maxLines: 1,
                            style: AppTextStyles.bodySm.copyWith(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One colour: a filled circle in a 48dp touch target, ringed and ticked
/// when it is the design's colour.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.colour,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final int colour;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = Color(0xFF000000 | colour);
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: InkResponse(
        onTap: onTap,
        radius: AppSpacing.minTouchTarget / 2,
        child: SizedBox(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: AppColors.onPrimary,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
