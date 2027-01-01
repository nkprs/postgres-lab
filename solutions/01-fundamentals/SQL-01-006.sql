-- SQL-01-006
-- Моё решение
SELECT id, city
FROM public.users
WHERE city IS DISTINCT FROM 'Москва'
ORDER BY id, city