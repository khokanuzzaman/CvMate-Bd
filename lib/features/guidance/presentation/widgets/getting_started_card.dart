import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_card.dart';
import 'package:careermatebd/features/guidance/domain/getting_started.dart';
import 'package:material_ui/material_ui.dart';

String checklistLabel(ChecklistItem item) => switch (item) {
  ChecklistItem.createCv => AppStrings.checklistCreateCv,
  ChecklistItem.fillSections => AppStrings.checklistFillSections,
  ChecklistItem.tryAi => AppStrings.checklistTryAi,
  ChecklistItem.pickTemplate => AppStrings.checklistPickTemplate,
  ChecklistItem.exportPdf => AppStrings.checklistExport,
};

/// Home's "Getting started": a progress ring, the five first steps with a
/// tick when done, and a close button. Each open item links to its screen.
class GettingStartedCard extends StatelessWidget {
  const GettingStartedCard({
    super.key,
    required this.state,
    required this.onItemTap,
    required this.onDismiss,
  });

  final GettingStarted state;
  final ValueChanged<ChecklistItem> onItemTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _ProgressRing(done: state.doneCount, total: state.total),
              const SizedBox(width: AppSpacing.s14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        AppStrings.checklistTitle,
                        style: AppTextStyles.title,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      AppStrings.checklistProgress(
                        state.doneCount,
                        state.total,
                      ),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: AppStrings.checklistHide,
                onPressed: onDismiss,
                icon: const Icon(Icons.close_rounded, color: AppColors.muted2),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          for (final entry in state.items.entries)
            _ChecklistRow(
              label: checklistLabel(entry.key),
              done: entry.value,
              onTap: entry.value ? null : () => onItemTap(entry.key),
            ),
        ],
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: total == 0 ? 0 : done / total,
              strokeWidth: 5,
              strokeCap: StrokeCap.round,
              color: AppColors.primary,
              backgroundColor: AppColors.ringTrack,
            ),
            Center(
              child: Text(
                '$done/$total',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({required this.label, required this.done, this.onTap});

  final String label;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: !done,
      label: done ? AppStrings.checklistItemDone(label) : label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.inputRadius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Row(
            children: [
              Icon(
                done
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: done ? AppColors.success : AppColors.lineStrong,
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    color: done ? AppColors.muted2 : AppColors.ink,
                    fontWeight: done ? FontWeight.w500 : FontWeight.w600,
                  ),
                ),
              ),
              if (!done)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.muted2,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
