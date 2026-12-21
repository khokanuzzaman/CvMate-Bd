# Analytics events

CvMate logs a small, fixed set of events to **Firebase Analytics** and sends crash
reports to **Firebase Crashlytics**. This file is the catalogue. The code that
enforces it is in `lib/shared/services/analytics/`:

- `analytics_events.dart`: the event factories and `AnalyticsSchema`, which
  lists every allowed parameter and value.
- `analytics_params.dart`: the enums every parameter value comes from.
- `analytics_service.dart`: the only class that talks to Firebase Analytics.
  No screen calls Firebase directly.

## Rules

- **No content, ever.** Events never contain CV text, names, emails, phone
  numbers, job post text or any other free text. They contain only enum
  values, small ints and buckets.
- Every event must match `AnalyticsSchema`. An event with an unknown parameter
  or a value outside the allowed set fails an assert, so tests catch it. In
  release builds the event is dropped. `test/shared/services/analytics/analytics_schema_test.dart`
  builds every event with every value, and checks that free text is refused.
- **Screen views** use the GoRoute *name* (`cv-preview`), never the path or
  the query, which can carry ids.
- **No advertising ID.**
  - iOS uses `FirebaseAnalytics/Core` without IdentitySupport
    (`$FirebaseAnalyticsWithoutAdIdSupport` in the Podfile), so AdSupport is
    not linked.
  - Android removes the `AD_ID` permission.
  - Ad storage, ad user data and ad personalisation consent are always
    denied.
  - There is no App Tracking Transparency prompt, because we do not track
    across apps. IDFV collection stays on.
- **When anything is sent**: only in release builds, or in debug builds run
  with `--dart-define=ANALYTICS_DEBUG=true`, **and** only while Settings >
  Privacy > *Share usage analytics* is on (the default).
  - Native collection starts **off**: the `Info.plist` and
    `AndroidManifest.xml` flags are false. The app turns it on at runtime, so
    nothing is sent before Dart starts.
  - Turning the switch off takes effect at once: the Dart side drops every
    event and crash report, and unsent crash reports are deleted.
- **Crashlytics**:
  - A crash sends the exception *type* and the stack trace, never the
    message, because a message can quote user text.
  - Non-fatals send `area:code` only, for example `ai:ai_unavailable` or
    `billing:purchase_failed`.
  - The user id is a SHA-256 hash of the Firebase uid, never the email.
- **Account deletion** resets the Analytics instance id
  (`resetAnalyticsData`), so the device becomes a new, unlinked user.
- **"Message the developer" diagnostics** can include the names of the last 20
  events, never their parameters. This is only sent when the user ticks
  *Attach diagnostics*.

## User property

| Property | Values | Set when | Answers |
|---|---|---|---|
| `plan` | `free`, `pro` | The server entitlement loads or changes | How behaviour differs between free and Pro users |
| `goal` | `first_job`, `better_job`, `job_abroad`, `exploring` | Onboarding ends with a goal picked (unset when skipped) | Who comes to CvMate, and does it work for each group? |
| `market` | `bangladesh`, `gulf`, `europe`, `other` | Onboarding ends with a market picked (unset when skipped) | Which market's users finish, use AI and export? |

## Events

### App and onboarding

| Event | Params | Fires when | Question it answers |
|---|---|---|---|
| `app_open` | – | Once per launch, after the analytics switch is read | How many people open the app (DAU/MAU, retention) |
| `onboarding_view` | `card`: 1–3 | A welcome card is shown (not on Profile > Replay intro) | Where do people drop in the intro? |
| `onboarding_skip` | `at_card`: 1–3 | Skip on a welcome card | Is the intro too long? |
| `onboarding_goal` | `goal`: `first_job` \| `better_job` \| `job_abroad` \| `exploring` | Leaving Personalize (Continue or Skip) with a goal picked | Who are new users? |
| `onboarding_market` | `market`: `bangladesh` \| `gulf` \| `europe` \| `other` | Leaving Personalize with a market picked | Which CV style do they start with? |
| `onboarding_complete` | `path`: `create` \| `explore` \| `log_in` \| `import_cv` | "Create my first CV", "Look around first", Log in or "I already have a CV" on the Start screen | Do new users start building right away? |
| `screen_view` | `screen_name` (route name) | Every page route shown (not dialogs or sheets) | Where do users spend time and drop off? |

### First-run guidance

| Event | Params | Fires when | Question it answers |
|---|---|---|---|
| `tip_shown` | `tip_id`: `progress` \| `ai_improve` \| `preview` | A builder coach mark appears (once per app session) | Do people reach the moments the tips explain? |
| `tip_dismissed` | `tip_id` | "Got it" on a coach mark. Moving to another page also retires the tip, without this event | Do people read the tips or ignore them? |
| `account_prompt_shown` | – | The guest "create a free account" sheet opens (once: the CV has a name and one section) | How many guests get there? |
| `account_prompt_accepted` | – | "Create account" on that sheet | Does the soft ask convert? |
| `account_prompt_later` | – | "Later", or the sheet swiped away | |
| `checklist_item_done` | `item`: `create_cv` \| `fill_sections` \| `try_ai` \| `pick_template` \| `export_pdf` | Home first sees a "Getting started" item done (once per item) | Which first steps do people finish? |
| `checklist_dismissed` | – | The checklist's close button | Is the checklist unwanted? |
| `first_cv_created` | – | The first CV on this device is created (not for people who already had CVs) | Day 0 activation: first CV |
| `first_ai_used` | – | The first successful AI action on this device since this version | Day 0/1 activation: first AI use |
| `first_export` | – | The first successful export on this device since this version | Day 0/1 activation: first export |

The checklist, coach marks and account sheet appear only to people who went
through onboarding v2 (the checklist) or for the first time (the tips), and
never in widget tests (no Hive box). Their one-time flags live in the
`guidance_box` Hive box.

### Account

| Event | Params | Fires when | Question it answers |
|---|---|---|---|
| `sign_up` | `method`: `email` | An account is created | How many guests become accounts? |
| `login` | `method`: `email` | A login succeeds | Do people come back on new devices? |
| `logout` | – | A logout succeeds | How often do people sign out? |
| `account_delete_start` | `account`: `guest` \| `signed_in` | *Delete account* is confirmed (not on the password retry) | How many users try to delete their account? |
| `account_delete_result` | `account`, `result`: `deleted` \| `needs_password` \| `failed` | Deletion ends | Does deletion work, or does it fail? |

### CV building and ATS

| Event | Params | Fires when | Question it answers |
|---|---|---|---|
| `cv_created` | `style`: `international` \| `gulf` \| `south_asia` \| `europe` | A new CV's market style is chosen (or its first step is completed) | Which markets do users write CVs for? |
| `cv_section_completed` | `section`: `personal_info` \| `summary_objective` \| `education` \| `experience` \| `skills` \| `projects` \| `training` \| `languages` \| `template` \| `preview` | A builder step passes validation and *Next* is tapped (once per step per CV in a session) | Where in the builder do people give up? |
| `template_selected` | `template_id`: `classic` \| `modern` \| `minimal` \| `professional` \| `fresher` \| `europe` | A template is confirmed | Which templates are worth keeping? |
| `cv_import_start` | `entry`: `onboarding` \| `cv_list` \| `home`, `account`: `guest` \| `signed_in` | *Import my CV (PDF)* opens (a guest sees the sign-in step) | Do people come with a CV already, and from where? |
| `cv_import_file` | `result`: `read` \| `too_large` \| `picture` \| `unreadable` | A picked PDF has been checked and its text read on the device | How many CV PDFs can we read, and how many are scans? |
| `cv_import_saved` | `entry` | The reviewed import is saved as a new CV | How many imports end in a CV? |
| `ats_check_run` | `kind`: `cv` \| `job_match`, `score_bucket`: `0_39` \| `40_59` \| `60_79` \| `80_100` | The ATS screen opens or the CV changes (`cv`), or *Check job match* is tapped (`job_match`) | How good are users' CVs, and does the score improve? |
| `tailor_result` | `before`: 0-100, `after`: 0-100 (whole percentages) | *Tailor my CV* finishes. `before` is the job match of the CV and `after` the job match of the tailored CV, both from the same local scorer against the same job post. Never adjusted, so `after` can be lower than or equal to `before`. Not sent when the job post is in a script the scorer cannot read. | Does tailoring really raise the job match, and by how much? |

### AI

| Event | Params | Fires when | Question it answers |
|---|---|---|---|
| `ai_consent_shown` | – | The AI consent sheet opens | How many users are asked for AI consent? |
| `ai_consent_result` | `result`: `allowed` \| `not_now` | The sheet is answered | What share of users allow AI? |
| `ai_action_start` | `action` | An AI request starts (after consent) | Which AI features are used? |
| `ai_action_result` | `action`, `result`: `ok` \| `quota` \| `rate_limited` \| `unavailable` \| `too_long` \| `offline` \| `error`, `latency_bucket`: `lt_1s` \| `1_3s` \| `3_10s` \| `10_30s` \| `30_60s` \| `gt_60s` | An AI request ends | Is AI reliable and fast enough? |
| `quota_exhausted` | `action` | The server answers "out of AI actions" | How often do free users hit the limit, and on what? |

`action` is one of: `professional_summary`, `career_objective`,
`experience_bullet`, `project_description`, `suggest_skills`, `cover_letter`,
`application_email`, `linkedin_message`, `interview_questions`,
`ats_suggestions`, `analyze_job_post`, `cv_job_match`, `tailor_cv`,
`import_cv`, `ats_summary` or `ats_objective`. The last two are the summary and objective
generated from the ATS check's AI sheet; the builder's are
`professional_summary` and `career_objective`.

### Paywall and purchases

| Event | Params | Fires when | Question it answers |
|---|---|---|---|
| `paywall_view` | `source`: `cv_preview` \| `tailoring` \| `profile` \| `restore` \| `ai_quota` \| `other` | The paywall opens | Which moments lead people to the paywall? |
| `paywall_exit_reason` | `reason`: `too_expensive` \| `just_looking` \| `need_later` \| `missing_feature`, `source`: as `paywall_view` | The user closes the paywall without buying and taps a reason in the optional sheet (shown at most once every 3 days; Skip or swipe sends nothing). An optional note goes to feedback (category `other`, "Paywall exit (reason, source): …"), never to analytics. | Why do people leave the paywall, and from where? |
| `purchase_start` | `package`: `monthly` \| `yearly` \| `one_cv` | The buy button is tapped | Which plans do people try to buy? |
| `purchase_result` | `result`: `success` \| `cancelled` \| `pending` \| `failed`, `package` | The store answers | Conversion rate per plan, and failure rate |
| `restore_result` | `result`: `restored` \| `nothing_to_restore` \| `cancelled` \| `failed` | *Restore purchases* ends | Does restore work? |

### Export

| Event | Params | Fires when | Question it answers |
|---|---|---|---|
| `export_start` | `source`: `cv_preview` \| `tailoring`, `format`: `share` \| `print` | Share or print is tapped | How many people try to export? |
| `export_result` | `source`, `format`, `result`: `ok` \| `paywall_closed` \| `failed`, `gate` (only when `ok`): `pro` \| `unlock` \| `free` \| `purchased` | The export ends | How do exports get through (Pro, unlock, free, bought just now), and how many stop at the paywall? |

### Ratings and feedback

| Event | Params | Fires when | Question it answers |
|---|---|---|---|
| `review_prompt_requested` | `trigger`: `export` \| `ai_applied` | CvMate asks iOS or Android for the rating sheet. The OS decides whether it actually appears, and does not tell us. | How often do we ask, and after which success? |
| `feedback_open` | `entry`: `profile` \| `home` \| `settings` \| `ai_error` \| `how_to_use` \| `hub` \| `bug` \| `feature_request` \| `feedback` \| `voting` \| `csat` \| `app_error` \| `first_export` (left out for a deep link) | A user-voice screen opens; `entry` is the way in. *Message the developer*: the Profile card, the Home link, More settings, "Tell me what happened" after an AI error, or How to use CvMate. `first_export`: *Tell me* on the Home card after the first export. `hub`: Profile > *Help & feedback* opens. `bug` / `feature_request` / `feedback` / `voting`: that hub row's screen opens. `csat`: *Share feedback* after a satisfaction score of 1-3. `app_error`: *Report a bug* from "Tell me" after an export, PDF, share or save failure | How many people look for help, and which way in do they use? |
| `feedback_sent` | `type`: `bug` \| `feature_request` \| `feedback` \| `ai_result` \| `payment` \| `feature_idea` \| `other`, `diagnostics`: `yes` \| `no` | Feedback is stored on the server. The hub forms send `bug`, `feature_request` and `feedback`; *Message the developer* sends `bug`, `feature_request` (Idea) or `other`, or `ai_result` after an AI error; `feature_idea` only came from older builds | What do people report most? |
| `csat_submitted` | `score`: 1-5 | The user taps a score in the one-question "How satisfied are you with CvMate?" sheet (see Satisfaction prompt) | How satisfied are users, over time? |
| `feature_vote` | `feature_id`: the server's feature id (int), `on`: `yes` \| `no` | A signed-in user votes for a listed feature (`yes`) or takes the vote back (`no`) on *Vote on features*, and the server stored it | Which planned features do people want? |
| `whats_new_shown` | `version`: the app version as a number, `1.2.3` = 10203 | The one-time "You asked, we built" sheet appears after an update to a version that has notes in `assets/release_notes.json` (never on a fresh install) | Do people see what changed? |

## Rating rules

`ReviewPrompter` asks for a rating only when all of these hold:

- It is a success moment: the user's 2nd or later successful export, or
  applying an AI result to a CV (a tailored copy saved, or an AI suggestion
  applied from *Improve with AI* or the ATS checker). An export that opened
  the share sheet waits for the next AI result applied.
- It is not the first launch.
- There has been no request in the last 60 days. iOS also caps the sheet at
  3 times a year.
- There has been no AI error or failed export in this launch (declining AI
  consent does not count), and no paywall view in the last 10 minutes.
- There is no pre-question. Everyone gets the system sheet, which is no
  review gating.
- The user's first export ever never asks: the "Your CV is ready" sheet is
  on screen, so that export waits for the next success moment, the same way
  an export that opened the share sheet does.

*Settings > Rate CvMate* (and Profile > Help & feedback > Rate CvMate)
always opens the App Store page (id 6835302052).

It is also never asked in a launch that showed the satisfaction prompt.

## Satisfaction prompt

`CsatPrompter` asks "How satisfied are you with CvMate?" (1 to 5) on Home
only when all of these hold:

- The user just made their 3rd or a later successful export, and is back on
  Home in the same launch.
- It was not asked in the last 30 days.
- No other prompt appeared in this launch: the rating request, the paywall
  exit sheet, the next-feature survey or the "Your CV is ready" sheet.

A score of 1 to 3 opens *Share feedback* with that score filled in; 4 or 5
shows a thank-you. The score never decides whether the store rating is
asked for (no review gating), and only the score goes to analytics.

## Surveys

| Event | Params | Fires when | Question it answers |
|---|---|---|---|
| `next_feature_vote` | `choice`: `job_alerts` \| `more_templates` \| `interview_practice` \| `more_languages` | The user taps a choice in the one-time "What should CvMate do next?" sheet on Home (due after the 3rd successful export or 7 days after first use; shown once ever, Skip sends nothing). An optional note goes to feedback (category `other`, "Next feature vote (choice): …"), never to analytics. | What should we build next? |

## Removed events

These were renamed or folded into the events above before launch:

| Old event | Replaced by |
|---|---|
| `cv_exported` | `export_start` / `export_result` |
| `feedback_sent {category}` | `feedback_sent {type}` (same values, plus `feature_request` and `feedback`). Filter dashboards by app version across the change. |
| `tailoring_started` / `tailoring_completed` | `ai_action_start` / `ai_action_result` with `action=tailor_cv` |
| `ai_action_used` | `ai_action_result` |
| `paywall_viewed` | `paywall_view` |
| `onboarding_step {step}` | `onboarding_view {card}` (onboarding v2, 3 cards) |
| `onboarding_complete {choice: get_started\|skip\|log_in}` | `onboarding_complete {path: create\|explore\|log_in}`. Same event name, new parameter: filter dashboards by app version across the change. |

## Checking it

- **DebugView**: run
  `flutter run --dart-define=ANALYTICS_DEBUG=true`, then add the Xcode launch
  argument `-FIRDebugEnabled`. Open Firebase console > Analytics > DebugView.
- **Test crash**: with `ANALYTICS_DEBUG=true`, throw an error from a debug
  button, then relaunch the app. Reports are sent on the next launch.
