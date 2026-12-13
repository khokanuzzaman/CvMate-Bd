import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/feedback/data/feedback_repository.dart';
import 'package:careermatebd/features/feedback/presentation/controllers/next_feature_survey.dart';
import 'package:careermatebd/features/feedback/presentation/widgets/next_feature_survey_sheet.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/survey/next_feature_survey_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/core_flow_harness.dart';

class _FakeFeedbackRepository implements FeedbackRepository {
  final List<Map<String, Object>> sent = [];

  @override
  Future<void> send(FeedbackSubmission submission) async =>
      sent.add(submission.toJson());
}

void main() {
  late DateTime now;
  late MemoryNextFeatureSurveyStore store;

  NextFeatureSurvey survey() => NextFeatureSurvey(
    store: store,
    analytics: RecordingAnalytics(),
    feedback: _FakeFeedbackRepository(),
    now: () => now,
  );

  setUp(() {
    now = DateTime(2026, 12, 10, 9);
    store = MemoryNextFeatureSurveyStore();
  });

  test('due after the 3rd export, and only once ever', () async {
    expect(await survey().claimTurn(), isFalse, reason: 'day 0, no exports');
    for (var i = 0; i < 2; i++) {
      await recordExportForNextFeatureSurvey(store);
    }
    expect(await survey().claimTurn(), isFalse, reason: '2 exports');

    await recordExportForNextFeatureSurvey(store);
    expect(await survey().claimTurn(), isTrue);
    expect(await survey().claimTurn(), isFalse, reason: 'shown once');

    now = now.add(const Duration(days: 30));
    expect(await survey().claimTurn(), isFalse);
  });

  test('due on day 7 without exports', () async {
    expect(await survey().claimTurn(), isFalse);
    now = now.add(const Duration(days: 6, hours: 23));
    expect(await survey().claimTurn(), isFalse);
    now = now.add(const Duration(hours: 1));
    expect(await survey().claimTurn(), isTrue);
  });

  testWidgets('on Home when due: one tap logs next_feature_vote; a note goes '
      'to feedback', (tester) async {
    store.record = NextFeatureSurveyRecord(
      firstSeenAt: DateTime.now().subtract(const Duration(days: 8)),
    );
    final analytics = RecordingAnalytics();
    final feedback = _FakeFeedbackRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          nextFeatureSurveyStoreProvider.overrideWithValue(store),
          analyticsServiceProvider.overrideWithValue(analytics),
          feedbackRepositoryProvider.overrideWithValue(feedback),
        ],
        child: const MaterialApp(
          home: Scaffold(body: NextFeatureSurveyPrompt()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.nextFeatureTitle), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Gulf salary guide');
    await tester.tap(find.text(AppStrings.nextFeatureJobAlerts));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.nextFeatureTitle), findsNothing);
    expect(analytics.paramsFor('next_feature_vote').single, {
      'choice': 'job_alerts',
    });
    expect(feedback.sent.single, {
      'category': 'other',
      'message': 'Next feature vote (job_alerts): Gulf salary guide',
      'allowReply': false,
    });
    expect(store.record.shown, isTrue);
  });
}
