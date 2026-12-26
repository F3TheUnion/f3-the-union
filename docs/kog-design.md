# KoG (Kings of the Gloom) — how it runs from 2027

Decided with Michael 2026-12-08. Replaces the Google Sheet scoring described in `kog-rules.md`.

## Going live

Steps 1–6 done 2026-12-09 (migration 0016, secret, push, Apps Script trigger and test run).
The site's secret is set in the Cloudflare dashboard: the project's API token can't edit Pages
settings. New migrations (0017 bonuses) go to production with `wranglerF3 d1 migrations apply
f3_the_union --remote` before the push. In this order:

1. **AOs:** decided 2026-12-08, the same beatdown AOs as the YTD Beatdowns chart plus BlackOps
   (`KOG_AOS` in the Apps Script). Change that list later if needed.
2. **Apply the migration to production** (before pushing the code that uses it):
   `npm run db:migrate:remote`. It adds the KoG tables, `people.f3_user_id`, and the 2027 season.
3. **Set the secret on the site:** `wranglerF3 pages secret put KOG_PUSH_SECRET --project-name f3-the-union`
   (a long random value).
4. **Push `main`.** Cloudflare Pages deploys the API and pages.
5. **Apps Script, in the editor:**
   - Paste the new `.googleAppsScript` (or just the KOG section, plus `DEBUG_ON = false`).
   - Add Script Property `KOG_PUSH_SECRET` with the same value as step 3.
   - Delete any old `nightlyKoGRun` trigger.
   - Add a daily time-driven trigger for `kogNightly`, 8–9 pm.
6. **Test the push:** with `DEBUG_ON = true`, run `kogNightly` once by hand. The log should show
   the users and attendance counts, and the Slack post (in season only) goes to the debugging
   channel. Set `DEBUG_ON` back to `false`.
7. **Set up teams** on `/pax/kog/teams.html` (after the first push, so BigQuery names are loaded
   for matching). Fix any man shown as "not matched".
8. **Tell the PAX** about `/pax/kog/` (log PreWork, FNGs, bonuses) and the standings link, and
   retire the Google Form.
9. **Before 4 January:** check the standings page and that the 8 pm post arrives on Monday night.

## Rules

- A season is a run of Monday-to-Sunday weeks (dates set on the KoG teams page).
  **2027: six weeks, Monday 4 January to Sunday 14 February** (seeded by `0016_kog.sql`).
- Teams of about 6. A man scores only for his team.
- 1 point each:

| Event | Source | Weekly cap |
| --- | --- | --- |
| Beatdown | BigQuery attendance | 3 a week, shared with BlackOps |
| BlackOps | BigQuery attendance (AO named `BlackOps`) | shares the 3 with beatdowns |
| PreWork | logged on the site | 2 a week |
| FNG brought | logged on the site | none |
| Bonus | logged on the site, picked from the season's bonus list | none |

- One beatdown per man per day; at two AOs the same day, the first one (by start time) counts.
  A BlackOps and a beatdown on the same day both count.
- When a cap is hit, the earliest events of the week count.
- A man's week = points ÷ 3, as a percentage (always out of 3, so it can pass 100%).
- A team's week = the average of its men, 0% for anyone with no points.
- Standings = each team's average over the weeks that have started.

## Where things live

All in D1 (`migrations/0016_kog.sql`):

- `kog_seasons`, `kog_teams`, `kog_members` — set up by the KoG admins (Shrink, Floppy Disk, Quaker;
  `people.is_kog_admin`) on `/pax/kog/teams.html`. Only they can form teams.
- `kog_bonuses` — each season's bonus list (name, points), kept by the KoG admins on the teams
  page and shown on `/pax/kog/rules.html`. Deleting one hides it; bonuses already logged keep
  their points (`migrations/0017_kog_bonuses.sql`).
- `kog_entries` — PreWork, FNGs and bonuses. Anyone logged in can log for any man on any team;
  each entry keeps who logged it. The logger or a KoG admin can delete it.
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
- `/pax/kog/teams.html` — KoG admins: season dates, teams, members, BigQuery matching.
