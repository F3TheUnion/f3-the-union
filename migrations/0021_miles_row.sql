-- Rowing as a miles category. SQLite cannot change a CHECK, so the table is rebuilt.
CREATE TABLE miles_entries_new (
  id TEXT PRIMARY KEY,
  person_id TEXT NOT NULL,
  submitted_by_person_id TEXT NOT NULL,
  updated_by_person_id TEXT,
  activity_date TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('run', 'walk', 'ruck', 'bike', 'swim', 'row')),
  miles REAL NOT NULL CHECK (miles > 0),
  source TEXT NOT NULL DEFAULT 'web',
  source_row_number INTEGER,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  deleted_at TEXT,
  same_day_activity_confirmed INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (person_id) REFERENCES people(id),
  FOREIGN KEY (submitted_by_person_id) REFERENCES people(id),
  FOREIGN KEY (updated_by_person_id) REFERENCES people(id)
);

INSERT INTO miles_entries_new (id, person_id, submitted_by_person_id, updated_by_person_id, activity_date, category, miles, source, source_row_number, created_at, updated_at, deleted_at, same_day_activity_confirmed)
SELECT id, person_id, submitted_by_person_id, updated_by_person_id, activity_date, category, miles, source, source_row_number, created_at, updated_at, deleted_at, same_day_activity_confirmed
FROM miles_entries;

DROP TABLE miles_entries;
ALTER TABLE miles_entries_new RENAME TO miles_entries;

CREATE INDEX miles_entries_person_date_N1 ON miles_entries(person_id, activity_date);
CREATE INDEX miles_entries_submitter_N1 ON miles_entries(submitted_by_person_id);
CREATE INDEX miles_entries_active_date_N1 ON miles_entries(deleted_at, activity_date);
CREATE INDEX miles_entries_duplicate_N1 ON miles_entries(person_id, activity_date, category, deleted_at);
