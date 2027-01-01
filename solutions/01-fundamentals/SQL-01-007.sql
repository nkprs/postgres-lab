-- SQL-01-007
-- Моё решение
SELECT id,
	COALESCE(city, 'нет') AS city,
	CASE
		WHEN last_login_at IS NULL THEN 0
		ELSE 1
	END AS seen
FROM public.users
ORDER BY id, city, seen
