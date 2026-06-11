EXPLAIN ANALYZE
SELECT payment_id, order_id, payment_status, paid_at, amount
FROM payments
WHERE payment_status = 'failed'
  AND paid_at >= timestamp '2025-05-01'
ORDER BY paid_at DESC
LIMIT 100;
