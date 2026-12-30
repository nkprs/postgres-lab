BEGIN;
SET LOCAL search_path=public;
SET LOCAL lock_timeout='5s';
SET LOCAL timezone='UTC';
\i /practice/reset/data.sql
INSERT INTO users(email,first_name,last_name,city,country,birth_date,status,created_at,updated_at,last_login_at,deleted_at)
SELECT 'u'||i||'@example.org', (ARRAY['Иван','Софья','Марк'])[1+i%3], 'Смирнов'||i,
 (ARRAY['Москва','Казань','Москва','Омск',NULL])[1+i%5],'RU',
 CASE WHEN i%4<>0 THEN date '1975-01-01'+i%9000 END,
 CASE WHEN i%100=0 THEN 'deleted' WHEN i%23=0 THEN 'blocked' ELSE 'active' END,
 '2022-01-01','2025-12-31',CASE WHEN i%7<>0 THEN date '2025-12-01' END,
 CASE WHEN i%100=0 THEN date '2025-12-31' END FROM generate_series(1,:n) i;
INSERT INTO products(sku,name,category,price,cost_price,stock_quantity,is_active,created_at,updated_at)
SELECT 'SKU-'||i,'Модель '||i,(ARRAY['Дом','Спорт','Игры'])[1+i%3],
 100+50*(i%9),80,CASE WHEN i=greatest(50,:n/10) OR i%17=0 THEN 0 ELSE 20 END,i%13<>0,'2022-01-01','2025-12-31'
FROM generate_series(1,greatest(50,:n/10)) i;

CREATE TEMP TABLE basket ON COMMIT DROP AS
SELECT i,product_id,q,price-(i%3)*5 AS unit, (i+j)%4 AS rebate
FROM generate_series(1,:n*10) i
CROSS JOIN LATERAL generate_series(1,1+i%5) j
CROSS JOIN LATERAL (SELECT CASE WHEN j=1 AND i%3=0 THEN 1 ELSE 2+((i::bigint*37+j*7)%(greatest(50,:n/10)-3)) END product_id) k
JOIN products ON id=product_id
CROSS JOIN LATERAL (SELECT 1+(i+j)%3 q) v;
INSERT INTO orders(user_id,status,total_amount,discount_amount,created_at,updated_at,reserved_at,paid_at,cancelled_at,expires_at)
SELECT CASE WHEN i<=:n/10 THEN :n-i+1 WHEN i%7=0 THEN 1 ELSE 2+i%(:n*8/10-1) END,
 s, gross-i%8,i%8,t,t+CASE s WHEN 'new' THEN interval '0' WHEN 'reserved' THEN interval '1 min' ELSE interval '10 min' END,
 CASE WHEN s!='new' THEN t+interval '1 min' END,
 CASE WHEN s='paid' THEN t+interval '10 min' END,
 CASE WHEN s='cancelled' THEN t+interval '10 min' END,
 CASE WHEN s!='new' THEN t+interval '30 min' END
FROM (SELECT i,sum(unit*q-rebate) gross FROM basket GROUP BY i) a
CROSS JOIN LATERAL (SELECT CASE i%10 WHEN 0 THEN 'new' WHEN 1 THEN 'reserved' WHEN 2 THEN 'cancelled' ELSE 'paid' END s,
 CASE WHEN i=1 THEN timestamptz '2025-12-31 23:50+00'
 ELSE timestamptz '2024-01-01 12:00+00'+
 (CASE WHEN i%6=0 THEN 680+i%48 ELSE ((i/2)*113%365)*2 END)*interval '1 day' END t) x ORDER BY i;
INSERT INTO order_items(order_id,product_id,quantity,unit_price,discount_amount,created_at)
SELECT i,product_id,q,unit,rebate,o.created_at FROM basket JOIN orders o ON o.id=i ORDER BY i,product_id;
UPDATE products p SET reserved_quantity=r.qty,stock_quantity=stock_quantity+r.qty
FROM (SELECT product_id,sum(quantity) qty FROM order_items b JOIN orders o ON o.id=b.order_id
 WHERE o.status='reserved' GROUP BY product_id) r WHERE p.id=r.product_id;
INSERT INTO payments(order_id,external_payment_id,idempotency_key,amount,currency,status,payment_method,created_at,processed_at,failure_reason)
SELECT id,'ext-'||id||'-'||j,'key-'||id||'-'||j,total_amount,currency,state,
 CASE WHEN id%2=0 THEN 'card' ELSE 'sbp' END,created_at+j*interval '3 min',
 CASE state WHEN 'failed' THEN created_at+interval '4 min' WHEN 'success' THEN paid_at END,
 CASE WHEN state='failed' THEN 'declined' END
FROM orders CROSS JOIN LATERAL generate_series(1,CASE WHEN id%10 IN (3,4,5) THEN 2 ELSE 1 END) j
CROSS JOIN LATERAL (SELECT CASE WHEN id=1 THEN 'pending' WHEN status='paid' AND (j=2 OR id%10>5) THEN 'success' ELSE 'failed' END state) f
WHERE status!='new' ORDER BY id,j;
ANALYZE;
\i /practice/checks/verify.sql
COMMIT;
