-- SQL-02-002
-- Моё решение
SELECT users.id as user_id, orders.id as order_id
FROM public.users as users
LEFT JOIN public.orders as orders ON orders.user_id = users.id
	AND orders.cancelled_at IS NOT NULL
ORDER BY user_id, order_id