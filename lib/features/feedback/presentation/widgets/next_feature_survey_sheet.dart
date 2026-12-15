import 'dart:async';

import 'package:careermatebd/shared/services/review/prompt_session.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_radii.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/theme/app_text_styles.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/features/feedback/presentation/controllers/next_feature_survey.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef NextFeatureAnswer = ({NextFeatureChoice choice, String note});

/// Sits on Home and shows the one-time survey when it is due. Takes no space.
class NextFeatureSurveyPrompt extends ConsumerStatefulWidget {
  const NextFeatureSurveyPrompt({super.key});

  @override
  ConsumerState<NextFeatureSurveyPrompt> createState() =>
      _NextFeatureSurveyPromptState();
}

class _NextFeatureSurveyPromptState
    extends ConsumerState<NextFeatureSurveyPrompt> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_maybeAsk()));
  }

  Future<void> _maybeAsk() async {
    final survey = ref.read(nextFeatureSurveyProvider);
    // Not in a launch that already showed a prompt (it stays due). The
    // claim comes after the due check, so a prompt that appeared meanwhile
    // wins and the survey waits for another launch.
    if (ref.read(promptSessionProvider).anyShown ||
        !mounted ||
        !await survey.isDue() ||
        !mounted ||
        !ref.read(promptSessionProvider).claim(PromptKind.nextFeatureSurvey) ||
        !await survey.markShown() ||
        !mounted) {
      return;
    }
    final answer = await showModalBottomSheet<NextFeatureAnswer>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.card),
        ),
      ),
      builder: (context) => const NextFeatureSurveySheet(),
    );
    if (answer != null) {
      await survey.submit(answer.choice, note: answer.note);
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// "What should CvMate do next?" One tap on a choice answers; a note typed
/// first goes with it. Skip or swipe answers nothing.
class NextFeatureSurveySheet extends StatefulWidget {
  const NextFeatureSurveySheet({super.key});

  static String label(NextFeatureChoice choice) => switch (choice) {
    NextFeatureChoice.jobAlerts => AppStrings.nextFeatureJobAlerts,
    NextFeatureChoice.moreTemplates => AppStrings.nextFeatureMoreTemplates,
    NextFeatureChoice.interviewPractice =>
      AppStrings.nextFeatureInterviewPractice,
    NextFeatureChoice.moreLanguages => AppStrings.nextFeatureMoreLanguages,
  };

  @override
  State<NextFeatureSurveySheet> createState() => _NextFeatureSurveySheetState();
}

class _NextFeatureSurveySheetState extends State<NextFeatureSurveySheet> {
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.s16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.nextFeatureTitle, style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.s4),
            Text(AppStrings.nextFeatureBody, style: AppTextStyles.bodySm),
            const SizedBox(height: AppSpacing.s16),
            TextField(
              controller: _note,
              minLines: 1,
              maxLines: 3,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: AppStrings.nextFeatureNoteLabel,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            for (final choice in NextFeatureChoice.values) ...[
              SecondaryButton(
                label: NextFeatureSurveySheet.label(choice),
                onPressed: () => Navigator.of(
                  context,
                ).pop<NextFeatureAnswer>((choice: choice, note: _note.text)),
              ),
              const SizedBox(height: AppSpacing.s8),
            ],
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppStrings.nextFeatureSkip),
            ),
          ],
        ),
      ),
    );
  }
}
