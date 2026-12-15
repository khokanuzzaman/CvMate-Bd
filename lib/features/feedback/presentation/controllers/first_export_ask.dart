import 'package:careermatebd/shared/services/guidance/guidance_controller.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';
import 'package:careermatebd/shared/services/review/prompt_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firstExportAskProvider = NotifierProvider<FirstExportAskController, bool>(
  FirstExportAskController.new,
);

/// Whether Home shows "Your first CV is ready 🎉 What would make CvMate
/// better for you?". Due after the first successful export and shown once
/// ever, in a launch that has shown no other prompt or coach mark (the
/// first-export sheet, the rating request, the satisfaction question…).
/// When another prompt got there first it stays due for a later launch.
class FirstExportAskController extends Notifier<bool> {
  @override
  bool build() => false;

  /// Shows the card if it is due now.
  void maybeShow() {
    if (state) {
      return;
    }
    final guidance = ref.read(guidanceControllerProvider);
    if (!guidance.has(GuidanceFlag.firstExport) ||
        guidance.has(GuidanceFlag.firstExportAsked)) {
      return;
    }
    if (!ref.read(promptSessionProvider).claim(PromptKind.feedbackAsk)) {
      return;
    }
    ref
        .read(guidanceControllerProvider.notifier)
        .markOnce(GuidanceFlag.firstExportAsked);
    state = true;
  }

  /// "Tell me" or ×: the card goes and never comes back.
  void close() => state = false;
}
