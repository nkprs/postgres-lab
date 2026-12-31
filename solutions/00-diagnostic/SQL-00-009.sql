-- SQL-00-009
-- Моё решение
SELECT
    orders.id,
    ROW_NUMBER() OVER (
        PARTITION BY orders.user_id
        ORDER BY orders.created_at DESC, orders.id DESC
    ) AS position
FROM public.orders
ORDER BY orders.id;