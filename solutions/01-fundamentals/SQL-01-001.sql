-- SQL-01-001
-- Моё решение
SELECT id,total_amount FROM public.orders
WHERE status = 'new' AND total_amount >= 500
ORDER BY id ASC 