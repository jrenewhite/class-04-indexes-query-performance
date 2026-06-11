DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS customers CASCADE;

CREATE TABLE customers (
  customer_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name text NOT NULL,
  segment text NOT NULL,
  created_at timestamp NOT NULL
);

CREATE TABLE products (
  product_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  product_name text NOT NULL,
  category text NOT NULL,
  base_price numeric(10,2) NOT NULL CHECK (base_price > 0),
  active boolean NOT NULL DEFAULT true
);

CREATE TABLE orders (
  order_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id integer NOT NULL REFERENCES customers(customer_id),
  ordered_at timestamp NOT NULL,
  status text NOT NULL CHECK (status IN ('pending', 'paid', 'completed', 'cancelled')),
  total_amount numeric(12,2) NOT NULL DEFAULT 0
);

CREATE TABLE order_items (
  order_item_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id bigint NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
  product_id integer NOT NULL REFERENCES products(product_id),
  quantity integer NOT NULL CHECK (quantity > 0),
  unit_price numeric(10,2) NOT NULL CHECK (unit_price > 0),
  line_total numeric(12,2) NOT NULL CHECK (line_total > 0)
);

CREATE TABLE payments (
  payment_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id bigint NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
  payment_status text NOT NULL CHECK (payment_status IN ('confirmed', 'pending', 'failed')),
  payment_method text NOT NULL,
  paid_at timestamp NOT NULL,
  amount numeric(12,2) NOT NULL CHECK (amount >= 0)
);
