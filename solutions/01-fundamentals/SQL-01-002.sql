-- SQL-01-002
-- Моё решение
SELECT price,id FROM public.products
ORDER BY price, id ASC
LIMIT 7 OFFSET 7