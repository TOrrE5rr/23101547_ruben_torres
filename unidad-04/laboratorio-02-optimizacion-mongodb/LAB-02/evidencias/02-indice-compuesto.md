# Indice por cliente y fecha

El indice cliente.id_1_fecha_-1 agrupa los pedidos por cliente y mantiene sus fechas en orden descendente. La consulta puede recorrer el rango correspondiente sin ordenar los resultados en memoria.

## ¿Por que se define fecha con -1? ¿Funcionaria tambien con 1?

El valor -1 sigue el orden solicitado. Con cliente.id fijo, un indice con fecha ascendente tambien puede entregar los resultados del mas reciente al mas antiguo al recorrerlo en sentido inverso.



