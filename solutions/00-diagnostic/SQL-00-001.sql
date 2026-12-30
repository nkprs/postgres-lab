-- SQL-00-001
-- Моё решение
SELECT id, price FROM public.products
where is_active = true AND stock_quantity - reserved_quantity > 0
ORDER BY price DESC, id ASC
LIMIT 5
