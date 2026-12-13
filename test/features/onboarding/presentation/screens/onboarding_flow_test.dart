import 'package:careermatebd/app/app.dart';
import 'package:careermatebd/app/constants/app_constants.dart';
import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:careermatebd/features/onboarding/domain/entities/onboarding_answers.dart';
import 'package:careermatebd/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:careermatebd/shared/services/analytics/analytics_service.dart';
import 'package:careermatebd/shared/services/analytics/telemetry_bootstrap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../../helpers/core_flow_harness.dart';
import '../../../../helpers/fake_auth_repository.dart';
import '../../../../helpers/fake_cv_repository.dart';
import '../../../../helpers/fake_onboarding_repository.dart';
import '../../../../helpers/fake_settings_repository.dart';

Future<RecordingAnalytics> _launch(
  WidgetTester tester, {
  required FakeOnboardingRepository onboarding,
  required FakeCvRepository cvs,
}) async {
  final analytics = RecordingAnalytics();
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = FakeAuthRepository();
  addTearDown(auth.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        onboardingRepositoryProvider.overrideWithValue(onboarding),
        cvRepositoryProvider.overrideWithValue(cvs),
        analyticsServiceProvider.overrideWithValue(analytics),
        // The app's telemetry switch would turn analytics off in tests.
        telemetryAllowedInBuildProvider.overrideWithValue(true),
      ],
      child: const CareerMateApp(),
    ),
  );
  await tester.pump(AppConstants.splashDuration);
  await tester.pumpAndSettle();
  return analytics;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Continue walks the 3 cards; Skip jumps to Personalize', (
    tester,
  ) async {
    final analytics = await _launch(
      tester,
      onboarding: FakeOnboardingRepository(),
      cvs: FakeCvRepository(),
    );

    expect(find.text(AppStrings.onboardingBuildTitle), findsOneWidget);
    await _tap(tester, AppStrings.onboardingContinue);
    expect(find.text(AppStrings.onboardingAiTitle), findsOneWidget);
    await _tap(tester, AppStrings.onboardingContinue);
    expect(find.text(AppStrings.onboardingExportTitle), findsOneWidget);
    await _tap(tester, AppStrings.onboardingContinue);
    expect(find.text(AppStrings.onboardingPersonalizeTitle), findsOneWidget);

    // Back to the cards, then Skip from the last one.
    await tester.tap(find.byTooltip(AppStrings.onboardingBack));
    await tester.pumpAndSettle();
    await _tap(tester, AppStrings.onboardingSkip);
    expect(find.text(AppStrings.onboardingPersonalizeTitle), findsOneWidget);

    expect(analytics.paramsFor('onboarding_view').map((p) => p['card']), [
      1,
      2,
      3,
    ]);
    expect(analytics.paramsFor('onboarding_skip'), [
      {'at_card': 3},
    ]);
  });

  testWidgets('Personalize is optional: Continue with no answers', (
    tester,
  ) async {
    final onboarding = FakeOnboardingRepository();
    await _launch(tester, onboarding: onboarding, cvs: FakeCvRepository());

    await _tap(tester, AppStrings.onboardingSkip);
    await _tap(tester, AppStrings.onboardingContinue);
    expect(find.text(AppStrings.onboardingCreateFirstCv), findsOneWidget);
    await _tap(tester, AppStrings.onboardingLookAround);

    expect(find.text(AppStrings.homeTitle), findsOneWidget);
    expect(
      find.text(AppStrings.homeWelcomeEyebrowNew.toUpperCase()),
      findsOneWidget,
    );
    expect(onboarding.seen, isTrue);
    expect(onboarding.answers.goal, isNull);
    expect(onboarding.answers.market, isNull);
  });

  testWidgets('Create my first CV opens the builder at Personal with the '
      'chosen style', (tester) async {
    final onboarding = FakeOnboardingRepository();
    final cvs = FakeCvRepository();
    final analytics = await _launch(tester, onboarding: onboarding, cvs: cvs);

    await _tap(tester, AppStrings.onboardingSkip);
    await _tap(tester, AppStrings.onboardingGoalAbroad);
    await _tap(tester, AppStrings.onboardingMarketGulf);
    await _tap(tester, AppStrings.onboardingContinue);
    await _tap(tester, AppStrings.onboardingCreateFirstCv);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.textContaining('Step 1 of 7'), findsOneWidget);
    final CvProfile cv = cvs.store.values.single;
    expect(cv.style, CvStyle.gulf);
    expect(cv.template, CvTemplate.professional);
    expect(onboarding.answers.goal, OnboardingGoal.jobAbroad);
    expect(onboarding.answers.market, OnboardingMarket.gulf);
    expect(analytics.paramsFor('onboarding_goal'), [
      {'goal': 'job_abroad'},
    ]);
    expect(analytics.paramsFor('onboarding_market'), [
      {'market': 'gulf'},
    ]);
    expect(analytics.paramsFor('onboarding_complete'), [
      {'path': 'create'},
    ]);
    expect(analytics.sink.userProperties, {
      'goal': 'job_abroad',
      'market': 'gulf',
    });

    // Home is underneath the builder.
    final router = GoRouter.of(tester.element(find.textContaining('Step 1')));
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.homeTitle), findsOneWidget);
  });

  testWidgets('existing users (a CV on the device) skip onboarding', (
    tester,
  ) async {
    final onboarding = FakeOnboardingRepository();
    await _launch(
      tester,
      onboarding: onboarding,
      cvs: FakeCvRepository([CvProfile.empty()]),
    );

    expect(find.text(AppStrings.onboardingBuildTitle), findsNothing);
    expect(onboarding.seen, isTrue);
  });
}
