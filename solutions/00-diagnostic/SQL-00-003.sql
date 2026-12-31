-- SQL-00-003
-- Моё решение
WITH limited_orders AS (
    SELECT 
        orders.id,
        orders.status,
        users.email
    FROM public.orders AS orders
    JOIN public.users AS users ON orders.user_id = users.id
    ORDER BY orders.id ASC
    LIMIT 30
)
SELECT id, email
FROM limited_orders
WHERE status = 'paid'
ORDER BY id ASC;