# Walkthrough del demo

## Objetivo

Ver evidencia antes y después de crear un índice.

## Flujo sugerido

1. Conéctate al entorno:

```bash
connection-info
```

2. Entra a PostgreSQL:

```bash
./scripts/session.sh psql
```

3. Corre una consulta con `EXPLAIN ANALYZE` sin índice:

```sql
EXPLAIN ANALYZE
SELECT order_id, customer_id, status, ordered_at
FROM orders
WHERE customer_id = 321
  AND status = 'pending'
ORDER BY ordered_at DESC;
```

4. Observa si aparece `Seq Scan`, `Sort`, costo y tiempo.

5. Crea un índice razonable:

```sql
CREATE INDEX idx_orders_customer_status_ordered_at
ON orders (customer_id, status, ordered_at DESC);
```

6. Vuelve a correr la misma consulta con `EXPLAIN ANALYZE`.

7. Compara:

- plan antes
- plan después
- tipo de scan
- costo observado

8. Cierra la demo con el tradeoff:

- mejor lectura
- más costo de escritura y mantenimiento del índice
