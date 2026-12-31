-- SQL-00-007
-- Моё решение
SELECT orders.user_id AS id
FROM public.orders as orders
GROUP BY orders.user_id
HAVING COUNT(paid_at) = 0
ORDER BY orders.user_id