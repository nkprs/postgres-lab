CREATE TABLE users (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 email text UNIQUE NOT NULL, first_name text NOT NULL, last_name text NOT NULL,
 city text, country text NOT NULL, birth_date date,
 status text NOT NULL CHECK(status IN ('active','blocked','deleted')),
 created_at timestamptz NOT NULL, updated_at timestamptz NOT NULL,
 last_login_at timestamptz, deleted_at timestamptz,
 CHECK((status='deleted')=(deleted_at IS NOT NULL)), CHECK(updated_at>=created_at)
);
CREATE TABLE products (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 sku text UNIQUE NOT NULL, name text NOT NULL, category text NOT NULL,
 price numeric(14,2) NOT NULL CHECK(price>0), cost_price numeric(14,2) NOT NULL CHECK(cost_price>=0),
 stock_quantity integer NOT NULL, reserved_quantity integer NOT NULL DEFAULT 0,
 CHECK(reserved_quantity BETWEEN 0 AND stock_quantity),
 is_active boolean NOT NULL DEFAULT true, created_at timestamptz NOT NULL, updated_at timestamptz NOT NULL
);
CREATE TABLE orders (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 user_id bigint NOT NULL REFERENCES users,
 status text NOT NULL CHECK(status IN ('new','reserved','paid','cancelled')),
 total_amount numeric(14,2) NOT NULL CHECK(total_amount>0),
 discount_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK(discount_amount>=0),
 currency text NOT NULL DEFAULT 'RUB' CHECK(currency='RUB'),
 created_at timestamptz NOT NULL, updated_at timestamptz NOT NULL,
 reserved_at timestamptz, paid_at timestamptz, cancelled_at timestamptz, expires_at timestamptz,
 CHECK((status='paid')=(paid_at IS NOT NULL)),
 CHECK((status='cancelled')=(cancelled_at IS NOT NULL)),
 CHECK((status<>'new')=(reserved_at IS NOT NULL)),
 CHECK((expires_at IS NULL)=(reserved_at IS NULL)),
 CHECK(reserved_at>=created_at AND expires_at>reserved_at AND paid_at>=reserved_at AND paid_at<expires_at AND cancelled_at>=reserved_at)
);
CREATE TABLE order_items (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 order_id bigint NOT NULL REFERENCES orders, product_id bigint NOT NULL REFERENCES products,
 quantity integer NOT NULL CHECK(quantity>0), unit_price numeric(14,2) NOT NULL CHECK(unit_price>0),
 discount_amount numeric(14,2) NOT NULL DEFAULT 0 CHECK(discount_amount>=0 AND discount_amount<quantity*unit_price),
 created_at timestamptz NOT NULL, UNIQUE(order_id,product_id)
);
CREATE TABLE payments (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 order_id bigint NOT NULL REFERENCES orders, external_payment_id text UNIQUE NOT NULL,
 idempotency_key text UNIQUE NOT NULL, amount numeric(14,2) NOT NULL CHECK(amount>0),
 currency text NOT NULL CHECK(currency='RUB'),
 status text NOT NULL CHECK(status IN ('pending','failed','success')),
 payment_method text NOT NULL, created_at timestamptz NOT NULL,
 processed_at timestamptz, failure_reason text,
 CHECK(processed_at>=created_at), CHECK((status='pending')=(processed_at IS NULL)),
 CHECK((status='failed')=(failure_reason IS NOT NULL))
);
CREATE UNIQUE INDEX one_success ON payments(order_id) WHERE status='success';
