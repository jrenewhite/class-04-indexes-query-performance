# Reporte - Class Activity 01

## 1. ¿Qué consulta analizaste?

Analicé una consulta que busca los datos de las órdenes (`order_id`, `customer_id`, `status`, etc.) de la tabla orders, filtrando únicamente las que pertenecen al cliente 321 y que están en estado 'pending', ordenadas de la más nueva a la más vieja.

## 2. ¿Qué tablas aparecen en el plan?

En el plan de ejecución aparece únicamente la tabla `orders`.

## 3. ¿Viste Seq Scan, Index Scan u otra operación?

Vi un **`Seq Scan`** (que significa que leyó toda la tabla fila por fila), un **`Filter`** (para descartar lo que no servía) y un **`Sort`** (para ordenar los resultados por fecha en la memoria).

## 4. ¿Qué parte parece más costosa?

La parte más costosa por mucho fue el **`Seq Scan`**. El sistema tuvo que revisar las 12,000 filas de la tabla una por una y al final el filtro las terminó tirando todas a la basura (`Rows Removed by Filter: 12000`). Mirando los números, el `Seq Scan` se llevó un costo de **378.00** de un costo total de **378.01**, lo que significa que el **99.9% del esfuerzo** de la máquina se fue en esa lectura fila por fila.

## 5. ¿Qué columna podría ser candidata a índice?

La mejor candidata es la columna `customer_id`.Si le ponemos un índice, la base de datos ya no tendría que hojear las 12,000 filas en vano; iría directo a buscar al cliente 321 como si usara el índice de un libro, haciendo la consulta instantánea.
