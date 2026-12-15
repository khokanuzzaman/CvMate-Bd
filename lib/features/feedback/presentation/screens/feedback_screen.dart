import 'package:careermatebd/app/constants/app_constants.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/core/widgets/custom_app_bar.dart';
import 'package:careermatebd/features/feedback/data/feedback_repository.dart';
import 'package:careermatebd/features/feedback/presentation/controllers/feedback_controller.dart';
import 'package:careermatebd/features/feedback/presentation/feedback_prefill.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// "Message the developer": the feedback form. Opened from [entry]
/// (Profile, Home, More settings…), or with a [prefill] from a specific place
/// (e.g. "Something went wrong? Tell us" after an AI error).
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key, this.prefill, this.entry});

  /// The route's `extra`: a [FeedbackPrefill], a [FeedbackEntry] or nothing.
  factory FeedbackScreen.fromExtra(Object? extra) => switch (extra) {
    final FeedbackPrefill prefill => FeedbackScreen(prefill: prefill),
    final FeedbackEntry entry => FeedbackScreen(entry: entry),
    _ => const FeedbackScreen(),
  };

  final FeedbackPrefill? prefill;
  final FeedbackEntry? entry;

  /// Plain words on the chips ([feedbackChoices]).
  static String categoryLabel(FeedbackCategory category) => switch (category) {
    FeedbackCategory.featureIdea ||
    FeedbackCategory.featureRequest => AppStrings.feedbackCategoryIdea,
    FeedbackCategory.other ||
    FeedbackCategory.feedback => AppStrings.feedbackCategoryOther,
    FeedbackCategory.bug ||
    FeedbackCategory.aiResult ||
    FeedbackCategory.payment => AppStrings.feedbackCategoryProblem,
  };

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  late final TextEditingController _message = TextEditingController(
    text: widget.prefill?.message ?? '',
  );

  @override
  void initState() {
    super.initState();
    final prefill = widget.prefill;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(feedbackControllerProvider.notifier)
            .opened(prefill?.entry ?? widget.entry, prefill: prefill);
      }
    });
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedbackControllerProvider);

    return Scaffold(
      appBar: const CustomAppBar(title: AppStrings.feedbackTitle),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.contentMaxWidth,
              ),
              child: state.phase == FeedbackPhase.sent
                  ? const _Thanks()
                  : _Form(state: state, message: _message),
            ),
          ),
        ),
      ),
    );
  }
}

class _Form extends ConsumerWidget {
  const _Form({required this.state, required this.message});

  final FeedbackState state;
  final TextEditingController message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(feedbackControllerProvider.notifier);
    final canReply = ref.watch(feedbackCanReplyProvider);
    final textTheme = Theme.of(context).textTheme;
    final sending = state.phase == FeedbackPhase.sending;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(AppStrings.feedbackIntro, style: textTheme.bodyMedium),
        const SizedBox(height: 20),
        Text(AppStrings.feedbackCategoryLabel, style: textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in feedbackChoices)
              ChoiceChip(
                label: Text(FeedbackScreen.categoryLabel(category)),
                selected: state.choice == category,
                onSelected: sending
                    ? null
                    : (_) => controller.selectCategory(category),
              ),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          controller: message,
          enabled: !sending,
          minLines: 5,
          maxLines: 10,
          maxLength: feedbackMaxLength,
          textCapitalization: TextCapitalization.sentences,
          onChanged: controller.updateMessage,
          decoration: const InputDecoration(
            labelText: AppStrings.feedbackMessageLabel,
            hintText: AppStrings.feedbackMessageHint,
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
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

class _Thanks extends StatelessWidget {
  const _Thanks();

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
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(RouteNames.settingsPath),
        ),
      ],
    );
  }
}
