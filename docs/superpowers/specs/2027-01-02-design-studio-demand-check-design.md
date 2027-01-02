# Design Studio: demand check

Date: 2 January 2027. Status: **approved by Khokan** with three changes, all
included below. No code yet.

Items marked **(my call)** were proposed in the draft and approved with it,
except the unknown-plan rule under Analytics, which was added afterwards.

## What this is for

Find out whether people want to design their own CV, and would pay for it,
before we build it. The answer decides one thing: does Phase 1 start?

**In scope:** one card, one explainer with a price question, three analytics
events, one voting list entry.

**Out of scope:** the builder, the new PDF renderer, AI design prompts, any
purchase. Phase 1 stays on hold until the results are in.

**This fails if** people think they bought something or that the feature
already works, or if it gets in the way of choosing a design.

## When

| Step | When |
|---|---|
| Add Studio to the voting list (server only, no app update) | Now |
| Submit 1.0, **without** the card | First |
| Ship the card | 1.1 |
| Judge | At 200 card views, and no sooner than 3 weeks after 1.1 is live (my call) |

## What the user sees

The card is full width, below the six designs on "Choose a design".

```
[ Classic ]       [ Modern ]
[ Minimal ]       [ Professional ]
[ Fresher ]       [ Europe ]
+--------------------------------+
| Make my own design             |
| Choose the layout and colours  |
| yourself.                      |
| Not available yet              |
+--------------------------------+
[      Use Classic design        ]
```

Tapping it opens a bottom sheet. It never changes the selected design. After
an answer, the sheet shows the thank-you text and the question is not asked
again on that device. Closing without answering changes nothing, and the
question is there next time.

## Exact copy

**Card**

| Part | Text |
|---|---|
| Title | Make my own design |
| Body | Choose the layout and colours yourself. |
| Label | Not available yet |

**Explainer**

| Part | Text |
|---|---|
| Title | Make your own CV design |
| Intro | We haven't built this yet. We want to know if you would use it. |
| Line 1 | Type what you want, like "two columns with a dark blue header". |
| Line 2 | Move, add or remove sections yourself. |
| Line 3 | Only the design changes. Your words stay the same. |
| Line 4 | Pay once. Download CVs with your own design as often as you like. |

**Price question** (same sheet, under the explainer)

| Part | Text |
|---|---|
| Question | Would you pay {price} once for this? |
| Note | This is only a question. You won't be charged. |
| Answers | Yes / Maybe / No |
| Close | Not now |

`{price}` is **৳499** when the CV's style is Bangladesh / South Asia, otherwise
**$7.99** (my call). The app has no store price to read, because no product
exists yet.

**After an answer**

| Answer | Text |
|---|---|
| Yes or Maybe | Thank you. If we build it, CvMate will tell you after an update. |
| No | Thank you. That helps us decide. |
| Button | Done |

The app has no push notifications. "After an update" means the existing
"You asked, we built" sheet.

I left out a separate "I'm interested" button: it would repeat the "Yes" and
nothing would depend on it (my call).

**Voting list entry**

| Part | Text |
|---|---|
| Title | Make my own CV design |
| Description | Choose the layout, colours and sections yourself. We are still deciding whether to build this. |

The list has no "considering" status, so this will show as "Planned". The
description makes clear that it isn't promised.

## Analytics

| Event | Params | Fires when |
|---|---|---|
| `studio_card_view` | none | At least half of the card is on screen. Opening the page is not enough, because the card may be below the fold. Once per visit to the page. |
| `studio_explainer_open` | none | The card is tapped and the question has not been answered yet |
| `studio_price_answer` | `answer`: `yes` \| `maybe` \| `no`; `price`: `usd_7_99` \| `bdt_499`; `plan`: `free` \| `pro` | An answer is tapped. Once per device. |

"Not now" and swiping the sheet away send nothing. No free text is collected.

`plan` is the user's plan when they answer. If the app doesn't know it (signed
out, or offline with nothing saved), it sends `free`, as the Profile page
already treats it (my call).

**"Share usage analytics" is on by default.** It is set in
`lib/features/settings/domain/entities/app_preferences.dart`
(`AppPreferences.defaults()`). `settings_local_data_source.dart` also reads a
missing value as on, and `telemetry_bootstrap.dart` turns collection on at
launch in release builds. So the price answer is **not** also stored on our
server, and people are counted in Google Analytics. If the default is ever
changed to off before the result is in, this has to be revisited.

**Before 1.1 ships:** register `answer`, `price` and `plan` as event-scoped
custom dimensions in Google Analytics. Reports can't split by them otherwise, and
registering later does not fill in earlier data.

## Go / no-go

Count **people** (the "Total users" figure for each event), not taps, so one
person opening the page ten times counts once.

| Check | Target |
|---|---|
| Enough data | at least 200 people saw the card |
| Interest | at least 10% of them opened the explainer |
| Would pay | at least 20% of the people who opened it answered Yes |

- **All met, 50 or more opens:** Phase 1 can start, and Phases 2-4 may follow.
- **All met, fewer than 50 opens:** Phase 1 only. The card stays up. Phases 2-4
  wait until 50 people have opened the explainer **and** both targets still
  hold. If they no longer hold at 50, Phases 2-4 don't start.
- **Interest or would-pay missed:** Studio stops. Remove the card in the next
  version.
- **Fewer than 200 after 8 weeks:** not enough data. Khokan decides (my call).

"Maybe" does not count as Yes. Voting list votes are supporting evidence only.

**Why the 50-open rule:** the smallest pass is 20 opens and 4 Yes answers. With
4 out of 20, the real rate could be roughly 6% to 44%. Saying Yes is also easier
than paying.

Read the two prices separately as well. ৳499 is well below $7.99, so a combined
Yes rate can hide a No at one price. Read `free` and `pro` separately too: Pro
users already have unlimited downloads, so their Yes is about the design tool
alone.

## Decisions recorded for Studio itself

Nothing here is built now. These are settled so the explainer's promise is true.

**Price and downloads.** One-time purchase. It includes unlimited downloads of
any CV that uses a custom design. CVs on the six standard designs keep today's
rules.

**Cannibalisation risk.** This will take some sales from both current products:

- **Pro:** unlimited downloads are one of its main benefits. A Studio buyer gets
  them for good by moving each CV to a custom design, even one barely changed
  from a standard design. Pro would then rest mostly on its 100 AI uses a month.
- **"Just this CV":** it unlocks one CV. Studio unlocks every custom-design CV,
  so anyone with several CVs has little reason to buy it again.

We accept this for now. After Studio launches, compare `purchase_result` by
package and `paywall_exit_reason` with the weeks before. If Pro drops, the
fallback is to include Studio in Pro Yearly.

**Layouts are stored separately from the CV.** An older app version drops CV
fields it doesn't know when it saves. A separate record, linked by CV id,
survives that, and the CV keeps a standard design that older versions can show.
Deleting a CV or an account must delete its layout too.

**Sidebars on page 1 only.** Everything after page 1 is full width. In a test
with the app's `pdf` version (3.13.1), columns that ran over two pages exported
their text as sidebar, main, sidebar, main, which can split a job entry. So
Studio copy must never promise columns on every page.

**Structured blocks only.** No free-form canvas.

## Approaches considered

| Approach | Trade-off |
|---|---|
| **Card, explainer and price question (picked)** | Asks people while they are choosing a design, and tests the price. Needs an app update. |
| Voting list only | Free and immediate, but few people visit it, voting needs an account, and it says nothing about price. |
| Build Phase 1 alongside | Saves time if the answer is yes. Rewrites the download code every user relies on before we know. |

## Risks

- **App Review** may object to a card for something that doesn't exist. That is
  why it stays out of 1.0 and says "Not available yet". If 1.1 is rejected for
  it, remove the card and resubmit.
- **No remote off switch.** Removing the card needs an app update.
- **People who turn analytics off are not counted.** They still see the card.

## Left to the builder

- Follow the existing one-time survey for the sheet, the stored answer and its
  tests. All text goes in `AppStrings`.
- If the answer can't be stored, don't show the card.
- Add the three events to the schema and to `docs/ANALYTICS_EVENTS.md`.
- Tests: an answer is logged once and not asked again; the card counts as seen
  only when it is on screen; tapping it leaves the selected design unchanged.
