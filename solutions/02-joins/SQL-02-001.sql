-- SQL-02-001
-- Моё решение
SELECT orders.id, users.email
FROM public.orders as orders
INNER JOIN public.users as users ON orders.user_id = users.id
WHERE orders.id <= 20
ORDER BY orders.id