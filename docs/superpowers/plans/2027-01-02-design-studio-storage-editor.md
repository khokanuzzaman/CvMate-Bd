# Design Studio: storage, wiring and debug-only editor (plan)

Date: 2 January 2027. Status: **approved by Khokan on 2 January 2027, with four changes (all included below).**

**Goal:** a CV can have a saved Studio layout, preview and export use it, and
a debug build has an editor screen to make one.

**Spec:** `docs/superpowers/specs/2027-01-02-design-studio-foundation.md`,
"Next, in order", items 1 to 3. Items 4 and 5 (AI designer, purchase,
watermark, analytics) are not in this plan.

**Branch:** `feat/design-studio-editor`, cut from
`feat/design-studio-foundation`, so PR #98 stays as it is. One commit per task.

## Global Constraints

- **Nothing is reachable in a release build.** One file holds the switch:
  `lib/features/design_studio/studio_gate.dart`, with
  `const bool kStudioAvailable = kDebugMode;` and
  `studioAvailableProvider` (so tests can turn it off). When it is off: the
  layouts box is never opened, preview and export take today's path, the
  editor route is not registered, and neither the menu entry nor the
  "My design" card is built.
- The six standard designs and their export path do not change.
- Layouts are design only; no CV text is stored in them.
- **One column is the default**, in the editor and everywhere a layout is
  created. **Never call a layout with a side column ATS-safe** (see "Found: a
  sidebar is not safe for every ATS" in the spec). The "Simple" badge is for
  the six standard designs only.
- **Words the user sees:** "Design" (not "template"), "Side column" (not
  "sidebar"), "Spacing" (not "density"), "My design" for a custom design.
- The editor uses the app's own parts: `AppCard`, `SectionLabel`,
  `SegmentedToggle`, `AppTopBar`, `PrimaryButton`/`SecondaryButton`,
  `AppSpacing`, `AppTextStyles`. No new visual style.
- No new packages. Strings go in `AppStrings`.
- Architecture as in CLAUDE.md: no logic in widgets; Riverpod + repository.

## Decisions (approved, with Khokan's changes)

1. Layouts are stored on the device only for now (Hive box `cv_layouts_box`,
   key = CV id, value = layout JSON). No Firestore copy yet; cloud backup of
   layouts moves to the purchase step.
2. A saved layout means the CV uses it, and the picker shows "My design" as
   selected. Picking a standard design asks first ("Use Classic instead of
   your own design?"); on yes the layout is deleted and the standard design
   is used.
3. A duplicated CV and a tailored copy keep the design.
4. The editor saves as you change things, with undo for the current visit.
5. Colour is picked from 10 fixed swatches.
6. Debug entry: a "My design (debug)" item in the preview screen's "more"
   menu.

## Review Focus

1. A release build on a phone where a debug build left a layout in the box:
   the standard design must print.
2. A layout that lists a section the CV no longer has, or a deleted custom
   section: it is skipped, and nothing is printed twice.
3. Deleting a CV while its editor is open: no crash, no layout written back.
4. Fast repeated changes: the preview shows the last change, not an older
   render that finished late.
5. Print with a paper size different from the CV's (`onLayout` format): the
   side column fit is worked out for the printer's size.

---

### Task 1: Storage

Create:
- `lib/features/design_studio/studio_gate.dart`
- `lib/features/design_studio/domain/repositories/cv_layout_repository.dart`
- `lib/features/design_studio/data/repositories/hive_cv_layout_repository.dart`
- `test/helpers/memory_cv_layout_repository.dart`

Modify: `cv_repository_impl.dart` (delete, clear all, duplicate),
`tailoring_controller.dart` (`saveAsTailoredCopy`), `main.dart`
(`if (kStudioAvailable) await HiveCvLayoutRepository.openBox();`).

```dart
abstract class CvLayoutRepository {
  Future<CvLayout?> getLayout(String cvId);   // null: none, unreadable, or newer schema
  Future<void> saveLayout(String cvId, CvLayout layout);
  Future<void> deleteLayout(String cvId);
  Future<void> copyLayout({required String from, required String to});
  Future<void> clearAll();
}
final cvLayoutRepositoryProvider = Provider<CvLayoutRepository>(...);
```

The Hive repository follows `HivePaywallExitStore`: the box is opened in
`main()` (debug builds only) and, where it is not open (release builds,
widget tests), every call does nothing and `getLayout` is null.

Tests (`test/features/design_studio/hive_cv_layout_repository_test.dart`,
`test/features/cv_builder/data/repositories/cv_repository_layout_test.dart`,
one in `tailoring_controller_test.dart`):
- save then get returns an equal layout; a corrupt or newer-schema record
  gives null and does not throw;
- with the box not open, `saveLayout` stores nothing and `getLayout` is null;
- deleting a CV deletes its layout; "clear all CVs" clears all layouts;
- duplicating a CV copies the layout to the new id; a tailored copy too.

Test command: `fvm flutter test test/features/design_studio test/features/cv_builder/data test/features/tailoring/presentation/controllers`

### Task 2: Preview and export wiring

Create: `lib/shared/services/pdf/cv_pdf_exporter.dart`

```dart
final cvPdfExporterProvider = Provider<CvPdfExporter>(...);
/// The layout a CV uses, or null. Always null when Studio is off.
final cvLayoutProvider = FutureProvider.autoDispose.family<CvLayout?, String>(...); // by CV id

class CvPdfExporter {
  /// Studio when the CV has a layout, else CvPdfService.generateCvPdf, unchanged.
  Future<Uint8List> generate({
    required CvProfile profile,
    PdfPageFormat? pageFormat,
    CvLayout? layout, // given: use it (editor preview); omitted: look it up by profile.id
  });
}
```

Modify the call sites of `generateCvPdf`: `cv_preview_pages_provider.dart`
(also watches `cvLayoutProvider(draft.id)`), `cv_preview_screen.dart` (share,
print, first-export share), `tailoring_export.dart` (share, print). File names
and the export gate stay as they are.

Tests (`test/shared/services/pdf/cv_pdf_exporter_test.dart`):
- no layout: the text equals `CvPdfService.generateCvPdf` for the same CV;
- with a layout: the Studio design is printed, and a given page format is
  used (page size of the result);
- Studio off with a layout stored: the standard design is printed;
- `cvLayoutProvider` gives the new layout after it is invalidated.

Test command: `fvm flutter test test/shared/services/pdf test/features/cv_builder/presentation/screens/cv_preview_screen_test.dart test/features/tailoring`

### Task 3: "My design" in the picker

Modify: `cv_template_screen.dart`, `cv_preview_screen.dart` (the pill shows
"My design" while a layout exists), `app_strings.dart`.

- While `cvLayoutProvider(draft.id)` has a layout, the picker shows a
  "My design" card first, selected, with no "Simple" badge. Its picture is
  page 1 of the current preview.
- Picking a standard design and confirming asks
  "Use {name} instead of your own design?" with the body "Your own design
  will be removed from this CV." Buttons: "Keep my design" / "Use {name}".
  On yes: delete the layout, apply the design, go back. On no: stay.
- With no layout the picker is exactly as today.

Tests (`cv_template_screen_test.dart`, new cases only):
- with a layout: "My design" is listed and selected, the button reads
  "Use My design";
- picking Classic asks first; "Keep my design" leaves the layout; "Use
  Classic" deletes it and sets the design;
- with no layout there is no "My design" card (the existing tests cover the
  rest).

Test command: `fvm flutter test test/features/cv_builder/presentation/screens`

### Task 4: Editor screen (debug only)

Create, under `lib/features/design_studio/presentation/`:
- `controllers/studio_editor_controller.dart`: state = layout, undo stack
  (max 50), `hasLayout`. Methods: `setAccent`, `setHeading`, `setHeader`,
  `setDensity`, `setColumns`, `setSkills`, `startFrom(CvTemplate)`,
  `moveSection(id, toSideColumn:)`, `reorder(inSideColumn:, from, to)`,
  `undo()`, `removeDesign()`. Starts from the saved layout, else
  `CvLayout.fromTemplate(draft.template)` (one column); nothing is saved
  until the first change. Only `CvLayout.sidebarKinds` can move to the side
  column. `startFrom` takes the look's colour, section titles, top of page
  and spacing, and keeps the columns and the section order.
- `controllers/studio_preview_provider.dart`: the editor's preview, rebuilt
  300 ms after the last change; the old pages stay on screen meanwhile.
- `screens/studio_editor_screen.dart`: title "My design", undo in the top
  bar, preview on top, two tabs below ("Look", "Layout").
- `widgets/studio_look_tab.dart`: "Start from" (a row of the six designs,
  one tap), "Colour", "Section titles", "Top of page", "Spacing".
- `widgets/studio_layout_tab.dart`: "Columns" (One column / Side column
  left / Side column right), the note below when a side column is picked,
  the section lists (drag to reorder, a button to move across), "Skills".
  Also "Remove my design" (asks first).
- `utils/studio_labels.dart`: the plain names of each choice.

The side column note, exact copy:
"Good for sending to a person. For online application forms, use one column."

Modify: `route_names.dart`, `app_router.dart` (route inside
`if (kStudioAvailable)`), `cv_preview_screen.dart` (menu item),
`cv_pdf_pages_view.dart` (take the pages provider as a parameter so the
editor reuses it), `app_strings.dart`.

Screen states: loading, no CV open (existing empty state), render failed
(existing error view with retry), and a notice when the side column did not
fit on page 1 and the CV was printed in one column.

Tests (`test/features/design_studio/studio_editor_controller_test.dart`,
`studio_editor_screen_test.dart`):
- a new editor starts with one column and saves nothing;
- a change saves the layout; `undo` restores the previous one; undoing back
  to the start of a CV that had no layout removes the layout;
- experience cannot be moved to the side column; a hidden section is not
  listed;
- `startFrom(modern)` changes the look and keeps columns and section order;
- `removeDesign` deletes the layout;
- the screen shows the preview; picking a side column shows the note, and
  one column hides it; the words "template", "sidebar", "density" and "ATS"
  are nowhere on the screen;
- no overflow at text scale 1.5 on a 320 x 568 screen, both tabs;
- the menu item is absent when Studio is off.

Test command: `fvm flutter test test/features/design_studio test/features/cv_builder/presentation/screens/cv_preview_screen_test.dart`

### Task 5: Check and PR

- `fvm flutter analyze`, then the full `fvm flutter test` once.
- Run the debug app in the iOS Simulator: open a CV, open the editor from the
  menu, use "Start from", change colour and columns, export, and compare the
  PDF with the preview. Include one Bangla CV. Repeat the editor at the
  largest text size and on the smallest iPhone simulator available.
- One independent review of the whole branch.
- Push and open a PR against `feat/design-studio-foundation` (or `main` if
  #98 is merged by then). Not merged by me.
