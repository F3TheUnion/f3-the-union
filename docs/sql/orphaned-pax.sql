-- Matches orphaned PAX to 2026 backblasts that have a headcount but no names. Read-only.
-- NO NAMES = a beatdown at one of our AOs with nobody attached.
-- ORPHAN   = attendance that includes our PAX but points to an event that is not in event_info.
-- Look for a NO NAMES row and an ORPHAN row on the same date with about the same pax.
WITH no_names AS (
  SELECT e.start_date, 'NO NAMES' AS kind, e.ao_name, CAST(e.id AS STRING) AS event_id,
         CAST(e.pax_count AS INT64) AS pax, CAST(NULL AS STRING) AS q, CAST(NULL AS STRING) AS names
  FROM `f3data.analytics.event_info` e
  LEFT JOIN `f3data.analytics.attendance_info` a ON a.event_instance_id = e.id
  WHERE CAST(e.region_org_id AS STRING) = '38363'
    AND e.start_date BETWEEN '2026-01-01' AND '2026-12-31'
    AND e.ao_name IN ('The Fountain', 'The Farm', 'The Plant', 'The Clocktower', 'The Yard',
                      'The Factory', 'The Floor', 'The Redzone', 'The Show', 'The Dock')
    AND a.event_instance_id IS NULL
),
orphans AS (
  SELECT a.start_date, 'ORPHAN' AS kind, CAST(NULL AS STRING) AS ao_name,
         CAST(a.event_instance_id AS STRING) AS event_id,
         COUNT(*) AS pax,
         STRING_AGG(IF(a.q_ind = 1, a.f3_name, NULL), ', ') AS q,
         STRING_AGG(a.f3_name, ', ' ORDER BY a.f3_name) AS names
  FROM `f3data.analytics.attendance_info` a
  LEFT JOIN `f3data.analytics.event_info` e ON a.event_instance_id = e.id
  WHERE e.id IS NULL
    AND (a.start_date BETWEEN '2026-01-01' AND '2026-12-31' OR a.start_date IS NULL)
  GROUP BY a.start_date, a.event_instance_id
  HAVING COUNTIF(CAST(a.home_region_id AS STRING) = '38363') > 0
)
SELECT * FROM no_names
UNION ALL
SELECT * FROM orphans
ORDER BY start_date, kind, event_id;
