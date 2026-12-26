-- Backblast text beside the names in BigQuery, for the Dec 25 problem list. Read-only.
WITH no_backblast AS (
  SELECT * FROM UNNEST([
    STRUCT(DATE '2026-02-25' AS day, 'The Farm' AS ao),
    (DATE '2026-03-25', 'The Farm'),
    (DATE '2026-05-12', 'The Clocktower'),
    (DATE '2026-08-13', 'The Show'),
    (DATE '2026-09-17', 'The Show'),
    (DATE '2026-12-22', 'The Show')
  ])
),
picked AS (
  SELECT id, '1 men missing' AS problem
  FROM `f3data.analytics.event_info`
  WHERE id IN (1310586, 1226339, 1226550, 1225932, 1225525, 1225528)
  UNION ALL
  SELECT id, '3 Sunday'
  FROM `f3data.analytics.event_info`
  WHERE id IN (1657641, 1679551, 1693967)
  UNION ALL
  -- no backblast for that AO: any other backblast that day that mentions it
  SELECT e.id, CONCAT('2 mentions ', n.ao)
  FROM no_backblast n
  JOIN `f3data.analytics.event_info` e ON e.start_date = n.day
  WHERE CAST(e.region_org_id AS STRING) = '38363'
    AND (e.ao_name = n.ao
      OR STRPOS(REPLACE(LOWER(IFNULL(e.backblast, '')), '_', ' '), LOWER(n.ao)) > 0)
),
names AS (
  SELECT event_instance_id, COUNT(*) AS names_found,
    STRING_AGG(f3_name, ', ' ORDER BY f3_name) AS names
  FROM `f3data.analytics.attendance_info`
  WHERE start_date BETWEEN '2026-01-01' AND '2026-12-31'
  GROUP BY 1
)
SELECT p.problem, e.start_date, e.ao_name, e.id, e.pax_count, n.names_found, n.names, e.backblast
FROM picked p
JOIN `f3data.analytics.event_info` e ON e.id = p.id
LEFT JOIN names n ON n.event_instance_id = e.id
ORDER BY 1, 2;
