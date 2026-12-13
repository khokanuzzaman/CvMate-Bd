import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/errors/failure.dart';
import 'package:careermatebd/features/auth/presentation/controllers/auth_session_provider.dart';
import 'package:careermatebd/features/feedback/data/feedback_repository.dart';
import 'package:careermatebd/features/feedback/presentation/feedback_prefill.dart';
import 'package:careermatebd/features/feedback/presentation/screens/feedback_screen.dart';
import 'package:careermatebd/features/feedback/presentation/widgets/ai_failure_feedback_link.dart';
import 'package:careermatebd/shared/services/ai/ai_server_client.dart';
import 'package:careermatebd/shared/services/ai/ai_telemetry.dart';
import 'package:careermatebd/shared/services/ai/last_ai_failure.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/crash/crash_reporter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/core_flow_harness.dart';

class _NullCrashSink implements CrashSink {
  @override
  Future<void> record(
    ScrubbedError error,
    StackTrace stack, {
    required bool fatal,
  }) async {}

  @override
  Future<void> setUserId(String id) async {}

  @override
  Future<void> setCollectionEnabled(bool enabled) async {}

  @override
  Future<void> deleteUnsent() async {}
}

class _FakeFeedbackRepository implements FeedbackRepository {
  final List<Map<String, Object>> sent = [];

  @override
  Future<void> send(FeedbackSubmission submission) async =>
      sent.add(submission.toJson());
}

void main() {
  test('a real AI failure is remembered with its action and code; normal '
      'states are not, and the next request clears it', () {
    final container = ProviderContainer(
      overrides: [
        analyticsServiceProvider.overrideWithValue(RecordingAnalytics()),
        crashReporterProvider.overrideWithValue(
          CrashReporter(sink: _NullCrashSink()),
        ),
      ],
    );
    addTearDown(container.dispose);
    final telemetry = container.read(aiTelemetryProvider);

    telemetry.finished(
      AiAction.coverLetter,
      const Failure('Out of AI actions', code: AiFailureCodes.quotaExceeded),
      Duration.zero,
    );
    expect(container.read(lastAiFailureProvider), isNull);

    telemetry.finished(
      AiAction.tailorCv,
      const Failure('Try again', code: AiFailureCodes.unavailable),
      Duration.zero,
    );
    final failure = container.read(lastAiFailureProvider)!;
    expect(failure.action, AiAction.tailorCv);
    expect(failure.code, AiFailureCodes.unavailable);

    telemetry.started(AiAction.tailorCv);
    expect(container.read(lastAiFailureProvider), isNull);
  });

  testWidgets('"Tell us" opens the form with the action and error code; '
      'Feature idea is a category', (tester) async {
    final repository = _FakeFeedbackRepository();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              const Scaffold(body: AiFailureFeedbackLink()),
        ),
        GoRoute(
          path: '/feedback',
          builder: (context, state) =>
              FeedbackScreen(prefill: state.extra as FeedbackPrefill?),
        ),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        analyticsServiceProvider.overrideWithValue(RecordingAnalytics()),
        feedbackRepositoryProvider.overrideWithValue(repository),
        currentAuthUserProvider.overrideWithValue(null),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    expect(find.text(AppStrings.aiFailureTellUs), findsNothing);

    container
        .read(lastAiFailureProvider.notifier)
        .report(
          const AiFailureReport(
            action: AiAction.tailorCv,
            code: AiFailureCodes.unavailable,
          ),
        );
    await tester.pump();
    await tester.tap(find.text(AppStrings.aiFailureTellUs));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.feedbackCategoryFeatureIdea), findsOneWidget);
    final aiChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, AppStrings.feedbackCategoryAi),
    );
    expect(aiChip.selected, isTrue);

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      AppStrings.feedbackAiFailurePrefill('tailor_cv', 'ai_unavailable'),
    );
    await tester.enterText(
      find.byType(TextField),
      '${AppStrings.feedbackAiFailurePrefill('tailor_cv', 'ai_unavailable')}'
      'It spun forever',
    );
    await tester.pump();
    await tester.tap(find.text(AppStrings.feedbackSend));
    await tester.pumpAndSettle();

    expect(repository.sent.single['category'], 'ai_result');
    expect(
      repository.sent.single['message'],
      'AI action: tailor_cv\nError code: ai_unavailable\n\n'
      'What happened: It spun forever',
    );
    expect(FeedbackCategory.featureIdea.wire, 'feature_idea');
  });
}
