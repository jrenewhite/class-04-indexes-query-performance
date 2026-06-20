# Reporte - Home Activity

## 1. ¿Qué consulta optimizaste?

Optimicé una consulta sobre la tabla payments que busca pagos con estado failed, filtrando además por una fecha mínima (paid_at >= '2025-05-01'), ordenando los resultados por fecha descendente y limitando la salida a 100 registros.

## 2. ¿Qué problema observaste en el plan inicial?

Antes de crear el índice, PostgreSQL utilizaba un Seq Scan sobre la tabla payments. Esto implicaba recorrer toda la tabla para encontrar los registros que cumplían con las condiciones del filtro. Además, el motor necesitaba realizar un paso adicional de ordenamiento (Sort) para aplicar el ORDER BY paid_at DESC.

También se observa que se descartaron 11,610 filas durante el filtrado.

## 3. ¿Qué índice propusiste?

Propuse el siguiente índice compuesto:

CREATE INDEX idx_payments_status_paid_at
ON payments (payment_status, paid_at DESC);

Elegí este índice porque la consulta filtra por payment_status y utiliza paid_at tanto para el filtro de fecha como para el ordenamiento descendente. La estructura del índice coincide con el patrón de acceso de la consulta.

## 4. ¿Qué evidencia muestra mejora o cambio?

Antes del índice:

Plan: Seq Scan on payments
Requería un paso adicional de Sort
Execution Time: 4.128 ms

Después del índice:

Plan: Index Scan using idx_payments_status_paid_at
Ya no fue necesario realizar un Seq Scan
El índice permitió localizar directamente los registros relevantes
Execution Time: 1.127 ms

La ejecución pasó de 4.128 ms a 1.127 ms, una reducción aproximada del 73% en el tiempo de ejecución.

## 5. ¿Qué costo o tradeoff tiene tu decisión?

El índice consume espacio adicional en disco y aumenta ligeramente el costo de operaciones INSERT, UPDATE y DELETE, ya que PostgreSQL debe mantener actualizado el índice cada vez que cambian los datos de la tabla.

## 6. ¿En qué caso NO usarías este índice?

No usaría este índice si la tabla recibe una gran cantidad de escrituras y muy pocas consultas con filtros sobre payment_status y paid_at. En ese escenario, el costo de mantenimiento del índice podría superar los beneficios obtenidos en las consultas.
