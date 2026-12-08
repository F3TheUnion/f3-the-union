-- KoG (Kings of the Gloom) in D1. See docs/kog-design.md.

ALTER TABLE people ADD COLUMN f3_user_id TEXT;
CREATE UNIQUE INDEX people_f3_user_id_U1 ON people(f3_user_id) WHERE f3_user_id IS NOT NULL;

-- KoG admins set up seasons and form teams.
ALTER TABLE people ADD COLUMN is_kog_admin INTEGER NOT NULL DEFAULT 0;
UPDATE people SET is_kog_admin = 1 WHERE lower(f3_name) IN ('shrink', 'floppy disk', 'quaker');

CREATE TABLE kog_seasons (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  start_date TEXT NOT NULL,
  end_date TEXT NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE kog_teams (
  id TEXT PRIMARY KEY,
  season_id TEXT NOT NULL,
  name TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (season_id) REFERENCES kog_seasons(id),
  UNIQUE (season_id, name)
);

CREATE TABLE kog_members (
  season_id TEXT NOT NULL,
  person_id TEXT NOT NULL,
  team_id TEXT NOT NULL,
  PRIMARY KEY (season_id, person_id),
  FOREIGN KEY (season_id) REFERENCES kog_seasons(id),
  FOREIGN KEY (person_id) REFERENCES people(id),
  FOREIGN KEY (team_id) REFERENCES kog_teams(id)
);

CREATE INDEX kog_members_team_N1 ON kog_members(team_id);

-- PreWork, FNGs and bonuses.
CREATE TABLE kog_entries (
  id TEXT PRIMARY KEY,
  season_id TEXT NOT NULL,
  person_id TEXT NOT NULL,
  entry_date TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('prework', 'fng', 'bonus')),
  points INTEGER NOT NULL DEFAULT 1,
  note TEXT,
  created_by_person_id TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  deleted_at TEXT,
  FOREIGN KEY (season_id) REFERENCES kog_seasons(id),
  FOREIGN KEY (person_id) REFERENCES people(id),
  FOREIGN KEY (created_by_person_id) REFERENCES people(id)
);

CREATE INDEX kog_entries_season_person_N1 ON kog_entries(season_id, person_id, entry_date);

-- Beatdowns and BlackOps from BigQuery, replaced by each nightly push.
CREATE TABLE kog_attendance (
  season_id TEXT NOT NULL,
  f3_user_id TEXT NOT NULL,
  event_date TEXT NOT NULL,
  ao_name TEXT NOT NULL,
  f3_name TEXT,
  PRIMARY KEY (season_id, f3_user_id, event_date, ao_name),
  FOREIGN KEY (season_id) REFERENCES kog_seasons(id)
);

-- BigQuery user ids and names seen in the region, for matching people.
CREATE TABLE kog_bq_users (
  f3_user_id TEXT PRIMARY KEY,
  f3_name TEXT NOT NULL,
  last_seen TEXT
);

-- The 2027 season: six weeks, Monday 4 January to Sunday 14 February 2027.
INSERT INTO kog_seasons (id, name, start_date, end_date, is_active)
VALUES ('00000000-0000-0000-0000-00000kog2027', '2027', '2027-01-04', '2027-02-14', 1);
