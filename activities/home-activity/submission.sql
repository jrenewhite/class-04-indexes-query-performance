CREATE INDEX idx_payments_status_paid_at
ON payments (payment_status, paid_at DESC);

SELECT * FROM payments 
WHERE payment_status = 'failed' 
  AND paid_at >= timestamp '2025-05-01'
ORDER BY paid_at DESC
LIMIT 100;