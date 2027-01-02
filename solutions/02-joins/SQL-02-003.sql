-- SQL-02-003
-- Моё решение
SELECT p.id as product_id, oi.order_id
FROM public.order_items as oi
RIGHT JOIN public.products as p ON oi.product_id = p.id
	AND oi.order_id BETWEEN 1 AND 10
ORDER BY p.id, oi.order_id