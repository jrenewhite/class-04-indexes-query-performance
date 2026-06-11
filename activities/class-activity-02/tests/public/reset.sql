SET client_min_messages TO warning;
DROP INDEX IF EXISTS idx_orders_customer_status_ordered_at;
ANALYZE orders;
