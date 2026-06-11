TRUNCATE payments, order_items, orders, products, customers RESTART IDENTITY CASCADE;

INSERT INTO customers (full_name, segment, created_at)
SELECT
  'Customer ' || gs,
  CASE gs % 4
    WHEN 0 THEN 'retail'
    WHEN 1 THEN 'business'
    WHEN 2 THEN 'enterprise'
    ELSE 'vip'
  END,
  timestamp '2024-01-01' + ((gs % 365) || ' days')::interval
FROM generate_series(1, 1500) AS gs;

INSERT INTO products (product_name, category, base_price, active)
SELECT
  'Product ' || gs,
  CASE gs % 5
    WHEN 0 THEN 'beverages'
    WHEN 1 THEN 'snacks'
    WHEN 2 THEN 'home'
    WHEN 3 THEN 'tech'
    ELSE 'office'
  END,
  (15 + ((gs * 7) % 180))::numeric(10,2),
  true
FROM generate_series(1, 300) AS gs;

INSERT INTO orders (customer_id, ordered_at, status, total_amount)
SELECT
  ((gs - 1) % 1500) + 1,
  timestamp '2025-01-01'
    + (((gs * 13) % 180) || ' days')::interval
    + (((gs * 17) % 86400) || ' seconds')::interval,
  CASE
    WHEN gs % 20 = 0 THEN 'cancelled'
    WHEN gs % 5 = 0 THEN 'pending'
    WHEN gs % 4 = 0 THEN 'paid'
    ELSE 'completed'
  END,
  0
FROM generate_series(1, 12000) AS gs;

INSERT INTO order_items (order_id, product_id, quantity, unit_price, line_total)
SELECT
  o.order_id,
  ((o.order_id * slot * 7) % 300) + 1,
  ((o.order_id + slot) % 4) + 1,
  p.base_price,
  (((o.order_id + slot) % 4) + 1) * p.base_price
FROM orders o
CROSS JOIN LATERAL generate_series(1, ((o.order_id - 1) % 3) + 1) AS slot
JOIN products p
  ON p.product_id = ((o.order_id * slot * 7) % 300) + 1;

UPDATE orders o
SET total_amount = totals.total_amount
FROM (
  SELECT order_id, SUM(line_total)::numeric(12,2) AS total_amount
  FROM order_items
  GROUP BY order_id
) AS totals
WHERE totals.order_id = o.order_id;

INSERT INTO payments (order_id, payment_status, payment_method, paid_at, amount)
SELECT
  o.order_id,
  CASE
    WHEN o.status = 'cancelled' AND o.order_id % 2 = 0 THEN 'failed'
    WHEN o.status = 'pending' THEN 'pending'
    WHEN o.order_id % 17 = 0 THEN 'failed'
    ELSE 'confirmed'
  END,
  CASE o.order_id % 3
    WHEN 0 THEN 'card'
    WHEN 1 THEN 'transfer'
    ELSE 'wallet'
  END,
  o.ordered_at + (((o.order_id * 11) % 7200) || ' seconds')::interval,
  o.total_amount
FROM orders o;

ANALYZE customers;
ANALYZE products;
ANALYZE orders;
ANALYZE order_items;
ANALYZE payments;
