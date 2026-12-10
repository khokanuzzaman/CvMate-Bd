import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/guidance/domain/builder_tips.dart';
import 'package:careermatebd/features/guidance/presentation/widgets/coach_mark.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/builder_harness.dart';
import '../../../helpers/core_flow_harness.dart';
import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_cv_repository.dart';

Finder get _progressTip => find.textContaining('short steps, saved');

void main() {
  test('never two tips at once, in order: progress, AI improve, preview', () {
    BuilderTip? active(Set<GuidanceFlag> done, {int page = 0}) =>
        BuilderTip.active(
          available: true,
          done: done,
          onSummary: page == 6,
          pageIndex: page,
          isLastPage: page == 6,
        );

    expect(active({}, page: 6), BuilderTip.progress);
    expect(active({GuidanceFlag.tipProgress}, page: 0), isNull);
    expect(active({GuidanceFlag.tipProgress}, page: 6), BuilderTip.aiImprove);
    expect(
      active({GuidanceFlag.tipProgress, GuidanceFlag.tipAiImprove}, page: 6),
      BuilderTip.preview,
    );
    expect(
      BuilderTip.active(
        available: false,
        done: {},
        onSummary: false,
        pageIndex: 0,
        isLastPage: false,
      ),
      isNull,
    );
  });

  testWidgets('the progress tip shows once: "Got it" retires it for good', (
    tester,
  ) async {
    final store = MemoryGuidanceStore();
    final analytics = RecordingAnalytics();
    final cv = CvProfile.empty();
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);
    Future<void> openBuilder() => pumpBuilderApp(
      tester,
      repository: FakeCvRepository([cv]),
      loadDraftId: cv.id,
      overrides: [
        guidanceStoreProvider.overrideWithValue(store),
        analyticsServiceProvider.overrideWithValue(analytics),
        authRepositoryProvider.overrideWithValue(auth),
      ],
    );

    await openBuilder();
    expect(_progressTip, findsOneWidget);
    expect(find.byType(CoachMark), findsOneWidget);
    expect(analytics.paramsFor('tip_shown'), [
      {'tip_id': 'progress'},
    ]);

    await tester.tap(find.text(AppStrings.tipGotIt));
    await tester.pumpAndSettle();
    expect(_progressTip, findsNothing);
    expect(store.flags, contains(GuidanceFlag.tipProgress));
    expect(analytics.paramsFor('tip_dismissed'), [
      {'tip_id': 'progress'},
    ]);

    // A new app session with the same storage: not shown again.
    await openBuilder();
    expect(_progressTip, findsNothing);
    expect(find.byType(CoachMark), findsNothing);
  });
}
