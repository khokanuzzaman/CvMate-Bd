import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/app_card.dart';
import 'package:careermatebd/features/feedback/presentation/controllers/first_export_ask.dart';
import 'package:careermatebd/features/feedback/presentation/open_feedback.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:careermatebd/shared/services/guidance/guidance_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Home: the one-time card after the first successful export
/// ([FirstExportAskController]). Nothing when it is not due.
class FirstExportAskCard extends ConsumerStatefulWidget {
  const FirstExportAskCard({super.key});

  @override
  ConsumerState<FirstExportAskCard> createState() => _FirstExportAskCardState();
}

class _FirstExportAskCardState extends ConsumerState<FirstExportAskCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(firstExportAskProvider.notifier).maybeShow();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // The first export can happen while Home stays underneath.
    ref.listen(
      guidanceControllerProvider,
      (_, _) => ref.read(firstExportAskProvider.notifier).maybeShow(),
    );
    if (!ref.watch(firstExportAskProvider)) {
      return const SizedBox.shrink();
    }
    final controller = ref.read(firstExportAskProvider.notifier);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s20),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    AppStrings.firstExportAskTitle,
                    style: AppTextStyles.itemTitle.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: AppStrings.firstExportAskClose,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.muted2,
                  ),
                  onPressed: controller.close,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SecondaryButton(
                label: AppStrings.firstExportAskTellMe,
                expanded: false,
                onPressed: () {
                  controller.close();
                  openFeedback(context, FeedbackEntry.firstExport);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
