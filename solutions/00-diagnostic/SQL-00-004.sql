-- SQL-00-004
-- Моё решение
SELECT orders.user_id as user_id, SUM(orders.total_amount) as total, COUNT(*) as n FROM public.orders as orders
WHERE orders.status = 'paid'
GROUP BY orders.user_id
ORDER BY orders.user_id ASC