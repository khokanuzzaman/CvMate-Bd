import 'package:careermatebd/app/constants/app_constants.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/custom_app_bar.dart';
import 'package:careermatebd/features/feedback/data/feedback_repository.dart';
import 'package:careermatebd/features/feedback/presentation/controllers/feedback_controller.dart';
import 'package:careermatebd/features/feedback/presentation/feedback_prefill.dart';
import 'package:careermatebd/features/feedback/presentation/widgets/csat_score_selector.dart';
import 'package:careermatebd/features/feedback/presentation/widgets/screenshot_field.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The three Help & feedback forms. Each sends its own server type.
enum UserVoiceForm {
  bug(
    FeedbackCategory.bug,
    FeedbackEntry.bug,
    AppStrings.helpReportBug,
    AppStrings.bugIntro,
  ),
  featureRequest(
    FeedbackCategory.featureRequest,
    FeedbackEntry.featureRequest,
    AppStrings.helpRequestFeature,
    AppStrings.featureIntro,
  ),
  feedback(
    FeedbackCategory.feedback,
    FeedbackEntry.feedback,
    AppStrings.helpShareFeedback,
    null,
  );

  const UserVoiceForm(this.category, this.entry, this.title, this.intro);

  final FeedbackCategory category;

  /// `feedback_open.entry` when opened from the hub.
  final FeedbackEntry entry;
  final String title;
  final String? intro;
}

/// Report a bug (what happened, optional steps, optional screenshot,
/// optional diagnostics), Request a feature, or Share feedback (a 1-5 score
/// plus optional words). [prefill] when opened after a failure ("Tell us")
/// or a low satisfaction score.
class UserVoiceFormScreen extends ConsumerStatefulWidget {
  const UserVoiceFormScreen({super.key, required this.form, this.prefill});

  /// The route's `extra`: a [FeedbackPrefill] or nothing.
  factory UserVoiceFormScreen.fromExtra(UserVoiceForm form, Object? extra) =>
      UserVoiceFormScreen(
        form: form,
        prefill: extra is FeedbackPrefill ? extra : null,
      );

  final UserVoiceForm form;
  final FeedbackPrefill? prefill;

  @override
  ConsumerState<UserVoiceFormScreen> createState() =>
      _UserVoiceFormScreenState();
}

class _UserVoiceFormScreenState extends ConsumerState<UserVoiceFormScreen> {
  late final TextEditingController _message = TextEditingController(
    text: widget.prefill?.message ?? '',
  );
  final TextEditingController _steps = TextEditingController();

  @override
  void initState() {
    super.initState();
    final prefill = widget.prefill;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(feedbackControllerProvider.notifier)
            .opened(
              prefill?.entry ?? widget.form.entry,
              prefill: prefill,
              category: widget.form.category,
            );
      }
    });
  }

  @override
  void dispose() {
    _message.dispose();
    _steps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedbackControllerProvider);
    return Scaffold(
      appBar: CustomAppBar(title: widget.form.title),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.contentMaxWidth,
              ),
              child: state.phase == FeedbackPhase.sent
                  ? const _Sent()
                  : _Form(
                      form: widget.form,
                      state: state,
                      message: _message,
                      steps: _steps,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Form extends ConsumerWidget {
  const _Form({
    required this.form,
    required this.state,
    required this.message,
    required this.steps,
  });

  final UserVoiceForm form;
  final FeedbackState state;
  final TextEditingController message;
  final TextEditingController steps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(feedbackControllerProvider.notifier);
    final canReply = ref.watch(feedbackCanReplyProvider);
    final textTheme = Theme.of(context).textTheme;
    final sending = state.phase == FeedbackPhase.sending;
    final isBug = form == UserVoiceForm.bug;
    final isFeedback = form == UserVoiceForm.feedback;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (form.intro case final intro?) ...[
          Text(intro, style: textTheme.bodyMedium),
          const SizedBox(height: 20),
        ],
        if (isFeedback) ...[
          Text(AppStrings.csatQuestion, style: textTheme.titleSmall),
          const SizedBox(height: 12),
          CsatScoreSelector(
            score: state.score,
            onSelected: sending ? null : controller.setScore,
          ),
          const SizedBox(height: 20),
        ],
        TextField(
          key: const ValueKey('user-voice-message'),
          controller: message,
          enabled: !sending,
          minLines: isFeedback ? 3 : 4,
          maxLines: 8,
          maxLength: feedbackMaxLength,
          textCapitalization: TextCapitalization.sentences,
          onChanged: controller.updateMessage,
          decoration: InputDecoration(
            labelText: switch (form) {
              UserVoiceForm.bug => AppStrings.bugWhatLabel,
              UserVoiceForm.featureRequest => AppStrings.featureLabel,
              UserVoiceForm.feedback => AppStrings.shareFeedbackLabel,
            },
            hintText: switch (form) {
              UserVoiceForm.bug => AppStrings.bugWhatHint,
              UserVoiceForm.featureRequest => AppStrings.featureHint,
              UserVoiceForm.feedback => AppStrings.shareFeedbackHint,
            },
            alignLabelWithHint: true,
            border: const OutlineInputBorder(),
          ),
        ),
        if (isBug) ...[
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('user-voice-steps'),
            controller: steps,
            enabled: !sending,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            onChanged: controller.updateSteps,
            decoration: const InputDecoration(
              labelText: AppStrings.bugStepsLabel,
              hintText: AppStrings.bugStepsHint,
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          ScreenshotField(
            bytes: state.screenshot,
            enabled: !sending,
            onPick: controller.pickScreenshot,
            onRemove: () => controller.setScreenshot(null),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: state.attachDiagnostics,
            onChanged: sending
                ? null
                : (value) => controller.setAttachDiagnostics(value ?? false),
            title: const Text(AppStrings.feedbackAttachDiagnostics),
            subtitle: const Text(AppStrings.feedbackAttachDiagnosticsNote),
          ),
        ],
        if (canReply)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: state.allowReply,
            onChanged: sending
                ? null
                : (value) => controller.setAllowReply(value ?? false),
            title: const Text(AppStrings.feedbackAllowReply),
          ),
        if (state.errorMessage case final error?) ...[
          const SizedBox(height: 8),
          Text(
            error,
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: 16),
        PrimaryButton(
          label: sending ? AppStrings.feedbackSending : AppStrings.feedbackSend,
          onPressed: state.canSend ? controller.send : null,
        ),
      ],
    );
  }
}

class _Sent extends StatelessWidget {
  const _Sent();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 40),
        Icon(
          Icons.favorite_rounded,
          size: 48,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          AppStrings.feedbackThanksTitle,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.feedbackThanksBody,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: AppStrings.feedbackDone,
          onPressed: () => context.pop(),
        ),
      ],
    );
  }
}
