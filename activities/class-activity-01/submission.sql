 EXPLAIN ANALYZE
 SELECT order_id, customer_id, status, ordered_at, total_amount
 FROM orders
 WHERE customer_id = 321
   AND status = 'pending'
 ORDER BY ordered_at DESC;
