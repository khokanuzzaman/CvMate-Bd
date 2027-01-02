import 'package:careermatebd/features/feedback/presentation/widgets/app_failure_feedback.dart';
import 'package:careermatebd/shared/services/feedback/app_failure_report.dart';
import 'package:careermatebd/shared/services/review/prompt_session.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/adaptive_button_row.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/app_top_bar.dart';
import 'package:careermatebd/core/widgets/custom_empty_state.dart';
import 'package:careermatebd/core/widgets/custom_loading_view.dart';
import 'package:careermatebd/core/widgets/overflow_menu_button.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/presentation/controllers/cv_builder_controller.dart';
import 'package:careermatebd/features/cv_builder/presentation/widgets/cv_pdf_pages_view.dart';
import 'package:careermatebd/features/cv_builder/presentation/widgets/preview_warnings_banner.dart';
import 'package:careermatebd/features/design_studio/studio_gate.dart';
import 'package:careermatebd/features/subscription/presentation/export_gate.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_exporter.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_service.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:careermatebd/features/guidance/presentation/widgets/first_export_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';

/// CV preview with the template picker and PDF export. The preview shows the
/// exported PDF's own pages ([CvPdfPagesView]). Export still goes through
/// [runGatedExport] (Pro, an unlocked CV or the free exports; otherwise the
/// paywall).
class CvPreviewScreen extends ConsumerWidget {
  const CvPreviewScreen({super.key});

  static const ExportSource _exportSource = ExportSource.cvPreview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cvBuilderControllerProvider);

    if (state.isLoading && !state.hasActiveDraft) {
      return const Scaffold(
        backgroundColor: AppColors.previewBg,
        body: SafeArea(
          child: CustomLoadingView(message: AppStrings.previewLoading),
        ),
      );
    }

    if (!state.hasActiveDraft) {
      return Scaffold(
        backgroundColor: AppColors.previewBg,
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

    final draft = state.draft;
    final hasOwnDesign = ref.watch(cvLayoutProvider(draft.id)).value != null;
    final warnings = ref
        .read(cvBuilderControllerProvider.notifier)
        .previewWarnings();

    return Scaffold(
      backgroundColor: AppColors.previewBg,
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
              child: Row(
                children: [
                  Expanded(
                    child: AppTopBar(
                      title: AppStrings.previewTitle,
                      onBack: () => context.pop(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  _TemplatePill(
                    label: hasOwnDesign
                        ? AppStrings.studioMyDesign
                        : draft.template.label,
                    onTap: () => context.push(RouteNames.cvTemplatePath),
                  ),
                  OverflowMenuButton(
                    tooltip: AppStrings.previewMoreOptions,
                    items: [
                      // Debug builds only, until Design Studio is released.
                      if (ref.watch(studioAvailableProvider))
                        OverflowMenuItem(
                          label: AppStrings.studioDebugEntry,
                          icon: Icons.brush_outlined,
                          onSelected: () =>
                              context.push(RouteNames.studioEditorPath),
                        ),
                      OverflowMenuItem(
                        label: AppStrings.sectionsTitle,
                        icon: Icons.view_list_outlined,
                        onSelected: () =>
                            context.push(RouteNames.cvSectionsPath),
                      ),
                      OverflowMenuItem(
                        label: AppStrings.previewPrint,
                        icon: Icons.print_outlined,
                        enabled: draft.hasContent,
                        onSelected: () =>
                            _export(context, ref, _ExportKind.print),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.s8,
                  AppSpacing.screen,
                  AppSpacing.s16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PreviewWarningsBanner(warnings: warnings),
                    if (warnings.isNotEmpty)
                      const SizedBox(height: AppSpacing.s12),
                    CvPdfPagesView(paperSize: draft.paperSize),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.s4,
                AppSpacing.screen,
                AppSpacing.s16,
              ),
              child: AdaptiveButtonRow(
                secondaryFlex: 40,
                primaryFlex: 60,
                secondary: SecondaryButton(
                  label: AppStrings.previewTemplate,
                  leadingIcon: Icons.grid_view_rounded,
                  outlineColor: AppColors.lineStrong,
                  onPressed: () => context.push(RouteNames.cvTemplatePath),
                ),
                primary: PrimaryButton(
                  label: AppStrings.previewExport,
                  leadingIcon: Icons.file_download_outlined,
                  onPressed: draft.hasContent
                      ? () => _export(context, ref, _ExportKind.share)
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Shares or prints the PDF. Both go through [runGatedExport], so the fair
  /// export rule (first export free, then the paywall) applies to each.
  Future<void> _export(
    BuildContext context,
    WidgetRef ref,
    _ExportKind kind,
  ) async {
    await ref.read(cvBuilderControllerProvider.notifier).flushAutosave();
    if (!context.mounted) {
      return;
    }

    final state = ref.read(cvBuilderControllerProvider);
    if (state.errorMessage != null) {
      showAppFailureSnackBar(
        context,
        state.errorMessage!,
        const AppFailureReport(
          screen: FailureScreen.cvPreview,
          code: AppFailureCodes.saveFailed,
        ),
      );
      return;
    }

    final profile = state.draft;
    final exporter = ref.read(cvPdfExporterProvider);
    final fileName = ref.read(cvPdfServiceProvider).buildFileName(profile);

    await runGatedExport(
      ref: ref,
      context: context,
      source: _exportSource,
      format: switch (kind) {
        _ExportKind.share => ExportFormat.share,
        _ExportKind.print => ExportFormat.print,
      },
      cvId: profile.id,
      onFirstExport: () async {
        ref.read(promptSessionProvider).recordShown(PromptKind.firstExport);
        final choice = await showFirstExportSheet(
          context,
          tailorMatch: profile.tailorMatch,
        );
        if (!context.mounted) {
          return;
        }
        switch (choice) {
          // The PDF just exported, shared again: not a new export.
          case FirstExportChoice.share:
            final bytes = await exporter.generate(profile: profile);
            await Printing.sharePdf(bytes: bytes, filename: fileName);
          case FirstExportChoice.tailor:
            context.push(RouteNames.tailoringPath);
          case null:
            break;
        }
      },
      export: () async {
        switch (kind) {
          case _ExportKind.share:
            final bytes = await exporter.generate(profile: profile);
            await Printing.sharePdf(bytes: bytes, filename: fileName);
          case _ExportKind.print:
            await Printing.layoutPdf(
              name: fileName,
              onLayout: (format) =>
                  exporter.generate(profile: profile, pageFormat: format),
            );
        }
      },
    );
  }
}

enum _ExportKind { share, print }

/// The current design's name as a white pill; tapping opens the picker.
class _TemplatePill extends StatelessWidget {
  const _TemplatePill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppStrings.previewChangeTemplate,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s10,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadii.pillRadius,
                border: Border.all(color: AppColors.line),
              ),
              child: ExcludeSemantics(
                child: Text(
                  label,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
