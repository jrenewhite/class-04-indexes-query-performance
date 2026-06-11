CREATE INDEX idx_orders_customer_status_ordered_at
ON orders (customer_id, status, ordered_at DESC);
