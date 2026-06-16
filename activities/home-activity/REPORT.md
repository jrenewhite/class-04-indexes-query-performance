# Reporte - Home Activity

## 1. ¿Qué consulta optimizaste?

Explica la consulta.
La consulta busca los pagos de un determinado estado y los ordena por fecha de pago descendente para mostrar primero los más recientes.

## 2. ¿Qué problema observaste en el plan inicial?

Describe el hallazgo.
La consulta debia recorrer muchos registros para encontrar los pagos con el estado solicitado y luego realizar otra operacion para ordenarlos.

## 3. ¿Qué índice propusiste?

Defiende la propuesta.
CREATE INDEX idx_payments_status_paid_at
ON payments (payment_status, paid_at DESC); 

Ya que al tratarse de pedidos la consulta mas comun es la de pagos para verificar si los pedidos seran procesados y de esta forma toma el estado de los pagos y los muestra ordenados.

## 4. ¿Qué evidencia muestra mejora o cambio?

Compara before y after.
Antes 
Hacia un escaneo completo o parcial de la tabla provocando mayor costo de operacion al escanear y optimizar.

Ahora
Usa el indice creado, reduciendo el proceso de ordenamiento y menor coste al analizar filas y ejecutar la operacion.

## 5. ¿Qué costo o tradeoff tiene tu decisión?

Explica el costo.
Aumenta el tiempo para operaciones como INSERT, UPDATE, DELETE ya que tambien debe actualizarse el indice.

## 6. ¿En qué caso NO usarías este índice?

Da un ejemplo razonable.
En tablas que reciban mucha escritura o pocas consultas 
