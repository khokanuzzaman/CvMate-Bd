import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/segmented_toggle.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_section.dart';
import 'package:careermatebd/features/cv_builder/presentation/utils/section_titles.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/features/design_studio/presentation/controllers/studio_editor_controller.dart';
import 'package:careermatebd/features/design_studio/presentation/utils/studio_labels.dart';
import 'package:careermatebd/features/design_studio/presentation/widgets/studio_group.dart';
import 'package:careermatebd/features/profile/presentation/widgets/settings_group.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// The "Layout" tab: one column or a side column, which section goes where
/// and in what order, how the skills are shown, and "Remove my design".
///
/// A sliver, so the section lists scroll with the panel they sit in: a
/// section dragged to the panel's edge scrolls it.
class StudioLayoutTab extends StatelessWidget {
  const StudioLayoutTab({
    super.key,
    required this.cv,
    required this.layout,
    required this.hasLayout,
    required this.editor,
    required this.onRemove,
  });

  final CvProfile cv;
  final CvLayout layout;

  /// Whether the design is saved (there is something to remove).
  final bool hasLayout;
  final StudioEditorController editor;
  final VoidCallback onRemove;

  static const Widget _afterList = SliverToBoxAdapter(
    child: SizedBox(height: AppSpacing.s20),
  );

  @override
  Widget build(BuildContext context) {
    final placement = layout.place(cv.visibleSections);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: StudioGroup(
            title: AppStrings.studioColumns,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsGroup(
                  children: [
                    for (final columns in StudioColumns.values)
                      Semantics(
                        selected: columns == layout.columns,
                        child: SettingsRow(
                          label: columns.label,
                          subtitle: columns == StudioColumns.single
                              ? AppStrings.studioOneColumnHint
                              : null,
                          trailing: columns == layout.columns
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: AppColors.primary,
                                )
                              : null,
                          onTap: () => editor.setColumns(columns),
                        ),
                      ),
                  ],
                ),
                if (layout.hasSidebar) ...[
                  const SizedBox(height: AppSpacing.s10),
                  const _SideColumnNote(),
                ],
              ],
            ),
          ),
        ),
        if (layout.hasSidebar) ...[
          const SliverToBoxAdapter(
            child: StudioGroupTitle(AppStrings.studioSideColumn),
          ),
          if (placement.sidebar.isEmpty)
            SliverToBoxAdapter(
              child: Text(
                AppStrings.studioSideColumnEmpty,
                style: AppTextStyles.bodySm,
              ),
            )
          else
            _SectionList(
              sections: placement.sidebar,
              inSideColumn: true,
              canMoveAcross: (_) => true,
              editor: editor,
            ),
          _afterList,
        ],
        SliverToBoxAdapter(
          child: StudioGroupTitle(
            layout.hasSidebar
                ? AppStrings.studioMainColumn
                : AppStrings.studioSectionOrder,
          ),
        ),
        _SectionList(
          sections: placement.main,
          inSideColumn: false,
          canMoveAcross: (section) =>
              layout.hasSidebar && CvLayout.sidebarKinds.contains(section.kind),
          editor: editor,
        ),
        _afterList,
        SliverToBoxAdapter(
          child: StudioGroup(
            title: AppStrings.studioSkillsStyle,
            child: SegmentedToggle<StudioSkills>(
              options: [
                for (final value in StudioSkills.values)
                  SegmentedOption(value: value, label: value.label),
              ],
              value: layout.skills,
              onChanged: editor.setSkills,
            ),
          ),
        ),
        if (hasLayout)
          SliverToBoxAdapter(
            child: SecondaryButton(
              label: AppStrings.studioRemove,
              leadingIcon: Icons.delete_outline_rounded,
              outlineColor: AppColors.lineStrong,
              onPressed: onRemove,
            ),
          ),
      ],
    );
  }
}

/// The plain note shown whenever a side column is picked. A design with a
/// side column is never called safe for employer software: some of it reads
/// the two columns mixed together.
class _SideColumnNote extends StatelessWidget {
  const _SideColumnNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadii.input + 4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              AppStrings.studioSideColumnNote,
              style: AppTextStyles.bodySm.copyWith(color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// The sections of one column: drag to reorder, and a button to move a
/// section to the other column where that is allowed.
class _SectionList extends StatelessWidget {
  const _SectionList({
    required this.sections,
    required this.inSideColumn,
    required this.canMoveAcross,
    required this.editor,
  });

  final List<CvSection> sections;
  final bool inSideColumn;
  final bool Function(CvSection section) canMoveAcross;
  final StudioEditorController editor;

  void _move(int from, int to) =>
      editor.reorder(inSideColumn: inSideColumn, from: from, to: to);

  @override
  Widget build(BuildContext context) {
    final labels = WidgetsLocalizations.of(context);
    return SliverReorderableList(
      itemCount: sections.length,
      // See cv_sections_screen.dart: `onReorder` reports the index before
      // the moved item is removed, the controller wants the final one.
      // ignore: deprecated_member_use
      onReorder: (oldIndex, newIndex) =>
          _move(oldIndex, newIndex > oldIndex ? newIndex - 1 : newIndex),
      // The row being dragged sits over the page, outside the screen's own
      // Material, and its move button needs one.
      proxyDecorator: (child, index, animation) =>
          Material(type: MaterialType.transparency, child: child),
      itemBuilder: (context, index) {
        final section = sections[index];
        final title = section.titleOr(defaultSectionTitle(section.kind));
        return Semantics(
          key: ValueKey(section.config.id),
          // For people who cannot drag: move one place up or down.
          customSemanticsActions: {
            if (index > 0)
              CustomSemanticsAction(label: labels.reorderItemUp): () =>
                  _move(index, index - 1),
            if (index < sections.length - 1)
              CustomSemanticsAction(label: labels.reorderItemDown): () =>
                  _move(index, index + 1),
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            child: _SectionRow(
              index: index,
              title: title,
              moveTooltip: !canMoveAcross(section)
                  ? null
                  : inSideColumn
                  ? AppStrings.studioMoveToMain(title)
                  : AppStrings.studioMoveToSide(title),
              onMove: () => editor.moveSection(
                section.config.id,
                toSideColumn: !inSideColumn,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({
    required this.index,
    required this.title,
    required this.moveTooltip,
    required this.onMove,
  });

  final int index;
  final String title;

  /// Null when the section cannot go to the other column.
  final String? moveTooltip;
  final VoidCallback onMove;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppSpacing.minTouchTarget + AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: Semantics(
              label: AppStrings.studioDragHandle(title),
              child: const SizedBox(
                width: AppSpacing.minTouchTarget,
                height: AppSpacing.minTouchTarget,
                child: Icon(
                  Icons.drag_indicator_rounded,
                  color: AppColors.muted2,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              child: Text(
                title,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
          if (moveTooltip != null)
            IconButton(
              tooltip: moveTooltip,
              onPressed: onMove,
              icon: const Icon(
                Icons.swap_horiz_rounded,
                color: AppColors.primary,
              ),
            )
          else
            const SizedBox(width: AppSpacing.s12),
        ],
      ),
    );
  }
}
