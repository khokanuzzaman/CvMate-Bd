import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The last AI request that really failed: which action and its error code.
/// Never the prompt, the CV or the answer.
class AiFailureReport {
  const AiFailureReport({required this.action, required this.code});

  final AiAction action;
  final String code;
}

/// Set by `AiTelemetry` when an AI request fails (not for normal states such
/// as the quota or offline), cleared when the next one starts. Screens show
/// "Something went wrong? Tell us" next to their error while it is set.
final lastAiFailureProvider =
    NotifierProvider<LastAiFailureController, AiFailureReport?>(
      LastAiFailureController.new,
    );

class LastAiFailureController extends Notifier<AiFailureReport?> {
  @override
  AiFailureReport? build() => null;

  void report(AiFailureReport failure) => state = failure;

  void clear() => state = null;
}
