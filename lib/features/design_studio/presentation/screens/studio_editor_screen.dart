import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/widgets/app_top_bar.dart';
import 'package:careermatebd/core/widgets/custom_empty_state.dart';
import 'package:careermatebd/core/widgets/custom_error_view.dart';
import 'package:careermatebd/core/widgets/custom_loading_view.dart';
import 'package:careermatebd/core/widgets/segmented_toggle.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:careermatebd/features/cv_builder/presentation/widgets/cv_pdf_pages_view.dart';
import 'package:careermatebd/features/design_studio/presentation/controllers/studio_editor_controller.dart';
import 'package:careermatebd/features/design_studio/presentation/widgets/studio_layout_tab.dart';
import 'package:careermatebd/features/design_studio/presentation/widgets/studio_look_tab.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _Tab { look, layout }

/// The "My design" editor of the CV open in the builder: the CV's preview on
/// top (exactly what Export prints) and the design choices under it. Every
/// choice is saved at once; Undo takes the last one back.
///
/// Debug builds only for now (see `studio_gate.dart`).
class StudioEditorScreen extends ConsumerStatefulWidget {
  const StudioEditorScreen({super.key});

  /// The scrolling panel of choices under the preview.
  static const Key controlsKey = ValueKey('studio-controls');

  @override
  ConsumerState<StudioEditorScreen> createState() => _StudioEditorScreenState();
}

class _StudioEditorScreenState extends ConsumerState<StudioEditorScreen> {
  _Tab _tab = _Tab.look;

  Future<void> _confirmRemove(CvProfile cv) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(AppStrings.studioRemoveTitle),
        content: Text(AppStrings.studioRemoveBody(cv.template.label)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.studioKeepMyDesign),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.studioRemoveConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    await ref.read(studioEditorControllerProvider.notifier).removeDesign();
    final removed =
        ref.read(studioEditorControllerProvider).value?.saveFailed != true;
    if (mounted && removed) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // A change that could not be saved was taken back: say so.
    ref.listen(studioEditorControllerProvider, (previous, next) {
      if (next.value?.saveFailed == true &&
          previous?.value?.saveFailed != true) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text(AppStrings.studioSaveFailed)),
          );
      }
    });
    final builder = ref.watch(cvBuilderControllerProvider);
    if (!builder.hasActiveDraft) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s22),
              child: CustomEmptyState(
                title: AppStrings.builderNoDraftTitle,
                message: AppStrings.previewNoDraftBody,
                icon: Icons.preview_outlined,
                actionLabel: AppStrings.previewOpenCvList,
                onAction: () => context.go(RouteNames.cvListPath),
              ),
            ),
          ),
        ),
      );
    }

    final cv = builder.draft;
    final editor = ref.watch(studioEditorControllerProvider);
    final state = editor.value;
    final controller = ref.read(studioEditorControllerProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.s12,
                AppSpacing.screen,
                AppSpacing.s8,
              ),
              child: AppTopBar(
                title: AppStrings.studioMyDesign,
                onBack: () => context.pop(),
                trailingIcon: state != null && state.canUndo
                    ? Icons.undo_rounded
                    : null,
                trailingTooltip: AppStrings.studioUndo,
                onTrailingTap: controller.undo,
              ),
            ),
            if (state == null)
              Expanded(
                child: editor.hasError
                    ? CustomErrorView(
                        title: AppStrings.studioLoadFailedTitle,
                        message: AppStrings.studioLoadFailedBody,
                        onRetry: () =>
                            ref.invalidate(studioEditorControllerProvider),
                      )
                    : const CustomLoadingView(
                        message: AppStrings.studioLoading,
                      ),
              )
            else ...[
              Expanded(
                flex: 4,
                child: ColoredBox(
                  color: AppColors.previewBg,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.screen),
                    child: CvPdfPagesView(paperSize: cv.paperSize),
                  ),
                ),
              ),
              Expanded(
                flex: 6,
                // One scrolling list, so a section dragged to its edge on
                // the Layout tab scrolls it.
                child: CustomScrollView(
                  key: StudioEditorScreen.controlsKey,
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        AppSpacing.s14,
                        AppSpacing.screen,
                        AppSpacing.s18,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: SegmentedToggle<_Tab>(
                          options: const [
                            SegmentedOption(
                              value: _Tab.look,
                              label: AppStrings.studioTabLook,
                            ),
                            SegmentedOption(
                              value: _Tab.layout,
                              label: AppStrings.studioTabLayout,
                            ),
                          ],
                          value: _tab,
                          onChanged: (tab) => setState(() => _tab = tab),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        0,
                        AppSpacing.screen,
                        AppSpacing.s22,
                      ),
                      sliver: switch (_tab) {
                        _Tab.look => SliverToBoxAdapter(
                          child: StudioLookTab(
                            layout: state.layout,
                            editor: controller,
                          ),
                        ),
                        _Tab.layout => StudioLayoutTab(
                          cv: cv,
                          layout: state.layout,
                          hasLayout: state.hasLayout,
                          editor: controller,
                          onRemove: () => _confirmRemove(cv),
                        ),
                      },
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
