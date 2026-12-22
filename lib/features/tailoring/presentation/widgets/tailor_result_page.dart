import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/adaptive_button_row.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/overflow_menu_button.dart';
import 'package:careermatebd/features/tailoring/presentation/controllers/tailoring_controller.dart';
import 'package:careermatebd/features/tailoring/presentation/controllers/tailoring_flow_controller.dart';
import 'package:careermatebd/features/tailoring/presentation/tailoring_export.dart';
import 'package:careermatebd/features/tailoring/presentation/widgets/tailor_outcome_panel.dart';
import 'package:careermatebd/features/tailoring/presentation/widgets/tailor_page_scaffold.dart';
import 'package:careermatebd/features/tailoring/presentation/widgets/tailor_result_cards.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Step 3/3 — the tailored CV: summary, emphasized skills and the before/after
/// bullet rewrites (all editable), then Cover letter and Save & export.
class TailorResultPage extends ConsumerWidget {
  const TailorResultPage({
    super.key,
    required this.onBack,
    required this.onStartOver,
  });

  final VoidCallback onBack;
  final VoidCallback onStartOver;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tailoringControllerProvider);
    final result = state.result;
    final outcome = ref.watch(tailorOutcomeProvider);

    return TailorPageScaffold(
      page: TailoringPage.result,
      title: AppStrings.tailorResultTitle,
      onBack: onBack,
      onStartOver: onStartOver,
      extraMenuItems: [
        OverflowMenuItem(
          label: AppStrings.tailorPrint,
          icon: Icons.print_outlined,
          enabled: result != null && !state.isBusy,
          onSelected: () => printTailored(ref, context),
        ),
      ],
      body: result == null
          ? const SizedBox.shrink()
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.s16,
                AppSpacing.screen,
                AppSpacing.s16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (outcome != null) ...[
                    TailorOutcomePanel(outcome: outcome),
                    const SizedBox(height: AppSpacing.s14),
                  ],
                  const _EnglishOutputNote(),
                  const SizedBox(height: AppSpacing.s12),
                  if (result.tailoredSummary.trim().isNotEmpty) ...[
                    TailoredSummaryCard(summary: result.tailoredSummary),
                    const SizedBox(height: AppSpacing.s14),
                  ],
                  if (result.emphasizedSkills.isNotEmpty) ...[
                    TailoredSkillsCard(
                      skills: result.emphasizedSkills,
                      sourceCv: state.selectedCv,
                    ),
                    const SizedBox(height: AppSpacing.s14),
                  ],
                  if (result.rewrittenBullets.isNotEmpty)
                    TailoredBulletsCard(bullets: result.rewrittenBullets),
                ],
              ),
            ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.s8,
          AppSpacing.screen,
          AppSpacing.s12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AdaptiveButtonRow(
              labels: (
                secondary: AppStrings.tailorCoverLetter,
                primary: AppStrings.tailorSaveExport,
              ),
              secondary: SecondaryButton(
                label: AppStrings.tailorCoverLetter,
                leadingIcon: Icons.mail_outline_rounded,
                onPressed: state.isBusy
                    ? null
                    : () async {
                        await ref
                            .read(tailoringFlowProvider.notifier)
                            .prepareCoverLetter();
                        if (context.mounted) {
                          context.push(RouteNames.coverLetterPath);
                        }
                      },
              ),
              primary: PrimaryButton(
                label: AppStrings.tailorSaveExport,
                leadingIcon: Icons.download_rounded,
                onPressed: state.isBusy
                    ? null
                    : () => saveAndExportTailored(ref, context),
              ),
            ),
            const SizedBox(height: AppSpacing.s10),
            Text(
              AppStrings.tailorSavesAsCopy,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tailoring always answers in English (the CV goes to employers), even
/// when the job post was pasted in Bangla.
class _EnglishOutputNote extends StatelessWidget {
  const _EnglishOutputNote();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.translate_rounded, size: 18, color: AppColors.muted2),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text(
            AppStrings.tailorEnglishOutputNote,
            style: AppTextStyles.bodySm.copyWith(color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}
