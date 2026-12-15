import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:careermatebd/features/auth/presentation/controllers/auth_session_provider.dart';
import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/feedback/data/feedback_repository.dart';
import 'package:careermatebd/features/feedback/presentation/screens/feedback_screen.dart';
import 'package:careermatebd/features/feedback/presentation/widgets/app_failure_feedback.dart';
import 'package:careermatebd/features/home/presentation/screens/home_screen.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/feedback/app_failure_report.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/core_flow_harness.dart';
import '../../helpers/design_cv.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_cv_repository.dart';
import '../../helpers/routed_screen_harness.dart';

class _FakeFeedbackRepository implements FeedbackRepository {
  final List<Map<String, Object>> sent = [];

  @override
  Future<void> send(FeedbackSubmission submission) async =>
      sent.add(submission.toJson());
}

void main() {
  testWidgets('Home: the link under Quick actions opens the form, tagged '
      'with its entry', (tester) async {
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);
    await pumpRoutedScreen(
      tester,
      path: RouteNames.homePath,
      screen: const HomeScreen(),
      surface: const Size(390, 1600),
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        cvRepositoryProvider.overrideWithValue(FakeCvRepository([designCv()])),
        analyticsServiceProvider.overrideWithValue(RecordingAnalytics()),
      ],
    );

    final link = find.text(AppStrings.homeMessageDeveloper);
    expect(
      tester.getTopLeft(link).dy,
      greaterThan(tester.getTopLeft(find.text(AppStrings.actionTrackJob)).dy),
    );
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();

    expect(find.text(placeholderFor(RouteNames.feedbackPath)), findsOneWidget);
    expect(find.text(extraTextFor(FeedbackEntry.home)), findsOneWidget);
  });

  testWidgets('the form says who reads it, logs its entry, and sends Idea as '
      'feature_idea', (tester) async {
    final repository = _FakeFeedbackRepository();
    final analytics = RecordingAnalytics();
    await pumpRoutedScreen(
      tester,
      path: RouteNames.feedbackPath,
      screen: FeedbackScreen.fromExtra(FeedbackEntry.settings),
      overrides: [
        analyticsServiceProvider.overrideWithValue(analytics),
        feedbackRepositoryProvider.overrideWithValue(repository),
        currentAuthUserProvider.overrideWithValue(null),
      ],
    );

    expect(find.text(AppStrings.feedbackIntro), findsOneWidget);
    expect(analytics.paramsFor('feedback_open').single, {'entry': 'settings'});
    expect(
      tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .map((chip) => (chip.label as Text).data),
      [
        AppStrings.feedbackCategoryProblem,
        AppStrings.feedbackCategoryIdea,
        AppStrings.feedbackCategoryOther,
      ],
    );

    await tester.tap(find.text(AppStrings.feedbackCategoryIdea));
    await tester.enterText(find.byType(TextField), 'Job alerts please');
    await tester.pump();
    await tester.tap(find.text(AppStrings.feedbackSend));
    await tester.pumpAndSettle();

    expect(repository.sent.single['category'], 'feature_idea');
  });

  testWidgets('an export failure offers "Tell me": a Problem '
      'with the screen and error code, never CV text', (tester) async {
    final repository = _FakeFeedbackRepository();
    final analytics = RecordingAnalytics();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showAppFailureSnackBar(
                  context,
                  'PDF export failed.',
                  const AppFailureReport(
                    screen: FailureScreen.cvPreview,
                    code: AppFailureCodes.pdfShareFailed,
                  ),
                ),
                child: const Text('export'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: RouteNames.feedbackPath,
          builder: (context, state) => FeedbackScreen.fromExtra(state.extra),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          analyticsServiceProvider.overrideWithValue(analytics),
          feedbackRepositoryProvider.overrideWithValue(repository),
          currentAuthUserProvider.overrideWithValue(null),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.tap(find.text('export'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.aiFailureTellUsShort));
    await tester.pumpAndSettle();

    expect(analytics.paramsFor('feedback_open').single, {'entry': 'app_error'});
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      AppStrings.feedbackAppFailurePrefill('cv_preview', 'pdf_share_failed'),
    );
    expect(
      tester
          .widget<ChoiceChip>(
            find.widgetWithText(ChoiceChip, AppStrings.feedbackCategoryProblem),
          )
          .selected,
      isTrue,
    );
    await tester.enterText(
      find.byType(TextField),
      '${AppStrings.feedbackAppFailurePrefill('cv_preview', 'pdf_share_failed')}'
      'Nothing happened',
    );
    await tester.pump();
    await tester.tap(find.text(AppStrings.feedbackSend));
    await tester.pumpAndSettle();
    expect(repository.sent.single['category'], 'bug');
  });
}
