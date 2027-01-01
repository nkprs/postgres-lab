-- SQL-01-004
-- Моё решение
SELECT id, price 
FROM public.products
WHERE category IN ('Дом', 'Игры')
	AND price BETWEEN 150 AND 350
ORDER BY id, price

-- SELECT id, price 
-- FROM public.products
-- WHERE (category = 'Дом' OR category = 'Игры')
-- 	AND price >= 150 AND price <= 350
-- ORDER BY id, price