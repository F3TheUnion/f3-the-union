-- KoG bonus list: the KoG admins set each season's bonuses (name and points);
-- men pick one when they log a bonus. Logged entries keep their own copy of the points.
CREATE TABLE kog_bonuses (
  id TEXT PRIMARY KEY,
  season_id TEXT NOT NULL REFERENCES kog_seasons(id),
  name TEXT NOT NULL,
  points INTEGER NOT NULL CHECK (points BETWEEN 1 AND 50),
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  deleted_at TEXT
);

CREATE INDEX kog_bonuses_season ON kog_bonuses (season_id);
