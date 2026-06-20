# Reporte - Home Activity

## 1. ¿Qué consulta optimizaste?

Optimicé una consulta sobre la tabla `payments` que busca filtrar las transacciones que están en estado `failed` y que fueron realizadas a partir del primero de mayo de dos mil veinticinco (`paid_at >= '2025-05-01'`), ordenando los resultados de forma cronológica inversa por la fecha de pago y limitando la salida a los primeros 100 registros (`Limit 100`).

## 2. ¿Qué problema observaste en el plan inicial?

El plan inicial mostraba un escaneo secuencial `Seq Scan` que obligaba a la base de datos a revisar toda la tabla fila por fila, teniendo que descartar manualmente 11,610 filas mediante filtros. Además, provocaba un impacto directo en la memoria del servidor al tener que ejecutar un paso de ordenamiento costoso del tipo `top-N heapsort` (que consumía 37kB de memoria) para poder cumplir con el orden inverso de las fechas.

## 3. ¿Qué índice propusiste?

Propuse y defendí el índice compuesto `idx_payments_status_paid_at` sobre las columnas `payment_status` y `paid_at`. Esta estructura es perfecta porque empareja el filtro exacto del estado y la condición de rango de la fecha, permitiendo que el optimizador de consultas resuelva el filtro del `WHERE` y elimine la necesidad de ordenar los datos de forma separada.

## 4. ¿Qué evidencia muestra mejora o cambio?

La evidencia en los planes de ejecución reales muestra una transformación rotunda: la base de datos abandonó por completo el `Seq Scan` y el paso de ordenamiento (`Sort`), cambiándolo por un `Index Scan` directo sobre el índice compuesto. Esto redujo el tiempo de ejecución de 1.173 milisegundos a tan solo 0.768 milisegundos, localizando los registros relevantes de manera inmediata.

## 5. ¿Qué costo o tradeoff tiene tu decisión?

El tradeoff de esta decisión representa una ganancia notable en las lecturas, pero introduce una penalización en el rendimiento de los procesos de escritura (`INSERT`, `UPDATE`, `DELETE`). Esto se debe a que la base de datos ahora tiene que gastar almacenamiento adicional en disco y realizar un esfuerzo extra para mantener el árbol del índice ordenado ante cualquier modificación de los datos.

## 6. ¿En qué caso NO usarías este índice?

No usaría este índice si la tabla operara en un entorno de alta transaccionalidad con escrituras masivas por segundo y donde casi nunca se consultaran reportes de pagos fallidos por fecha. En ese escenario, el costo acumulado de actualizar el índice en cada inserción superaría drásticamente los beneficios de la optimización de lectura.
