-- SQL-00-002
-- Моё решение
SELECT id, last_login_at FROM public.users
where status = 'active' AND city IS NULL
ORDER BY id ASC, last_login_at ASC