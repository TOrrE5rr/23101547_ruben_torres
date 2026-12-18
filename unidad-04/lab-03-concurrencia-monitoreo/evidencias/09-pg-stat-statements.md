# Consultas con mayor costo

Antes del reinicio pending_restart marco t. Revise la lista de bibliotecas de la instancia nueva, reinicie solo esa instancia y confirme que pg_stat_statements quedo cargada. Cree la extension y reinicie sus estadisticas antes de generar la carga.

Ejecute el portal para 30 clientes, la paginacion 5 veces y las consultas por ciudad y por dia 3 veces cada una. Despues corri n_mas_1.sql y una_consulta.sql.

| Consulta normalizada | Llamadas | Total ms | Media ms | Filas |
| --- | --- | --- | --- | --- |
| SELECT c.ciudad, count(*), sum(p.total) FROM pedidos p JOIN clientes c | 3 | 2827.5 | 942.50 | 15 |
| SELECT count(*) FROM pedidos WHERE date(fecha) = $1 | 3 | 941.2 | 313.73 | 3 |
| SELECT id, fecha, total FROM pedidos ORDER BY id LIMIT $1 OFFSET $2 | 5 | 776.6 | 155.32 | 100 |
| SELECT id, fecha, estado, total FROM pedidos WHERE cliente_id = $1 AND | 30 | 15.6 | 0.52 | 280 |
| SELECT nombre FROM clientes WHERE id = $1 | 200 | 7.8 | 0.04 | 200 |
| SELECT id, nombre FROM clientes WHERE id = ANY (ARRAY(SELECT generate_ | 1 | 0.7 | 0.68 | 200 |

## Que conviene optimizar primero, la consulta con mayor media_ms o la de mayor total_ms?

Empezaria por el mayor tiempo total porque libera mas capacidad. Aqui fue el reporte por ciudad con 2827.5 ms. Si el problema es una pantalla que tarda demasiado en una sola visita, tambien revisaria la media.

## Por que pg_stat_statements no refleja todo el costo de N+1?

Las 200 consultas sumaron 7.82 ms de ejecucion y la consulta unica 0.68 ms. Faltan los viajes de red, la conexion y el tiempo que ocupa la aplicacion en recibir cada respuesta.


![captura](imagenes/act4.png)