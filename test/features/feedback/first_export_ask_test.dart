import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/feedback/presentation/controllers/first_export_ask.dart';
import 'package:careermatebd/features/guidance/domain/builder_tips.dart';
import 'package:careermatebd/features/guidance/presentation/controllers/builder_tips_controller.dart';
import 'package:careermatebd/features/home/presentation/screens/home_screen.dart';
import 'package:careermatebd/shared/services/analytics/analytics_params.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';
import 'package:careermatebd/shared/services/review/prompt_session.dart';
import 'package:careermatebd/shared/services/review/review_prompt_store.dart';
import 'package:careermatebd/shared/services/review/review_prompter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/core_flow_harness.dart';
import '../../helpers/design_cv.dart';
import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_cv_repository.dart';
import '../../helpers/routed_screen_harness.dart';

Future<RoutedScreen> _home(
  WidgetTester tester,
  MemoryGuidanceStore store, {
  List<Override> overrides = const [],
}) async {
  final auth = FakeAuthRepository();
  addTearDown(auth.dispose);
  return pumpRoutedScreen(
    tester,
    path: RouteNames.homePath,
    screen: const HomeScreen(),
    surface: const Size(390, 1600),
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      cvRepositoryProvider.overrideWithValue(FakeCvRepository([designCv()])),
      guidanceStoreProvider.overrideWithValue(store),
      analyticsServiceProvider.overrideWithValue(RecordingAnalytics()),
      ...overrides,
    ],
  );
}

class _FakeReviewPlatform implements ReviewPlatform {
  int requests = 0;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<void> requestReview() async => requests++;

  @override
  Future<void> openStoreListing() async {}
}

void main() {
  testWidgets('after the first export Home asks once; "Tell me" opens the '
      'form tagged first_export, and the card never returns', (tester) async {
    final store = MemoryGuidanceStore({GuidanceFlag.firstExport});
    await _home(tester, store);

    expect(find.text(AppStrings.firstExportAskTitle), findsOneWidget);
    expect(store.flags, contains(GuidanceFlag.firstExportAsked));

    await tester.tap(find.text(AppStrings.firstExportAskTellMe));
    await tester.pumpAndSettle();
    expect(find.text(placeholderFor(RouteNames.feedbackPath)), findsOneWidget);
    expect(find.text(extraTextFor(FeedbackEntry.firstExport)), findsOneWidget);

    // A later launch: already asked.
    await _home(tester, store);
    expect(find.text(AppStrings.firstExportAskTitle), findsNothing);
  });

  testWidgets('× closes it; no card before the first export', (tester) async {
    await _home(tester, MemoryGuidanceStore());
    expect(find.text(AppStrings.firstExportAskTitle), findsNothing);

    await _home(tester, MemoryGuidanceStore({GuidanceFlag.firstExport}));
    await tester.tap(find.byTooltip(AppStrings.firstExportAskClose));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.firstExportAskTitle), findsNothing);
  });

  testWidgets('not in a launch that showed another prompt: it stays due', (
    tester,
  ) async {
    final store = MemoryGuidanceStore({GuidanceFlag.firstExport});
    final session = PromptSession()..recordShown(PromptKind.rating);
    await _home(
      tester,
      store,
      overrides: [promptSessionProvider.overrideWithValue(session)],
    );

    expect(find.text(AppStrings.firstExportAskTitle), findsNothing);
    expect(store.flags, isNot(contains(GuidanceFlag.firstExportAsked)));
  });

  test('a coach mark in this launch holds it back; once shown, the rating '
      'and satisfaction prompts wait for another launch', () {
    ProviderContainer launch() {
      final container = ProviderContainer(
        overrides: [
          guidanceStoreProvider.overrideWithValue(
            MemoryGuidanceStore({GuidanceFlag.firstExport}),
          ),
          analyticsServiceProvider.overrideWithValue(RecordingAnalytics()),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    final withTip = launch();
    withTip.read(builderTipsControllerProvider).shown(BuilderTip.progress);
    withTip.read(firstExportAskProvider.notifier).maybeShow();
    expect(withTip.read(firstExportAskProvider), isFalse);

    final asked = launch();
    asked.read(firstExportAskProvider.notifier).maybeShow();
    expect(asked.read(firstExportAskProvider), isTrue);
    final session = asked.read(promptSessionProvider);
    expect(session.has(PromptKind.feedbackAsk), isTrue);
    expect(session.claim(PromptKind.csat), isFalse);
  });

  test('no rating request in a launch that showed the card', () async {
    Future<int> requestsAfterTwoExports(PromptSession session) async {
      final platform = _FakeReviewPlatform();
      final prompter = ReviewPrompter(
        store: MemoryReviewPromptStore(
          const ReviewPromptRecord(launches: 1, successfulExports: 1),
        ),
        platform: platform,
        analytics: RecordingAnalytics(),
        session: session,
      );
      await prompter.recordLaunch();
      await prompter.onExportSucceeded();
      return platform.requests;
    }

    expect(await requestsAfterTwoExports(PromptSession()), 1);
    expect(
      await requestsAfterTwoExports(
        PromptSession()..recordShown(PromptKind.feedbackAsk),
      ),
      0,
    );
  });
}
