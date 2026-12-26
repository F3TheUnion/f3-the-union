-- Regular beatdown days with no backblast, or a backblast with no names. Read-only.
-- Covers the last 30 days through yesterday. For the whole year, change first_day to DATE '2026-01-01'.
-- It cannot tell a missing backblast from a cancelled beatdown or a convergence.
-- If an AO changes its days, edit the schedule list.
WITH settings AS (
  SELECT
    DATE_SUB(CURRENT_DATE('America/New_York'), INTERVAL 30 DAY) AS first_day,
    DATE_SUB(CURRENT_DATE('America/New_York'), INTERVAL 1 DAY) AS last_day
),
schedule AS (
  SELECT * FROM UNNEST([
    STRUCT('The Fountain' AS ao_name, ['Mon', 'Wed'] AS days),
    ('The Farm', ['Mon', 'Wed']),
    ('The Dock', ['Mon', 'Wed']),
    ('The Clocktower', ['Tue', 'Thu']),
    ('The Factory', ['Tue', 'Thu']),
    ('The Redzone', ['Tue', 'Thu']),
    ('The Show', ['Tue', 'Thu']),
    ('The Yard', ['Fri']),
    ('The Floor', ['Fri']),
    ('The Plant', ['Sat'])
  ])
),
expected AS (
  SELECT d AS start_date, s.ao_name
  FROM settings, UNNEST(GENERATE_DATE_ARRAY(first_day, last_day)) AS d, schedule AS s
  WHERE FORMAT_DATE('%a', d) IN UNNEST(s.days)
),
posted AS (
  SELECT e.start_date, e.ao_name, MAX(e.pax_count) AS headcount, COUNT(a.user_id) AS names
  FROM `f3data.analytics.event_info` e
  LEFT JOIN `f3data.analytics.attendance_info` a ON a.event_instance_id = e.id
  WHERE CAST(e.region_org_id AS STRING) = '38363'
    AND e.start_date >= (SELECT first_day FROM settings)
  GROUP BY 1, 2
)
SELECT
  x.start_date,
  FORMAT_DATE('%a', x.start_date) AS day,
  x.ao_name,
  IF(p.ao_name IS NULL, 'NO BACKBLAST', 'NO NAMES') AS problem,
  p.headcount
FROM expected x
LEFT JOIN posted p ON p.start_date = x.start_date AND p.ao_name = x.ao_name
WHERE p.ao_name IS NULL OR p.names = 0
ORDER BY 1 DESC, 3;
