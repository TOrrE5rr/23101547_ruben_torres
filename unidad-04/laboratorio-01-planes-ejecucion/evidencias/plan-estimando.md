## 1. ¿Que nodo concentra el tiempo?
El nodo Parallel Seq Scan concentra la mayor parte del tiempo

## 2. ¿Fue buena la estimacion de filas?
Si. Se estimaron 8 filas y se obtuvieron 9. La diferencia fue de una fila.

## 3. ¿Por que EXPLAIN sin ANALYZE no muestra tiempos reales?
Porque calcula el plan sin ejecutar la consulta. Para medir el tiempo real se usa EXPLAIN ANALYZE

## 4. ¿Que indica Rows Removed by Filter sobre la selectividad?
Cada proceso descarto unas 333,330 filas en promedio. El filtro fue muy selectivo porque solo 9 de 1,000,000 de filas cumplieron la condicion (0.0009 %)