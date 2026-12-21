import 'package:careermatebd/features/feedback/presentation/widgets/app_failure_feedback.dart';
import 'package:careermatebd/shared/services/feedback/app_failure_report.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/theme/app_colors.dart';
import 'package:careermatebd/core/theme/app_spacing.dart';
import 'package:careermatebd/core/widgets/custom_empty_state.dart';
import 'package:careermatebd/core/widgets/custom_loading_view.dart';
import 'package:careermatebd/features/feedback/presentation/widgets/ai_failure_feedback_link.dart';
import 'package:careermatebd/shared/services/ai/last_ai_failure.dart';
import 'package:careermatebd/features/tailoring/presentation/controllers/tailoring_controller.dart';
import 'package:careermatebd/features/tailoring/presentation/controllers/tailoring_flow_controller.dart';
import 'package:careermatebd/features/tailoring/presentation/controllers/tailoring_state.dart';
import 'package:careermatebd/features/tailoring/presentation/widgets/tailor_match_page.dart';
import 'package:careermatebd/features/tailoring/presentation/widgets/tailor_paste_page.dart';
import 'package:careermatebd/features/tailoring/presentation/widgets/tailor_result_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// "Tailor to a job": three pages (paste → match → result) driven by
/// [tailoringFlowProvider]; all the work happens in [TailoringController].
class TailoringScreen extends ConsumerStatefulWidget {
  const TailoringScreen({super.key});

  @override
  ConsumerState<TailoringScreen> createState() => _TailoringScreenState();
}

class _TailoringScreenState extends ConsumerState<TailoringScreen> {
  /// Bumped by "Start over" so the paste page rebuilds with empty fields.
  int _startOverCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(tailoringControllerProvider.notifier).initialize();
    });
  }

  void _handleBack() {
    if (!ref.read(tailoringFlowProvider.notifier).back()) {
      context.pop();
    }
  }

  /// Asks first when there is a tailored CV that would be lost.
  Future<void> _startOver() async {
    if (ref.read(tailoringControllerProvider).hasWorkToLose) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text(AppStrings.tailorStartOverTitle),
          content: const Text(AppStrings.tailorStartOverBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(AppStrings.tailorCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(AppStrings.tailorStartOver),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) {
        return;
      }
    }
    ref.read(tailoringFlowProvider.notifier).startOver();
    setState(() => _startOverCount++);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<TailoringState>(tailoringControllerProvider, (previous, next) {
      final message = next.failure?.message;
      if (message != null && message != previous?.failure?.message) {
        if (next.failure?.code == AppFailureCodes.saveFailed) {
          showAppFailureSnackBar(
            context,
            message,
            const AppFailureReport(
              screen: FailureScreen.tailoring,
              code: AppFailureCodes.saveFailed,
            ),
          );
          return;
        }
        final aiFailure = ref.read(lastAiFailureProvider);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              action: aiFailure != null && aiFailure.code == next.failure?.code
                  ? SnackBarAction(
                      label: AppStrings.aiFailureTellUsShort,
                      onPressed: () =>
                          openAiFailureFeedback(context, aiFailure),
                    )
                  : null,
            ),
          );
      }
    });

    final state = ref.watch(tailoringControllerProvider);
    final page = ref.watch(tailoringFlowProvider);

    if (state.isLoading && !state.hasInitialized) {
      return const _Plain(
        child: CustomLoadingView(message: AppStrings.tailorLoadingCvs),
      );
    }

    if (state.hasInitialized && !state.hasSavedCvs) {
      return _Plain(
        child: const Padding(
          padding: EdgeInsets.all(AppSpacing.s22),
          child: CustomEmptyState(
            title: AppStrings.tailorNoCvTitle,
            message: AppStrings.tailorNoCvBody,
            icon: Icons.tips_and_updates_outlined,
          ),
        ),
      );
    }

    return PopScope(
      canPop: page == TailoringPage.paste,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          // Leaving the flow, done or not: drop the job post draft.
          ref.read(tailoringFlowProvider.notifier).leave();
        } else {
          _handleBack();
        }
      },
      child: switch (page) {
        TailoringPage.paste => TailorPastePage(
          key: ValueKey(_startOverCount),
          onBack: _handleBack,
          onStartOver: _startOver,
        ),
        TailoringPage.match => TailorMatchPage(
          onBack: _handleBack,
          onStartOver: _startOver,
        ),
        TailoringPage.result => TailorResultPage(
          onBack: _handleBack,
          onStartOver: _startOver,
        ),
      },
    );
  }
}

/// Loading / empty states: the page ground with a back button and no steps.
class _Plain extends StatelessWidget {
  const _Plain({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text(AppStrings.tailorTitle),
      ),
      body: SafeArea(child: Center(child: child)),
    );
  }
}
