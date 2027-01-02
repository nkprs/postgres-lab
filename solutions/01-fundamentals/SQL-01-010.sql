-- SQL-01-010
-- Моё решение
SELECT ROUND(price * 0.9, 2) as sale, id
FROM public.products
WHERE ROUND(price * 0.9, 2) < 200
ORDER BY sale, id
LIMIT 6