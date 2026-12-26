-- 2026 days where a beatdown AO has more than one backblast. Read-only.
-- pre_work is YES when the event is tagged Pre-Workout or has pre-work, pre-ruck or pre-run in its name (some are named but not tagged).
SELECT
  a.start_date,
  e.ao_name,
  a.event_instance_id,
  ANY_VALUE(e.name) AS event_name,
  ANY_VALUE(e.start_time) AS start_time,
  IF((MAX(e.pre_workout_ind) = 1 AND MAX(e.series_id) IS NULL) OR REGEXP_CONTAINS(LOWER(ANY_VALUE(e.name)), r'pre[- ]?(work|ruck|run)'), 'YES', '') AS pre_work,
  COUNT(*) AS pax,
  STRING_AGG(IF(a.q_ind = 1, a.f3_name, NULL), ', ') AS q,
  STRING_AGG(a.f3_name, ', ' ORDER BY a.f3_name) AS names
FROM `f3data.analytics.attendance_info` a
JOIN `f3data.analytics.event_info` e ON a.event_instance_id = e.id
WHERE CAST(e.region_org_id AS STRING) = '38363'
  AND a.start_date BETWEEN '2026-01-01' AND '2026-12-31'
  AND e.ao_name IN ('The Fountain', 'The Farm', 'The Plant', 'The Clocktower', 'The Yard',
                    'The Factory', 'The Floor', 'The Redzone', 'The Show', 'The Dock')
GROUP BY 1, 2, 3
QUALIFY COUNT(*) OVER (PARTITION BY a.start_date, e.ao_name) > 1
ORDER BY start_date, ao_name, start_time;
