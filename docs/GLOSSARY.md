# Plain words glossary

What the app calls things, in words a first-time job seeker already knows. Use
these in every user-facing string: `AppStrings`, onboarding, the paywall,
How to use, error messages, and the support, privacy and terms pages (served by
`cvmate-api`, `src/apps/cvmate/legal/`).

| Old word | Say this | Notes |
|---|---|---|
| Tailor | **Match my CV to a job** | Short forms: "Match my CV" (bottom bar, button). The CV it makes is "your CV for this job". |
| ATS Check | **Check my CV** | The number is the **CV score**. |
| match score | **Job match** | e.g. "Job match 82%". |
| AI actions | **AI uses** | "5 AI uses left". |
| Improve CV | **Improve with AI** | |
| Export PDF | **Download PDF** | "Export" never shows in the UI. |
| Template | **Design** | "Choose a design", "Use Modern design". |
| Tracker / Track Job | **My applications** | The bottom bar says "Applications" (no room for "My"). |
| Interview | **Interview practice** | A job's *status* "Interview" stays as is. |
| Headline | **Job title** | The builder's Personal page. |
| Professional Summary | **About me** | |
| Objective | **Career goal** | |
| Diagnostics | **App info to help fix the problem** | |

Keep as they are: **Restore purchases**, **Cover letter**, **Privacy Policy**,
**Terms of Use**. "Just this CV" is the one-time purchase name.

## Other words to avoid in the UI

| Avoid | Use |
|---|---|
| ATS, applicant tracking system | "employer software", or just "CV score" |
| keywords | "words from the job post" |
| bullet | "line" |
| entitlement, sync | "plan", "back up", "come back to this device" |
| (opt) | (optional) |

Reading level: short sentences, one idea each, no jargon. A hint under a field
is an example ("e.g. Junior Accountant"), not an instruction.

## What does NOT change

- Section headings inside the generated PDF (`Professional Summary`, `Career
  Objective`, ...) stay standard, because employers and their software expect
  them. Only the app's own screens use "About me" and "Career goal".
- Analytics event and parameter names, route names and code identifiers
  (`tailoring`, `atsChecker`, `export_result`, ...).
- Store and RevenueCat product names.

## Bangla helpers

When the CV's market is Bangladesh (style "Bangladesh / South Asia"), a one-line
Bangla helper shows under: Job title, About me, Career goal and Skills. The
strings live in one place: `AppStrings.banglaHelper*`. The widget is
`BanglaHelper` (`cv_builder/presentation/widgets/bangla_helper.dart`); it shows
nothing for the Gulf and International styles. The builder has no References
field today, so no helper exists for it.
