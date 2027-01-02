# Design Studio Demand Check (1.1) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a "Make my own design" card to the design picker that explains Design Studio, asks one price question and logs three analytics events.

**Architecture:** A small Hive store remembers the answer on the device. A plain `StudioDemand` class does the logging and saving, so the widgets hold no logic. The card and its bottom sheet are separate widgets; the picker only places the card.

**Tech Stack:** Flutter (pinned with fvm), Riverpod, Hive, Firebase Analytics through `AnalyticsService`.

**Spec:** `docs/superpowers/specs/2027-01-02-design-studio-demand-check-design.md`

## Global Constraints

- **Nothing goes into 1.0.** Create `feat/studio-demand-check` from `main` only when 1.0 is approved, or keep its PR a draft until then. `main` must stay free of this change in case App Review asks for a 1.0 fix build.
- All copy goes in `AppStrings`, exactly as in the spec's "Exact copy" section.
- No builder, PDF, purchase or AI code. No new packages. No server call.
- Event params are enum values only. No free text.
- The card and sheet never change the selected design.
- Run Flutter as `fvm flutter`. Format only the files you create: the repo is not `dart format` clean.
- Stage by explicit path. `analysis_options.yaml` and the `linux/`, `macos/` and `windows/` plugin files have unrelated local changes.

## Review Focus

- Double tap on an answer: one event, one saved answer (Task 2).
- Plan still loading, or unknown: `plan` is `free`, with no crash or wait (Task 2).
- Saving the answer fails: the thank-you still shows and nothing is logged, so asking again later can't count twice (Task 2).
- Small phone with large text: the sheet scrolls and every button can be reached (Task 3).
- A design picked but not confirmed: still picked after the sheet closes (Task 4).

## Files

| File | Responsibility |
|---|---|
| Create `lib/shared/services/survey/studio_demand_store.dart` | Remembers the answer (Hive, memory for tests) |
| Create `lib/features/cv_builder/presentation/controllers/studio_demand.dart` | Logs events, picks the price, saves the answer |
| Create `lib/features/cv_builder/presentation/widgets/studio_explainer_sheet.dart` | Explainer, price question, thank-you |
| Create `lib/features/cv_builder/presentation/widgets/studio_card.dart` | The card, and when it counts as seen |
| Modify `cv_template_screen.dart`, `analytics_params.dart`, `analytics_events.dart`, `app_strings.dart`, `main.dart`, `docs/ANALYTICS_EVENTS.md` | Wiring, events, copy |

---

### Task 1: Analytics events

**Files:**
- Modify: `lib/shared/services/analytics/analytics_params.dart`, `lib/shared/services/analytics/analytics_events.dart`, `docs/ANALYTICS_EVENTS.md`
- Test: `test/shared/services/analytics/analytics_schema_test.dart`

**Interfaces:**
- Consumes: the existing `PlanProperty { free, pro }`.
- Produces:
  - `enum StudioAnswer implements AnalyticsValue { yes, maybe, no }`, `wire` = `name`
  - `enum StudioPrice implements AnalyticsValue { usd799, bdt499 }`, `wire` = `'usd_7_99'` / `'bdt_499'`, written out because `_snake` would not add those underscores
  - `static const AnalyticsEvent.studioCardView`, `static const AnalyticsEvent.studioExplainerOpen`
  - `factory AnalyticsEvent.studioPriceAnswer(StudioAnswer answer, {required StudioPrice price, required PlanProperty plan})`

- [ ] **Step 1: Add the events to `_everyEvent()`**

```dart
AnalyticsEvent.studioCardView,
AnalyticsEvent.studioExplainerOpen,
for (final answer in StudioAnswer.values)
  for (final price in StudioPrice.values)
    for (final plan in PlanProperty.values)
      AnalyticsEvent.studioPriceAnswer(answer, price: price, plan: plan),
```

- [ ] **Step 2: Run it and see it fail**

Run: `fvm flutter test test/shared/services/analytics/analytics_schema_test.dart`
Expected: FAIL, `studioCardView` is not defined.

- [ ] **Step 3: Add the enums, factories and schema entries**

Event names: `studio_card_view`, `studio_explainer_open`, `studio_price_answer`. The last one allows `answer`, `price` and `plan`, each limited with `_wires(...)`.

- [ ] **Step 4: Document them** in the "Surveys" table of `docs/ANALYTICS_EVENTS.md`, using the spec's "Fires when" wording.

- [ ] **Step 5: Run the test again.** Expected: PASS.

- [ ] **Step 6: Commit** the four files: `feat(analytics): add Design Studio demand events`

---

### Task 2: Store and `StudioDemand`

**Files:**
- Create: `lib/shared/services/survey/studio_demand_store.dart`, `lib/features/cv_builder/presentation/controllers/studio_demand.dart`
- Modify: `lib/main.dart` (open the box after `HiveWhatsNewStore.openBox()`)
- Test: `test/features/cv_builder/presentation/controllers/studio_demand_test.dart`

**Interfaces:**
- Consumes: Task 1's enums and events; `aiEntitlementProvider` with `AiEntitlement.isProAt(DateTime)`; `CvStyle`.
- Produces:

```dart
abstract class StudioDemandStore {
  bool get isAvailable;            // false when the box is not open
  StudioAnswer? get answer;        // null when unanswered or unreadable
  Future<void> save(StudioAnswer answer);
}
// HiveStudioDemandStore: Box<String> 'studio_demand_box', key 'answer', value = wire
// MemoryStudioDemandStore([StudioAnswer? answer]), isAvailable = true
final studioDemandStoreProvider = Provider<StudioDemandStore>(...);

class StudioDemand {
  bool get canAsk;                 // store.isAvailable
  StudioAnswer? get answer;
  void cardSeen();
  void explainerOpened();          // logs only while answer == null
  Future<void> submit(StudioAnswer answer, StudioPrice price); // never throws
  static StudioPrice priceFor(CvStyle style); // southAsia: bdt499, others: usd799
}
final studioDemandProvider = Provider<StudioDemand>(...);
```

`StudioDemand` takes the store, the `AnalyticsService` and a `PlanProperty Function() plan`. The provider builds `plan` with `ref.read` inside the closure, so the plan is read when the user answers. Loading or null means `PlanProperty.free`.

- [ ] **Step 1: Write the failing tests** (plain `test`, with `RecordingAnalytics` from `core_flow_harness.dart`)

```dart
test('an answer is saved and logged once, with price and plan', () async {
  // plan: pro. Two submits started together, like a double tap.
  await Future.wait([
    demand.submit(StudioAnswer.yes, StudioPrice.bdt499),
    demand.submit(StudioAnswer.yes, StudioPrice.bdt499),
  ]);
  expect(store.answer, StudioAnswer.yes);
  expect(analytics.paramsFor('studio_price_answer'), [
    {'answer': 'yes', 'price': 'bdt_499', 'plan': 'pro'},
  ]);
  demand.explainerOpened();
  expect(analytics.paramsFor('studio_explainer_open'), isEmpty);
});

test('a failed save logs nothing and does not throw', () async {
  // store.save throws
  await demand.submit(StudioAnswer.no, StudioPrice.usd799);
  expect(analytics.events, isEmpty);
});

test('an unknown plan counts as free', () async {
  // ProviderContainer with fakeEntitlementOverrides(FakeAiEntitlementController(null))
  await container.read(studioDemandProvider)
      .submit(StudioAnswer.maybe, StudioPrice.usd799);
  expect(analytics.paramsFor('studio_price_answer').single['plan'], 'free');
});
```

- [ ] **Step 2: Run them.** `fvm flutter test test/features/cv_builder/presentation/controllers/studio_demand_test.dart`. Expected: FAIL, files missing.

- [ ] **Step 3: Implement both files and open the box in `main()`**

Follow `paywall_exit_store.dart` for the store. `submit` ignores calls while one is running or once an answer exists, then saves, then logs.

The answer is kept when an account is deleted, like the other one-time survey flags: it is a device setting, not personal data.

- [ ] **Step 4: Run them again.** Expected: PASS.

- [ ] **Step 5: Commit** the four files: `feat(studio): remember and log the price answer`

---

### Task 3: Explainer sheet

**Files:**
- Create: `lib/features/cv_builder/presentation/widgets/studio_explainer_sheet.dart`
- Modify: `lib/app/constants/app_strings.dart`
- Test: `test/features/cv_builder/presentation/widgets/studio_explainer_sheet_test.dart`

**Interfaces:**
- Consumes: `studioDemandProvider`, `StudioDemand.priceFor`, `StudioAnswer`, `StudioPrice`.
- Produces: `Future<void> showStudioExplainer(BuildContext context, WidgetRef ref, {required CvStyle style})`, `class StudioExplainerSheet extends ConsumerStatefulWidget` with `required CvStyle style`, and these strings.

- [ ] **Step 1: Add the copy to `AppStrings`**, after `templateUse`

```dart
// "Make my own design": demand check, not a working feature.
static const String studioCardTitle = 'Make my own design';
static const String studioCardBody = 'Choose the layout and colours yourself.';
static const String studioCardLabel = 'Not available yet';
static const String studioTitle = 'Make your own CV design';
static const String studioIntro =
    "We haven't built this yet. We want to know if you would use it.";
static const List<String> studioLines = [
  'Type what you want, like "two columns with a dark blue header".',
  'Move, add or remove sections yourself.',
  'Only the design changes. Your words stay the same.',
  'Pay once. Download CVs with your own design as often as you like.',
];
static String studioQuestion(String price) =>
    'Would you pay $price once for this?';
static const String studioQuestionNote =
    "This is only a question. You won't be charged.";
static const String studioPriceUsd = r'$7.99';
static const String studioPriceBdt = '৳499';
static const String studioYes = 'Yes';
static const String studioMaybe = 'Maybe';
static const String studioNo = 'No';
static const String studioNotNow = 'Not now';
static const String studioThanks =
    'Thank you. If we build it, CvMate will tell you after an update.';
static const String studioThanksNo = 'Thank you. That helps us decide.';
static const String studioDone = 'Done';
```

- [ ] **Step 2: Write the failing tests**

```dart
testWidgets('asks in taka for a Bangladesh CV, then thanks', (tester) async {
  // open with style: CvStyle.southAsia
  expect(find.text('Would you pay ৳499 once for this?'), findsOneWidget);
  await tester.tap(find.text(AppStrings.studioYes));
  await tester.pumpAndSettle();
  expect(find.text(AppStrings.studioThanks), findsOneWidget);
  expect(find.text(AppStrings.studioYes), findsNothing);
  // Done, then open again: no question.
  await tester.tap(find.text(AppStrings.studioDone));
  await tester.pumpAndSettle();
  // reopen
  expect(find.text(AppStrings.studioThanks), findsOneWidget);
  expect(find.text('Would you pay ৳499 once for this?'), findsNothing);
  expect(analytics.paramsFor('studio_explainer_open'), hasLength(1));
});

testWidgets('fits a small phone with large text', (tester) async {
  // view 320x568, textScaler 2.0, style: CvStyle.international
  await tester.ensureVisible(find.text(AppStrings.studioNotNow));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.studioNotNow));
  await tester.pumpAndSettle();
  expect(find.byType(StudioExplainerSheet), findsNothing);
  expect(analytics.paramsFor('studio_price_answer'), isEmpty);
  expect(tester.takeException(), isNull);
});
```

- [ ] **Step 3: Run them.** `fvm flutter test test/features/cv_builder/presentation/widgets/studio_explainer_sheet_test.dart`. Expected: FAIL, file missing.

- [ ] **Step 4: Implement the sheet**

Use the same modal settings and padding as `NextFeatureSurveySheet`. Order: title, intro, four lines, question, note, Yes / Maybe / No as `SecondaryButton`s, "Not now" as a `TextButton`. All three answers look the same, so none is pushed.

`showStudioExplainer` calls `explainerOpened()` and then opens the sheet. Tapping an answer switches to the thank-you view at once, without waiting for the save. Maybe uses `studioThanks`; No uses `studioThanksNo`. A saved answer opens straight on the thank-you view.

- [ ] **Step 5: Run them again.** Expected: PASS.

- [ ] **Step 6: Commit** the three files: `feat(studio): explainer sheet with price question`

---

### Task 4: Card in the design picker

**Files:**
- Create: `lib/features/cv_builder/presentation/widgets/studio_card.dart`
- Modify: `lib/features/cv_builder/presentation/screens/cv_template_screen.dart`
- Test: `test/features/cv_builder/presentation/widgets/studio_card_test.dart`, `test/features/cv_builder/presentation/screens/cv_template_screen_test.dart`

**Interfaces:**
- Consumes: `studioDemandProvider`, `showStudioExplainer`.
- Produces: `class StudioCard extends ConsumerStatefulWidget` with `const StudioCard({super.key, required this.style})` and `final CvStyle style`. It must sit inside a vertical scroll view.

- [ ] **Step 1: Write the failing tests**

```dart
// studio_card_test.dart
testWidgets('counts as seen once, and only when half of it is on screen', (
  tester,
) async {
  // 390x600 view: SingleChildScrollView > Column[SizedBox(height: 800), StudioCard]
  expect(analytics.paramsFor('studio_card_view'), isEmpty);
  await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -600));
  await tester.pumpAndSettle();
  await tester.drag(find.byType(SingleChildScrollView), const Offset(0, 600));
  await tester.pumpAndSettle();
  await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -600));
  await tester.pumpAndSettle();
  expect(analytics.paramsFor('studio_card_view'), hasLength(1));
});

// cv_template_screen_test.dart (give openPicker an optional `overrides`)
testWidgets('the studio card keeps the picked design', (tester) async {
  // MemoryStudioDemandStore; CV saved as modern
  await tester.tap(find.text('Minimal'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.studioCardTitle));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.studioNotNow));
  await tester.pumpAndSettle();
  expect(find.text('Use Minimal design'), findsOneWidget);
  expect(
    container.read(cvBuilderControllerProvider).draft.template,
    CvTemplate.modern,
  );
});
```

- [ ] **Step 2: Run both files.** Expected: FAIL, `StudioCard` is not defined.

- [ ] **Step 3: Implement the card**

Title, body, and a neutral "Not available yet" label. Do not reuse the green "Simple" badge. Same surface, border and radius as `_TemplateCard`, but never in a selected state. Mark it as a button for screen readers.

Seen check: after the first frame, and on every change of `Scrollable.of(context).position`, compare the card's top and bottom with the scroll view's. When the visible height is at least half the card's height, call `cardSeen()` once and stop listening. Remove the listener in `dispose`.

- [ ] **Step 4: Place it in the picker**

Below the `Wrap`, full width, with an `AppSpacing.s14` gap. Pass the draft's `style`. Show it only when `StudioDemand.canAsk` is true. Existing tests open no Hive box, so they see no card and should pass unchanged.

- [ ] **Step 5: Run both files again.** Expected: PASS, including the existing picker tests.

- [ ] **Step 6: Commit** the four files: `feat(studio): "Make my own design" card in the picker`

---

### Task 5: Check and open the PR

- [ ] **Step 1:** `fvm flutter analyze`. Expected: no issues.
- [ ] **Step 2:** `fvm flutter test`. Expected: all pass.
- [ ] **Step 3:** Run the CV builder flow on a simulator with the `flutter drive` command in `docs/QA_REPORT.md`. The suite has no flow filter, so point `--target` at an uncommitted copy of `integration_test/template_compare_test.dart` that calls only `registerCvBuilderFlow()`. Expected: pass.
- [ ] **Step 4:** On a simulator, open "Choose a design" on a small and a large iPhone. Check the card, both prices, each thank-you text, and that ৳ shows correctly. Run with `--dart-define=ANALYTICS_DEBUG=true` and confirm all three events and their params in Firebase DebugView.
- [ ] **Step 5:** Open the PR with screenshots. Keep it a draft until 1.0 is approved.

## Steps for Khokan

| When | What |
|---|---|
| Now | Add the voting list entry on the server, with the spec's title and description |
| Before 1.1 is released | In Google Analytics, register `answer`, `price` and `plan` as event-scoped custom dimensions |
| 3 weeks after 1.1 is live, once 200 people have seen the card | Apply the spec's go/no-go table |
