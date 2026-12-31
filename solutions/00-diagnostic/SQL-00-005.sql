-- SQL-00-005
-- Моё решение
-- 1
-- WITH richers AS (
-- SELECT orders.user_id as user_id,
-- 	COUNT(*) as n
-- FROM public.orders as orders
-- WHERE orders.status = 'paid'
-- GROUP BY orders.user_id
-- )
-- SELECT *
-- FROM richers
-- WHERE n >= 5
-- ORDER BY user_id ASC

-- 2
SELECT orders.user_id, COUNT(*) as n
FROM public.orders as orders
WHERE orders.status = 'paid'
GROUP BY orders.user_id
HAVING COUNT(*) >= 5
ORDER BY orders.user_id