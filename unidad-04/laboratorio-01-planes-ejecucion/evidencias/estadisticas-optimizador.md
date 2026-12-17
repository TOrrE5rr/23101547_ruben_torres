##  ¿Por que un error de estimacion puede llevar a un mal plan?
El optimizador usa la cantidad estimada de filas para comparar el costo de los planes. Al estimar 433 filas cuando habia 6039 coincidencias, eligio un recorrido secuencial con un solo proceso. Despues de ANALYZE, eligio un recorrido secuencial paralelo y el tiempo bajo de 28 a 13 ms.

##  ¿Que conviene ejecutar despues de una carga masiva y que proceso lo haria automaticamente?
Conviene ejecutar ANALYZE sobre la tabla cargada antes de que lleguen los usuarios En este caso, la instruccion es ANALYZE pedidos_2026; Si estuviera habilitado, autovacuum actualizaria las estadisticas mediante autoanalyze al detectar suficientes cambios