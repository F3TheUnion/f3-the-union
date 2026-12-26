-- Are the 12 re-posted February beatdowns in BigQuery with their names? Read-only.
WITH expected AS (
  SELECT * FROM UNNEST([
    STRUCT(DATE '2026-02-02' AS day, 'The Farm' AS ao, 12 AS should_be),
    (DATE '2026-02-17', 'The Clocktower', 10),
    (DATE '2026-02-17', 'The Factory', 3),
    (DATE '2026-02-17', 'The Redzone', 8),
    (DATE '2026-02-17', 'The Show', 2),
    (DATE '2026-02-18', 'The Dock', 5),
    (DATE '2026-02-18', 'The Farm', 11),
    (DATE '2026-02-18', 'The Fountain', 5),
    (DATE '2026-02-19', 'The Clocktower', 12),
    (DATE '2026-02-19', 'The Factory', 4),
    (DATE '2026-02-19', 'The Redzone', 7),
    (DATE '2026-02-19', 'The Show', 6)
  ])
),
found AS (
  SELECT e.start_date AS day, e.ao_name AS ao,
    COUNT(DISTINCT e.id) AS backblasts,
    COUNT(DISTINCT a.user_id) AS names_found,
    STRING_AGG(DISTINCT IF(a.q_ind = 1, a.f3_name, NULL), ', ') AS q,
    STRING_AGG(DISTINCT a.f3_name, ', ' ORDER BY a.f3_name) AS names
  FROM `f3data.analytics.event_info` e
  JOIN `f3data.analytics.attendance_info` a ON a.event_instance_id = e.id
  WHERE CAST(e.region_org_id AS STRING) = '38363'
    AND e.start_date BETWEEN '2026-02-02' AND '2026-02-19'
  GROUP BY 1, 2
)
SELECT x.day, x.ao,
  CASE
    WHEN f.day IS NULL THEN 'NOT YET'
    WHEN f.backblasts > 1 THEN 'POSTED TWICE'
    WHEN f.names_found = x.should_be THEN 'OK'
    ELSE 'CHECK NAMES'
  END AS status,
  x.should_be, IFNULL(f.names_found, 0) AS names_found, f.q, f.names
FROM expected x
LEFT JOIN found f ON f.day = x.day AND f.ao = x.ao
ORDER BY x.day, x.ao;
