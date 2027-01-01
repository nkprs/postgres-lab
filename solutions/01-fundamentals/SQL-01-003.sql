-- SQL-01-003
-- Моё решение
SELECT DISTINCT city COLLATE "C"
FROM public.users
WHERE city IS NOT NULL
ORDER BY city