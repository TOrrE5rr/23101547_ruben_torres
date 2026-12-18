# Informe de concurrencia, monitoreo y automatizacion

## Concurrencia

En el pedido 1 vi como cambia el resultado aunque la consulta sea la misma.

| Prueba | Resultado observado | Que paso |
| --- | --- | --- |
| READ COMMITTED | 2023.02 y luego 2123.02 | Cambio el total dentro de la transaccion |
| REPEATABLE READ | 2023.02 y luego 2023.02 y luego 2123.02 | El cambio se vio al salir de la transaccion |
| READ UNCOMMITTED | 2023.02 | No se leyo el cero sin confirmar |
| Fantasma con READ COMMITTED | 0 y luego 1 y luego 1 | Aparecio el pedido nuevo |
| Fantasma con REPEATABLE READ | 0 y luego 0 y luego 1 | El conteo cambio despues de COMMIT |
| Apartados | 2 con READ COMMITTED y 1 con SERIALIZABLE | La segunda transaccion recibio 40001 |

Para los apartados usaria SERIALIZABLE con reintentos desde el inicio. Tambien pondria una restriccion unica para que la regla se mantenga aunque otra aplicacion intente insertar.

## Bloqueos y deadlocks

El PID 11860 retenia el pedido 10 y el PID 10192 esperaba. Lo confirme con pg_blocking_pids y pg_locks. En la prueba de los pedidos 1 y 2 se formo un ciclo. Se cancelo sesion_1 y el contador marco 1.

Mantendria cortas las transacciones y modificaria los pedidos de menor a mayor id. Con lock_timeout limite la espera a un segundo. Con SKIP LOCKED las dos sesiones tomaron los grupos 26, 29, 33 y 62, 85, 106 sin repetir pedidos.

## Monitoreo

La consulta que mas tiempo acumulo fue el reporte por ciudad con 2827.5 ms en 3 llamadas. Las 200 consultas por nombre sumaron 7.82 ms en el servidor y la consulta unica 0.68 ms. La red puede ampliar la diferencia.

| Metrica | Valor | Como la leo | Cuando revisarla |
| --- | --- | --- | --- |
| PG sesiones en la base | 1 | Clientes conectados a esta base | Revisar si crecen sin bajar |
| PG confirmaciones | 366 | Transacciones que terminaron bien | Investigar una caida con la misma carga |
| PG reversiones | 4 | Incluyen pruebas canceladas | Investigar un aumento brusco |
| PG deadlocks | 1 | Ciclos detectados desde el ultimo reinicio de estadisticas | Revisar cada incremento |
| PG archivos temporales | 7 | Trabajo que llego al disco | Revisar un aumento sostenido |
| PG cache | 99.58 % | Paginas encontradas en shared_buffers | Menos de 95 % de forma sostenida |
| PG inicio y tiempo activo | 2026-12-18 14:28:57.259597-06 / 00:00:06 | Tiempo desde el arranque del servidor de practica | Reinicio fuera de una ventana prevista |
| PG en recuperacion | f | Primario | Cambio de rol inesperado |
| PG conexiones | 1 de 100 / 1.0 % | Uso del limite del servidor | Desde 80 % |
| PG base | 180 MB | Espacio total de la base | Revisar si crece mas de 20 % en un dia |
| PG pedidos | 160 MB | 1000000 filas vivas y 18 muertas | Muertas por encima del 20 % de las vivas |
| PG recorridos de pedidos | 31 secuenciales y 77 por indice | Revisar que consultas recorren la tabla | Si suben los recorridos completos y la latencia |
| PG ultimo autovacuum en pedidos | 2026-12-18 14:28:42.092156-06 | Ultima limpieza automatica conocida | Si se acumulan filas muertas sin limpieza |
| PG clientes | 12 MB | 50000 filas vivas y 0 muertas | Muertas por encima del 20 % de las vivas |
| PG recorridos de clientes | 14 secuenciales y 1000408 por indice | Revisar que consultas recorren la tabla | Si suben los recorridos completos y la latencia |
| PG ultimo autovacuum en clientes | 2026-12-18 14:28:40.370947-06 | Ultima limpieza automatica conocida | Si se acumulan filas muertas sin limpieza |
| MongoDB objetos | 350005 | Documentos de las tres colecciones | Conteo fuera de lo esperado tras la carga |
| MongoDB datos | 87.2 MB | Tamano logico sin comprimir | Crecimiento diario superior al 20 % |
| MongoDB almacenamiento | 12.0 MB | Espacio asignado a datos en disco con WiredTiger | Revisar si el disco llega al 80 % |
| MongoDB indices | 16.6 MB | Espacio para acelerar consultas | Si crece mas rapido que los datos |
| MongoDB tiempo activo | 53 s | Segundos desde que arranco el proceso | Caida inesperada del contador |
| MongoDB conexiones | 4 en uso y 143522 disponibles | Capacidad para aceptar nuevos clientes | Menos de 20 % de conexiones disponibles |
| MongoDB operaciones | 350005 insert, 0 query, 0 update | Son acumulados desde el arranque | Revisar si la tasa duplica lo habitual durante 5 min |

Estos umbrales son un punto de partida. Los ajustaria con varios dias de medicion y separaria las horas de carga de las horas de atencion.

## Incidente

- Ubicar el sintoma. El reporte no terminaba.

- Identificar la operacion. En PostgreSQL ubique reporte_lento con PID 5344. En MongoDB encontre la operacion 797 en comercial_desempeno.pedidos con 2 s de ejecucion y plan COLLSCAN.

- Revisar la causa. pg_sleep esperaba 30 segundos. En MongoDB la condicion con $where agregaba una espera por cada documento revisado.

- Cancelar solo la operacion identificada. Use pg_cancel_backend para cancelar la consulta y db.killOp con el opid que devolvio db.currentOp en esta ejecucion.

- Comprobar el resultado. La consulta de PostgreSQL termino con 57014 y pude consultar el mismo PID. En MongoDB confirme la interrupcion y volvi a consultar las operaciones activas. El opid ya no estaba.

## Automatizacion

El mantenimiento bajo la cantidad estimada de filas muertas de 150018 a 0. Las dos alertas devolvieron 0 en la prueba normal y 3 en la forzada.

Deje documentado el mantenimiento diario a las 02:30 y el chequeo de conexiones cada cinco minutos. Si una alerta devuelve error, la tarea lo anota en alertas_pendientes.log. El responsable de guardia revisaria ese archivo y el historial de la tarea. El envio de avisos por correo queda fuera de esta prueba.

## Equivalencias con SQL Server

Las DMV permiten revisar lo que esta pasando en el servidor. Para eso use pg_stat_activity, pg_locks, pg_stat_database y pg_stat_statements en PostgreSQL, ademas de currentOp, stats y serverStatus en MongoDB.

Los comandos DBCC sirven para revisar o mantener bases de datos. En la practica use VACUUM para reutilizar espacio y ANALYZE para actualizar estadisticas. Para revisar integridad existen amcheck en PostgreSQL y validate en MongoDB. Esas verificaciones tienen otro alcance y no se ejecutaron aqui.

## Por que un problema de concurrencia puede parecer un problema de desempeno?

La pantalla parece lenta aunque el cambio sea de una sola fila. En la prueba del pedido 10 el tiempo se fue en esperar a que otra sesion confirmara.

## Que diferencia hay entre monitorear y diagnosticar?

Monitorear es seguir los valores con el tiempo. Diagnosticar es usar esos datos para explicar un problema concreto, como encontrar la sesion que detuvo el pedido 10.

## Que tarea de las que hiciste a mano en esta unidad automatizarias primero en una organizacion real?

Empezaria con la alerta de conexiones. Si veo que quedan pocos lugares puedo revisar las sesiones abiertas antes de que los clientes empiecen a recibir errores.
