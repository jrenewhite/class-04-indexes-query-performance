# Reporte - Class Activity 02

## 1. ¿Qué índice creaste?

Un índice compuesto llamado `idx_orders_customer_status_ordered_at` sobre la tabla `orders`, el cual incluye las columnas `customer_id`, `status` y `ordered_at` DESC.

## 2. ¿Por qué elegiste esa columna?

Elegí este conjunto de columnas porque cubren con exactitud todos los requerimientos de la consulta original, utilizando **`customer_id` y `status`** para resolver de inmediato el filtrado de los datos en la cláusula `WHERE`, y agregando la columna **`ordered_at`** DESC para que el índice guarde la información estructurada exactamente en el mismo orden inverso que solicita la cláusula `ORDER BY`.

## 3. ¿Qué cambió en el plan?

El cambio principal en el plan de ejecución fue el **abandono total del pesado `Seq Scan`**, transformando la estrategia de PostgreSQL para que ahora utilice un eficiente **`Index Scan`** que consulta directamente el índice creado, eliminando además por completo la necesidad de realizar un filtro posterior sobre las doce mil filas y evitando tener que aplicar el algoritmo de ordenamiento **`Sort (quicksort)`** en la memoria RAM.

## 4. ¿Qué mejoró?

La mejora más evidente fue la **reducción del costo estimado de la consulta**, el cual pasó de un valor de **378.01 a prácticamente cero** debido a que el motor de la base de datos ya no tuvo que examinar e ignorar las doce mil filas que previamente descartaba el filtro, logrando que el tiempo de ejecución cayera drásticamente al obtener los registros de forma directa y con los datos previamente ordenados desde el disco.

## 5. ¿Qué tradeoff introduce este índice?

El tradeoff que introduce este índice compuesto representa un **beneficio enorme para las lecturas** al hacer el `SELECT` instantáneo y liberar recursos de procesamiento, pero a cambio **exige un costo en las operaciones de escritura** como `INSERT` y `UPDATE`, ya que la base de datos tardará un poco más de tiempo al tener que actualizar tanto la tabla principal como la estructura de este índice, sumado al **espacio de almacenamiento extra** que consumirá en el disco duro.
