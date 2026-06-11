SET client_min_messages TO warning;
DROP INDEX IF EXISTS idx_payments_status_paid_at;
ANALYZE payments;
