# Modelo del demo

Tablas principales:

- `customers`
- `products`
- `orders`
- `order_items`
- `payments`

Ideas importantes:

- `orders` crece lo suficiente para que filtrar por `customer_id`, `status` y `ordered_at` ya no sea trivial.
- `payments` tiene suficientes filas para analizar consultas por `payment_status` y fecha.
- No hay índices secundarios al inicio. Solo existen los implícitos por claves primarias.
