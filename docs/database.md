# Словарь

```mermaid
erDiagram
 users ||--o{ orders : places
 orders ||--|{ order_items : contains
 products ||--o{ order_items : appears
 orders ||--o{ payments : attempts
```

У каждой строки id — локальный bigint identity, created_at — момент создания, updated_at при наличии — момент последней правки. Суффикс _id для связей означает ссылку на id родителя. Отсутствие дочерних строк допустимо кроме состава оформленного заказа.

* users — профиль. email уникальный адрес, first_name и last_name имя и фамилия, city и country город и код страны, birth_date дата рождения. NULL у города и даты означает неизвестность. status состояние доступа, last_login_at последний вход, deleted_at мягкое удаление.
* products — товар. sku артикул, name витринное имя, category группа, price текущая цена, cost_price текущая себестоимость, stock_quantity физический остаток, reserved_quantity удержанная часть, is_active разрешает продажу.
* orders — заказ user_id покупателя. status этап, total_amount к оплате, discount_amount скидка на весь заказ, currency валюта. reserved_at начало удержания, expires_at его срок, paid_at оплата, cancelled_at отмена.
* order_items — строка корзины order_id с товаром product_id. quantity число штук, unit_price за штуку на момент покупки, discount_amount скидка на строку целиком.
* payments — попытка для order_id. external_payment_id идентификатор провайдера, idempotency_key ключ команды, amount запрошенная сумма, currency валюта, status исход, payment_method способ, processed_at момент ответа, failure_reason причина только при отказе.

Изначально B-tree по пяти PK, уникальным email, sku, паре (order_id, product_id), external_payment_id, idempotency_key и частичный уникальный one_success по order_id успешных платежей. Отдельных индексов на остальные FK нет.
