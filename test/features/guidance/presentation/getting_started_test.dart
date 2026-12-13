import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/guidance/domain/getting_started.dart';
import 'package:careermatebd/features/home/presentation/screens/home_screen.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/core_flow_harness.dart';
import '../../../helpers/design_cv.dart';
import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_cv_repository.dart';
import '../../../helpers/routed_screen_harness.dart';

void main() {
  test('only onboarding v2 users get it; it hides when all done', () {
    expect(
      GettingStarted.of(available: true, done: {}, cvs: const []),
      isNull,
      reason: 'installed before onboarding v2',
    );

    final fresh = GettingStarted.of(
      available: true,
      done: {GuidanceFlag.checklistEligible},
      cvs: const [],
    )!;
    expect(fresh.doneCount, 0);
    expect(fresh.visible, isTrue);

    final all = GettingStarted.of(
      available: true,
      done: {
        GuidanceFlag.checklistEligible,
        GuidanceFlag.firstAiUsed,
        GuidanceFlag.templatePicked,
        GuidanceFlag.firstExport,
      },
      cvs: [designCv()],
    )!;
    expect(all.allDone, isTrue);
    expect(all.visible, isFalse);
  });

  testWidgets('Home shows checklist progress; close hides it for good', (
    tester,
  ) async {
    final store = MemoryGuidanceStore({
      GuidanceFlag.checklistEligible,
      GuidanceFlag.firstAiUsed,
    });
    final analytics = RecordingAnalytics();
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
        guidanceStoreProvider.overrideWithValue(store),
        analyticsServiceProvider.overrideWithValue(analytics),
      ],
    );
    await tester.pumpAndSettle();

    // A CV, 3+ sections and AI: 3 of 5.
    expect(find.text(AppStrings.checklistTitle), findsOneWidget);
    expect(find.text(AppStrings.checklistProgress(3, 5)), findsOneWidget);
    expect(find.text('3/5'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        AppStrings.checklistItemDone(AppStrings.checklistCreateCv),
      ),
      findsOneWidget,
    );
    expect(
      analytics.paramsFor('checklist_item_done').map((p) => p['item']),
      unorderedEquals(['create_cv', 'fill_sections', 'try_ai']),
    );

    await tester.tap(find.byTooltip(AppStrings.checklistHide));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.checklistTitle), findsNothing);
    expect(store.flags, contains(GuidanceFlag.checklistDismissed));
    expect(analytics.paramsFor('checklist_dismissed'), hasLength(1));
  });
}
