CREATE INDEX idx_payments_status_paid_at
ON payments (payment_status, paid_at DESC);

SELECT *
FROM payments
WHERE payment_status = 'confirmed'
ORDER BY paid_at DESC