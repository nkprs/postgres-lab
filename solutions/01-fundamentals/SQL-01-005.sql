-- SQL-01-005
-- Моё решение
SELECT id, sku
FROM public.products
WHERE sku ILIKE 'sku-1%'
ORDER BY id