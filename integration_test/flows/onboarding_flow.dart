import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/shared/services/guidance/guidance_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/helpers/printing_mock.dart';
import '../support/qa_harness.dart';

Finder get _continue =>
    find.widgetWithText(PrimaryButton, AppStrings.builderContinue);
Finder _field(String hint) => find.widgetWithText(TextField, hint);

Future<void> _type(WidgetTester tester, String hint, String text) =>
    typeInto(tester, _field(hint), text);

/// Onboarding v2 as a new guest, with first-run guidance on (the
/// `guidance_box` that `main()` opens): welcome cards → Personalize →
/// "Create my first CV" → builder with the progress tip → account sheet →
/// first export → Home checklist → Profile > How to use → Replay intro.
void registerOnboardingFlow() {
  qaTest('onboarding v2: cards → personalize → first CV → guidance', (
    tester,
  ) async {
    final shares = mockSharePlugin(tester);
    await launchApp(tester);
    await HiveGuidanceStore.openBox();

    await waitFor(tester, find.text(AppStrings.onboardingBuildTitle));
    await shot(tester, 'onboarding', 'card-1-build');
    await tapText(tester, AppStrings.onboardingContinue);
    await waitFor(tester, find.text(AppStrings.onboardingAiTitle));
    await shot(tester, 'onboarding', 'card-2-ai');
    await tapText(tester, AppStrings.onboardingContinue);
    await waitFor(tester, find.text(AppStrings.onboardingExportTitle));
    await shot(tester, 'onboarding', 'card-3-export');
    await tapText(tester, AppStrings.onboardingContinue);

    await waitFor(tester, find.text(AppStrings.onboardingPersonalizeTitle));
    await shot(tester, 'onboarding', 'personalize-empty');
    await tapText(tester, AppStrings.onboardingGoalFirstJob);
    await tapText(tester, AppStrings.onboardingMarketBangladesh);
    await shot(tester, 'onboarding', 'personalize-answered');
    await tapText(tester, AppStrings.onboardingContinue);

    await waitFor(tester, find.text(AppStrings.onboardingCreateFirstCv));
    // The same style name the builder shows.
    expect(
      find.textContaining('${AppStrings.styleShortSouthAsia} style'),
      findsOneWidget,
    );
    await shot(tester, 'onboarding', 'start');
    await tapText(
      tester,
      AppStrings.onboardingCreateFirstCv,
      settle: const Duration(seconds: 1),
    );

    // Builder at Personal, in the style Start named, with the progress tip.
    await waitFor(tester, find.textContaining('Step 1 of 7'));
    expect(
      find.text('${AppStrings.styleShortSouthAsia} style'),
      findsOneWidget,
    );
    await waitFor(tester, find.textContaining('short steps, saved'));
    await shot(tester, 'onboarding', 'builder-progress-tip');
    await tapText(tester, AppStrings.tipGotIt);
    expect(find.textContaining('short steps, saved'), findsNothing);

    await _type(tester, AppStrings.builderFullNameHint, 'Ayesha Rahman');
    await _type(tester, AppStrings.builderHeadlineHint, 'Frontend Developer');
    await _type(tester, AppStrings.builderPhoneHint, '01712345678');
    await _type(tester, AppStrings.builderLocationHint, 'Dhaka, BD');
    await _type(tester, AppStrings.builderEmailHint, 'ayesha@email.com');
    await tapOn(tester, _continue);

    await waitFor(tester, find.textContaining('Step 2 of 7'));
    await tapText(tester, AppStrings.builderAddFirstDegree);
    await _type(tester, AppStrings.builderDegreeHint, 'BSc in CSE');
    await _type(tester, AppStrings.builderInstitutionHint, 'Dhaka University');
    await _type(tester, AppStrings.builderEducationDatesHint, '2018 — 2022');
    await tapOn(tester, _continue);

    // A name and one section: the guest account sheet, once.
    await waitFor(tester, find.text(AppStrings.accountPromptTitle));
    expect(
      find.text(AppStrings.tipPreview),
      findsNothing,
      reason: 'one overlay at a time',
    );
    await shot(tester, 'onboarding', 'account-sheet');
    await tapText(tester, AppStrings.accountPromptLater);
    await waitGone(tester, find.text(AppStrings.accountPromptTitle));

    // Preview tip from the 3rd page on.
    await waitFor(tester, find.text(AppStrings.tipPreview));
    await shot(tester, 'onboarding', 'builder-preview-tip');
    await tapOn(tester, find.byIcon(Icons.visibility_outlined));

    // First export: "Your CV is ready".
    await waitFor(tester, find.text(AppStrings.previewExport));
    await waitForPreviewPdf(tester);
    await tapText(
      tester,
      AppStrings.previewExport,
      settle: const Duration(seconds: 3),
    );
    expect(shares, isNotEmpty, reason: 'the first export reaches sharing');
    await waitFor(tester, find.text(AppStrings.firstExportTitle));
    await shot(tester, 'onboarding', 'first-export-sheet');
    await tester.tapAt(const Offset(20, 120)); // the barrier
    await pumpFor(tester, const Duration(milliseconds: 600));
    await waitGone(tester, find.text(AppStrings.firstExportTitle));

    // Home: "Welcome" and the checklist.
    await goBack(tester);
    await goBack(tester);
    await waitFor(tester, find.text(AppStrings.checklistTitle));
    expect(
      find.text(AppStrings.homeWelcomeEyebrowNew.toUpperCase()),
      findsOneWidget,
    );
    await shot(tester, 'onboarding', 'home-checklist');

    // Profile > How to use CvMate > Replay intro.
    await tapText(tester, 'Profile');
    await tapText(tester, AppStrings.howToTitle);
    await waitFor(tester, find.text(AppStrings.howToBuildTitle));
    await shot(tester, 'onboarding', 'how-to-use');
    await tapText(tester, AppStrings.profileReplayIntro);
    await waitFor(tester, find.text(AppStrings.onboardingBuildTitle));
    await shot(tester, 'onboarding', 'replay-intro');
    await tapText(tester, AppStrings.onboardingSkip);
    await waitFor(tester, find.text(AppStrings.howToBuildTitle));
  });
}
