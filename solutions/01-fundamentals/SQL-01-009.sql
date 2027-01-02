-- SQL-01-009
-- Моё решение
SELECT id, (created_at AT TIME ZONE 'UTC')::date as day
FROM public.orders
WHERE created_at >= (DATE '2026-01-01' - INTERVAL '1 month') AT TIME ZONE 'UTC'
AND created_at < TIMESTAMPTZ '2026-01-01 00:00:00+00'
ORDER BY id