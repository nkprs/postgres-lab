DO $$
DECLARE n integer := (SELECT count(*) FROM users);
BEGIN
 IF n NOT IN (100,10000,100000) OR (SELECT count(*) FROM products)<>greatest(50,n/10)
 OR (SELECT count(*) FROM orders)<>10*n OR (SELECT count(*) FROM order_items)<>30*n
 OR (SELECT count(*) FROM payments)<>12*n THEN RAISE EXCEPTION 'Размер выборки'; END IF;
 IF EXISTS (SELECT FROM orders o LEFT JOIN
 (SELECT order_id,sum(quantity*unit_price-discount_amount) gross FROM order_items GROUP BY order_id) b
 ON b.order_id=o.id WHERE gross IS DISTINCT FROM total_amount+discount_amount)
 THEN RAISE EXCEPTION 'Сумма заказа'; END IF;
 IF EXISTS (SELECT FROM orders o LEFT JOIN payments p ON p.order_id=o.id AND p.status='success'
 WHERE p.processed_at IS DISTINCT FROM o.paid_at)
 OR EXISTS (SELECT FROM orders o JOIN payments p ON p.order_id=o.id WHERE p.amount<>o.total_amount OR p.created_at<o.reserved_at OR o.reserved_at IS NULL)
 THEN RAISE EXCEPTION 'Оплата'; END IF;
 IF EXISTS (SELECT FROM products p LEFT JOIN
 (SELECT product_id,sum(quantity) q FROM order_items i JOIN orders o ON i.order_id=o.id WHERE status='reserved' GROUP BY product_id) r
 ON r.product_id=p.id WHERE reserved_quantity<>coalesce(q,0))
 THEN RAISE EXCEPTION 'Резерв'; END IF;
 IF EXISTS (SELECT FROM pg_constraint WHERE connamespace='public'::regnamespace AND NOT convalidated)
 THEN RAISE EXCEPTION 'Есть непроверенные ограничения'; END IF;
 IF NOT EXISTS (SELECT FROM users WHERE city IS NULL AND last_login_at IS NULL)
 OR NOT EXISTS (SELECT FROM products WHERE NOT is_active)
 OR NOT EXISTS (SELECT FROM products GROUP BY category,price HAVING count(*)>1)
 OR NOT EXISTS (SELECT FROM orders WHERE status='new')
 OR NOT EXISTS (SELECT FROM orders WHERE status='cancelled')
 OR NOT EXISTS (SELECT FROM orders WHERE discount_amount>0)
 OR NOT EXISTS (SELECT FROM orders WHERE status='paid' GROUP BY paid_at HAVING count(*)>1)
 OR NOT EXISTS (SELECT FROM orders GROUP BY user_id HAVING count(*)>n)
 OR NOT EXISTS (SELECT FROM order_items i JOIN products p ON p.id=i.product_id
                WHERE unit_price<>price AND discount_amount>0 AND quantity>1)
 OR NOT EXISTS (SELECT FROM order_items GROUP BY order_id HAVING count(*)=1)
 OR NOT EXISTS (SELECT FROM order_items GROUP BY order_id HAVING count(*)>1)
 OR NOT EXISTS (SELECT FROM orders WHERE paid_at IS NOT NULL
                HAVING min(paid_at)<'2025-01-01 00:00+00' AND max(paid_at)>='2025-01-01 00:00+00'
                AND count(DISTINCT (paid_at AT TIME ZONE 'UTC')::date)<731)
 OR NOT EXISTS (SELECT FROM products WHERE stock_quantity=0)
 OR NOT EXISTS (SELECT FROM products WHERE id=greatest(50,n/10) AND NOT EXISTS (SELECT FROM order_items WHERE product_id=greatest(50,n/10)))
 OR NOT EXISTS (SELECT FROM users u WHERE NOT EXISTS (SELECT FROM orders WHERE user_id=u.id))
 OR NOT EXISTS (SELECT FROM orders GROUP BY user_id HAVING count(*)=1)
 OR NOT EXISTS (SELECT FROM payments GROUP BY order_id HAVING bool_or(status='failed') AND bool_or(status='success'))
 OR NOT EXISTS (SELECT FROM orders WHERE status='reserved' AND expires_at<'2026-01-01 00:00+00')
 THEN RAISE EXCEPTION 'Нет граничных случаев'; END IF;
END $$;
SELECT relname,pg_size_pretty(pg_table_size(oid)) AS heap,pg_size_pretty(pg_indexes_size(oid)) AS indexes
FROM pg_class WHERE relnamespace='public'::regnamespace AND relkind='r' ORDER BY relname;
SELECT (SELECT count(*) FROM users) users,(SELECT count(*) FROM products) products,
(SELECT count(*) FROM orders) orders,(SELECT count(*) FROM order_items) order_items,(SELECT count(*) FROM payments) payments;
