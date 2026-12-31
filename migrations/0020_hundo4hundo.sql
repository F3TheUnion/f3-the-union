-- hundo4hundo: one row per man per completed day of 2027. Days are completed in
-- order from January 1, so a man's row count is also how far he has got.
CREATE TABLE hundo_days (
  person_id TEXT NOT NULL REFERENCES people(id),
  day TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
  PRIMARY KEY (person_id, day)
);
