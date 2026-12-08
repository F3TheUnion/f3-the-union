# KoG (Kings of the Gloom) rules

These are the 2026 season rules, written out from what the Apps Script scoring code does
(`.googleAppsScript`, the "KOG - DORMANT" section). The code is the source of truth: if a rule
changes, change both.

## Season

- Runs **Monday 5 January 2026 through Sunday 15 February 2026** (`KOG_START_DATE`, `KOG_END_DATE`).
- Weeks run Monday to Sunday. Anything outside the season is ignored.

## Teams

PAX are placed on teams in the `26KoGScoring` sheet (built by `buildKoGScoringGrid()`):
Extras, Farm, Factory, Clocktower, Redzone, Richwood, Fountain. A PAX who isn't on a team
doesn't score.

## What earns a point

Each of these is worth **1 point**:

| Event | Where it comes from | Weekly cap |
| --- | --- | --- |
| Beatdown at any AO | The backblast (`pax` sheet) | 3 per week |
| BlackOps | The KoG form (`26KoG` sheet) | Counts with beatdowns: 3 per week together |
| PreWork | The KoG form | 2 per week |
| FNG brought | The KoG form | No cap |

- The same PAX at the same AO on the same day counts once.
- When a cap is reached, the earliest events in the week count and the later ones don't.
- One form entry can list several events ("PreWork, BlackOps"); each counts on its own.

## Bonuses

Bonus points are added by hand in `KOG_SCORE_ADJUSTMENTS` (PAX, week, points, reason). They have
no cap. The 2026 season used:

- **M Convo bonus:** +2.
- **Kotter:** +1 for each PAX brought back.
- **Out-of-town AO (OOT):** +1 for posting at an AO outside your usual area.

## Scoring

- **PAX weekly score** = points that week ÷ 3, as a percentage. 3 points is 100%; caps
  and bonuses can take it past 100%.
- A PAX on a team with no points that week scores 0%, and that 0% counts in the team's average.
- **Team weekly score** = the average of its PAX's weekly scores.
- **Team season score** = the average of all its PAX's weekly scores across the season. This is the
  standings number.

## Standings

- `nightlyKoGRun()` reloads attendance, rescores, commits the JSON behind
  [f3theunion.com/kog/scoring.html](https://f3theunion.com/kog/scoring.html), and posts
  "Kings of the Gloom – Nightly Update" with each team's season score to Slack.
- PAX report BlackOps, PreWork and FNGs on the KoG form ([/pax/kog/](https://f3theunion.com/pax/kog/)).
