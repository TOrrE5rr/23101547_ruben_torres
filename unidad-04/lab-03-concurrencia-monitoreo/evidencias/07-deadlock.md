# Deadlock entre los pedidos 1 y 2

La sesion 1 tomo el pedido 1 y pidio el 2. La sesion 2 hizo lo contrario. PostgreSQL aborto sesion_1 con 40P01. Hice ROLLBACK en la cancelada y COMMIT en la otra. El contador deadlocks marco 1.

## Por que PostgreSQL no puede esperar un poco mas para resolverlo?

Cada sesion necesita que la otra suelte una fila para poder continuar. El tiempo por si solo no rompe el ciclo.

## Si las dos transacciones hubieran actualizado los pedidos en el mismo orden (primero el 1, despues el 2), habria deadlock?

En este caso se evita el ciclo. La segunda sesion espera por el pedido 1 antes de poder tomar el 2.


![captura](imagenes/act3.png)