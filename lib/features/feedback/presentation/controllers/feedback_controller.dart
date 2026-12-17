import 'dart:async';
import 'dart:typed_data';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/errors/app_exception.dart';
import 'package:careermatebd/features/auth/presentation/controllers/auth_session_provider.dart';
import 'package:careermatebd/features/feedback/data/feedback_diagnostics.dart';
import 'package:careermatebd/features/feedback/data/feedback_repository.dart';
import 'package:careermatebd/features/feedback/data/screenshot_picker.dart';
import 'package:careermatebd/features/feedback/presentation/feedback_prefill.dart';
import 'package:careermatebd/shared/services/ai/ai_server_client.dart';
import 'package:careermatebd/shared/services/analytics/analytics_events.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/crash/crash_reporter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum FeedbackPhase { editing, sending, sent }

class FeedbackState {
  const FeedbackState({
    this.category,
    this.message = '',
    this.steps = '',
    this.score,
    this.screenshot,
    this.attachDiagnostics = false,
    this.allowReply = false,
    this.phase = FeedbackPhase.editing,
    this.errorMessage,
  });

  final FeedbackCategory? category;
  final String message;

  /// Bug reports: optional steps to reproduce, sent after the message.
  final String steps;

  /// Share feedback: the 1-5 satisfaction score (required there).
  final int? score;

  /// Bug reports: one optional screenshot (JPEG or PNG bytes).
  final Uint8List? screenshot;
  final bool attachDiagnostics;

  /// Off by default; only offered to users signed in with an email.
  final bool allowReply;
  final FeedbackPhase phase;
  final String? errorMessage;

  /// The chip shown as selected. An AI-result or payment report (prefilled
  /// after an AI error) shows as a Problem but keeps its own server type.
  FeedbackCategory? get choice => switch (category) {
    FeedbackCategory.aiResult ||
    FeedbackCategory.payment => FeedbackCategory.bug,
    FeedbackCategory.featureIdea => FeedbackCategory.featureRequest,
    final other => other,
  };

  /// What is sent: the message, then the steps (if any). A rating with no
  /// words still sends a short placeholder (the server needs a message).
  String get composedMessage {
    final text = message.trim();
    final steps = this.steps.trim();
    final body = steps.isEmpty
        ? text
        : '$text\n\n${AppStrings.feedbackStepsHeading}\n$steps';
    if (body.isEmpty && category == FeedbackCategory.feedback) {
      return AppStrings.feedbackRatingOnly;
    }
    return body;
  }

  bool get canSend {
    if (phase != FeedbackPhase.editing || category == null) {
      return false;
    }
    if (composedMessage.length > feedbackMaxLength) {
      return false;
    }
    return category == FeedbackCategory.feedback
        ? score != null
        : message.trim().isNotEmpty;
  }

  FeedbackState copyWith({
    FeedbackCategory? category,
    String? message,
    String? steps,
    int? score,
    Uint8List? screenshot,
    bool clearScreenshot = false,
    bool? attachDiagnostics,
    bool? allowReply,
    FeedbackPhase? phase,
    String? errorMessage,
  }) {
    return FeedbackState(
      category: category ?? this.category,
      message: message ?? this.message,
      steps: steps ?? this.steps,
      score: score ?? this.score,
      screenshot: clearScreenshot ? null : screenshot ?? this.screenshot,
      attachDiagnostics: attachDiagnostics ?? this.attachDiagnostics,
      allowReply: allowReply ?? this.allowReply,
      phase: phase ?? this.phase,
      errorMessage: errorMessage,
    );
  }
}

/// The "Message the developer" chips, in order: Problem, Idea, Other. An
/// idea is sent as a feature request.
const List<FeedbackCategory> feedbackChoices = [
  FeedbackCategory.bug,
  FeedbackCategory.featureRequest,
  FeedbackCategory.other,
];

/// Whether "You may reply to me" can be offered: signed in with an email
/// (guests have no email to reply to).
final feedbackCanReplyProvider = Provider.autoDispose<bool>((ref) {
  final user = ref.watch(currentAuthUserProvider);
  return user != null && !user.isAnonymous && user.email.trim().isNotEmpty;
});

final feedbackControllerProvider =
    NotifierProvider.autoDispose<FeedbackController, FeedbackState>(
      FeedbackController.new,
    );

/// "Message the developer": the feedback form.
class FeedbackController extends Notifier<FeedbackState> {
  @override
  FeedbackState build() => const FeedbackState();

  /// The form opened from [entry] (null for a deep link); [prefill] when
  /// opened from a specific place (e.g. after an AI error). [category] fixes
  /// the type for the Help & feedback forms (bug, feature request,
  /// feedback); a prefill's own category wins.
  void opened(
    FeedbackEntry? entry, {
    FeedbackPrefill? prefill,
    FeedbackCategory? category,
  }) {
    unawaited(
      ref
          .read(analyticsServiceProvider)
          .log(AnalyticsEvent.feedbackOpen(entry)),
    );
    if (category != null) {
      state = state.copyWith(category: category);
    }
    if (prefill != null) {
      state = state.copyWith(
        category: prefill.category,
        message: prefill.message,
        score: prefill.score,
      );
    }
  }

  void updateSteps(String steps) => state = state.copyWith(steps: steps);

  void setScore(int score) => state = state.copyWith(score: score);

  /// [bytes] from the picker; null removes the screenshot.
  void setScreenshot(Uint8List? bytes) => state = bytes == null
      ? state.copyWith(clearScreenshot: true)
      : state.copyWith(screenshot: bytes);

  /// Picks one screenshot; more than 2 MB is refused with a message.
  Future<void> pickScreenshot() async {
    try {
      final bytes = await ref.read(screenshotPickerProvider).pick();
      if (bytes == null || !ref.mounted) {
        return;
      }
      if (bytes.length > feedbackScreenshotMaxBytes) {
        state = state.copyWith(errorMessage: AppStrings.screenshotTooLarge);
        return;
      }
      state = state.copyWith(screenshot: bytes);
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(errorMessage: AppStrings.screenshotFailed);
      }
    }
  }

  void selectCategory(FeedbackCategory category) =>
      state = state.copyWith(category: category);

  void updateMessage(String message) =>
      state = state.copyWith(message: message);

  void setAttachDiagnostics(bool value) =>
      state = state.copyWith(attachDiagnostics: value);

  void setAllowReply(bool value) => state = state.copyWith(allowReply: value);

  Future<void> send() async {
    final category = state.category;
    if (!state.canSend || category == null) {
      return;
    }
    state = state.copyWith(phase: FeedbackPhase.sending);
    try {
      final diagnostics = state.attachDiagnostics
          ? await ref.read(feedbackDiagnosticsReaderProvider)()
          : null;
      await ref
          .read(feedbackRepositoryProvider)
          .send(
            FeedbackSubmission(
              category: category,
              message: state.composedMessage,
              allowReply:
                  state.allowReply && ref.read(feedbackCanReplyProvider),
              diagnostics: diagnostics,
              score: category == FeedbackCategory.feedback ? state.score : null,
              screenshot: category == FeedbackCategory.bug
                  ? state.screenshot
                  : null,
            ),
          );
      unawaited(
        ref
            .read(analyticsServiceProvider)
            .log(
              AnalyticsEvent.feedbackSent(
                category,
                diagnostics: diagnostics != null,
              ),
            ),
      );
      if (ref.mounted) {
        state = state.copyWith(phase: FeedbackPhase.sent);
      }
    } catch (error) {
      final code = error is AppException
          ? error.code ?? AiFailureCodes.failed
          : 'feedback_failed';
      unawaited(
        ref
            .read(crashReporterProvider)
            .recordNonFatal(CrashArea.feedback, code),
      );
      if (ref.mounted) {
        state = state.copyWith(
          phase: FeedbackPhase.editing,
          errorMessage: error is AppException
              ? error.message
              : AppStrings.feedbackSendFailed,
        );
      }
    }
  }
}
