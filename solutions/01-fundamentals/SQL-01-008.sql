-- SQL-01-008
-- Моё решение
SELECT id, ROUND(CAST(reserved_quantity AS numeric) / NULLIF(stock_quantity, 0), 3) AS ratio
FROM public.products
ORDER BY id