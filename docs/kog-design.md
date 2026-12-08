# KoG (Kings of the Gloom) — how it runs from 2027

Decided with Michael 2026-12-08. Replaces the Google Sheet scoring described in `kog-rules.md`.

## Rules

- A season is a run of Monday-to-Sunday weeks (dates set on the KoG teams page).
- Teams of about 6. A man scores only for his team.
- 1 point each:

| Event | Source | Weekly cap |
| --- | --- | --- |
| Beatdown | BigQuery attendance | 3 a week, shared with BlackOps |
| BlackOps | BigQuery attendance (AO named `BlackOps`) | shares the 3 with beatdowns |
| PreWork | logged on the site | 2 a week |
| FNG brought | logged on the site | none |
| Bonus | logged on the site, any number of points, with a reason | none |

- The same man at the same AO on the same day counts once. A BlackOps and a beatdown on the
  same day are two AOs, so both count.
- When a cap is hit, the earliest events of the week count.
- A man's week = points ÷ 3, as a percentage (always out of 3, so it can pass 100%).
- A team's week = the average of its men, 0% for anyone with no points.
- Standings = each team's average over the weeks that have started.

## Where things live

All in D1 (`migrations/0016_kog.sql`):

- `kog_seasons`, `kog_teams`, `kog_members` — set up by admins on `/pax/kog/teams.html`.
- `kog_entries` — PreWork, FNGs and bonuses. Anyone logged in can log for any man on any team;
  each entry keeps who logged it. The logger or an admin can delete it.
- `kog_attendance` — the season's beatdowns and BlackOps, replaced nightly by the Apps Script.
- `kog_bq_users` — BigQuery user ids and F3 names seen in the region, for matching.
- `people.f3_user_id` — the man's BigQuery user id. Set automatically when his F3 name matches one
  BigQuery name exactly (case and spaces ignored); otherwise an admin picks it on the teams page.
  A man with no id shows a warning and scores no beatdowns until he's matched.

Scores are worked out by the API on each request (`GET /api/kog/standings`); nothing is
committed to GitHub.

## Nightly run (8 pm)

`kogNightly()` in the Apps Script, on a daily 8 pm trigger:

1. Queries BigQuery for the active season's attendance (region 38363 AOs, plus Union-home PAX
   posting in other regions) and the region's user ids and names for the last year.
2. POSTs them to `/api/kog/attendance` with the `x-kog-secret` header (`KOG_PUSH_SECRET`, a Pages
   secret and a Script Property).
3. The response carries the standings; during the season (and the day after it ends) the script
   posts them to the KoG Slack channel with the bot token (honours `DEBUG_ON`).

## Pages

- `/pax/kog/` — log PreWork, FNGs and bonuses; recent entries.
- `/pax/kog/scoring.html` — standings, by team, week and man, with each event.
- `/pax/kog/teams.html` — admins: season dates, teams, members, BigQuery matching.
