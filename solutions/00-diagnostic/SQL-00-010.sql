-- SQL-00-010
-- Моё решение
CREATE INDEX user_idx_orders_last ON orders(user_id, created_at, id);

-- EXPLAIN (ANALYZE, BUFFERS)
SELECT orders.id, orders.created_at
FROM public.orders as orders
WHERE orders.user_id = 1
ORDER BY orders.created_at DESC, orders.id DESC
LIMIT 1;

-- Составной индекс ускоряет поиск последнего заказа клиента, позволяя избежать полного сканирования таблицы и сортировки.
-- Цена ускорения — дополнительное дисковое пространство, нагрузка на CPU и I/O, увеличение объёма WAL и стоимости обслуживания индексов.
-- На наборе из миллиона заказов индекс занимает 39 МБ (4954 страницы по 8 КБ). Каждая вставка требует добавления индексной записи.