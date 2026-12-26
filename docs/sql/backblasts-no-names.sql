-- 2026 backblasts at the beatdown AOs with a headcount but no names. Read-only.
SELECT
  e.start_date,
  e.ao_name,
  e.id AS event_instance_id,
  e.pax_count
FROM `f3data.analytics.event_info` e
LEFT JOIN `f3data.analytics.attendance_info` a ON a.event_instance_id = e.id
WHERE CAST(e.region_org_id AS STRING) = '38363'
  AND e.start_date BETWEEN '2026-01-01' AND '2026-12-31'
  AND e.ao_name IN ('The Fountain', 'The Farm', 'The Plant', 'The Clocktower', 'The Yard',
                    'The Factory', 'The Floor', 'The Redzone', 'The Show', 'The Dock')
  AND a.event_instance_id IS NULL
ORDER BY 1, 2;
