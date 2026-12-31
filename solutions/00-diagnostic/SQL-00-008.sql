-- SQL-00-008
-- Моё решение
WITH calendar AS (
	SELECT generate_series(
	    '2025-12-25'::timestamp,
	    '2025-12-31'::timestamp,
	    INTERVAL '1 day'
	)::date AS day
)
SELECT calendar.day, COALESCE(SUM(orders.total_amount), 0) AS total
FROM public.orders as orders
RIGHT JOIN calendar ON (orders.paid_at AT TIME ZONE 'UTC')::date = calendar.day
GROUP BY calendar.day
ORDER BY calendar.day
