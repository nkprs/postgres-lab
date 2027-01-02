-- SQL-02-005
-- Моё решение
WITH products AS (
	SELECT generate_series(1,4,1) AS product_id
	),
	week AS (
	SELECT generate_series(1,7,1) AS weekday
	)
SELECT *
FROM products
CROSS JOIN week
ORDER BY product_id, weekday