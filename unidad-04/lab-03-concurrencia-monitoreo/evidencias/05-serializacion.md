# Dos apartados del mismo cliente

Las dos sesiones contaron cero. Con READ COMMITTED las dos pudieron insertar y quedaron 2 apartados. Vacie la tabla y repeti con SERIALIZABLE. PostgreSQL cancelo la segunda transaccion con 40001 y quedo 1 apartado.

## Que otra solucion, sin cambiar el nivel de aislamiento, garantiza la regla?

Como esta tabla solo guarda apartados activos, bastaria con un indice unico sobre cliente_id. Si se conserva el historial, usaria uno unico parcial que tome solo los activos.

## Por que el mensaje dice might succeed if retried?

En otro intento ya se ve el apartado confirmado. Hay que volver a empezar desde la lectura y respetar la regla. El nuevo intento puede terminar sin insertar y aun asi ser correcto.


![captura](imagenes/act1.png)