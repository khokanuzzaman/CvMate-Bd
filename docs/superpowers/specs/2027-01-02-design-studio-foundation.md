# Design Studio: foundation (layout model and PDF renderer)

Date: 2 January 2027. Branch: `feat/design-studio-foundation`. Written outside
Claude Code; this note is the handover.

Khokan chose to start the builder now instead of waiting for the demand check.
The demand check (see `2027-01-02-design-studio-demand-check-design.md`) is
still planned for 1.1. Nothing here is reachable from the app yet, so it
cannot affect the 1.0 submission.

## What exists

| File | What it is |
|---|---|
| `lib/features/design_studio/domain/entities/cv_layout.dart` | `CvLayout`: the design as data (JSON), plus the rules for where sections go |
| `lib/shared/services/pdf/cv_pdf_studio_builder.dart` | Draws a CV from a `CvLayout` |
| `lib/shared/services/pdf/cv_studio_pdf_service.dart` | `CvStudioPdfService.generate(profile, layout)`; returns bytes, page count and whether the sidebar was used |
| `test/features/design_studio/cv_layout_test.dart` | 10 tests: JSON, tolerant reading, placement rules |
| `test/shared/services/pdf/cv_pdf_studio_test.dart` | 8 tests: order of exported text, sidebar on page 1, fallbacks |

One change to existing code: `CvPdfTemplateBuilders._orderedSections` now calls
a new public `sectionWidgets(profile, section, ...)`, which holds the switch it
used to contain. Same behaviour; the six standard designs and Studio now draw
section contents through the same code.

## The layout (schema version 1)

```json
{
  "schemaVersion": 1,
  "theme": { "accent": "#1F3A5F", "heading": "leftBar", "density": "normal" },
  "header": "banner",
  "columns": "sidebarLeft",
  "sidebar": ["skills", "languages", "training"],
  "main": ["summary", "experience"],
  "skills": "chips"
}
```

| Field | Values |
|---|---|
| `theme.accent` | `#RRGGBB`. Text on it turns black when the colour is light |
| `theme.heading` | `underline`, `filled`, `plain`, `leftBar` |
| `theme.density` | `compact`, `normal`, `roomy` (page margins) |
| `header` | `left`, `centered`, `banner` |
| `columns` | `single`, `sidebarLeft`, `sidebarRight` |
| `sidebar`, `main` | Section ids in order. Built-in id = kind name; custom id = the custom section's id |
| `skills` | `inline`, `chips`, `list` |

Rules the code enforces:

- **Design only.** Words stay in `CvProfile`. A section hidden in the CV is
  never printed, whatever the layout lists.
- **Every visible section is printed once.** Listed nowhere means it follows
  `main`, in the CV's own order.
- **Sidebar only for short sections:** skills, languages, training, education,
  career goal, custom. Experience, projects and the summary stay in the main
  column.
- **Sidebar on page 1 only.** The header, the sidebar and the start of the main
  column are one block that is never split; everything after it is full width.
  The service finds the most content that fits beside the sidebar. If the
  sidebar alone is taller than a page, the CV is printed in one column and
  `sidebarUsed` is false.
- **Reading is tolerant.** An unknown value falls back to its default. Only a
  newer `schemaVersion` is refused (`CvLayout.tryParse` returns null).

## Checked

In a Linux VM with Flutter 3.50.1:

- `flutter analyze` on the new and changed files: no issues.
- `flutter test test/shared/services/pdf test/features/design_studio`: 70
  passed (52 existing PDF tests and the 18 new ones).
- Three sample PDFs rendered and looked at: banner + left sidebar + chips on
  one page; right sidebar on a two-page CV; one column with filled headings.

## Not checked

- The full test suite and the debug APK build (CI does both on the PR).
- Bangla text in a Studio layout. The code path is a copy of the standard
  export's, but no test or sample covers it yet.
- Photo, personal details and declaration together with a sidebar.
- Nothing was run on a phone.

## Known limits

- The standard designs are not expressed as layouts. `CvLayout.fromTemplate`
  gives a similar starting point, not an identical one.
- After the page-1 block, a left sidebar's main column moves to the left
  margin, which is visible on two-page CVs.
- A job entry can be split across two pages, as in the standard designs.
- Each sidebar export lays the document out several times (a short binary
  search). Fine for export; the live preview should debounce.

## Next, in order

1. **Storage.** Save layouts separately from the CV, linked by CV id (an older
   app version drops CV fields it doesn't know). Delete with the CV and with
   the account.
2. **Preview and export wiring.** When a CV has a layout, preview and export go
   through `CvStudioPdfService`; otherwise nothing changes.
3. **Editor screen** behind a debug-only entry: theme tab (colour, heading,
   header, spacing), structure tab (one column or sidebar, move sections, skills
   style), live preview, undo.
4. **AI designer:** server action `designCvLayout` that returns this JSON,
   validated on the server against the table above.
5. **Purchase, watermark, "reads in order" check, analytics.**
