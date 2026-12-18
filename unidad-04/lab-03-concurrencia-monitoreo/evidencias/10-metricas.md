# Metricas de PostgreSQL y MongoDB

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

Los umbrales son propuestas para empezar. Para medir operaciones por segundo en MongoDB tomaria dos lecturas, restaria los contadores y dividiria el cambio entre los segundos transcurridos. La diferencia entre datos logicos y espacio asignado depende, entre otras cosas, de la compresion.
