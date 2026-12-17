##  ¿Que condicion paso de Filter a Index Cond y por que importa?

La condicion de fecha paso a Index Cond. El indice compuesto aplica ambos criterios y encuentra directamente los 9 pedidos que cumplen. Asi se visitan 9 paginas de la tabla en lugar de 18.

##  ¿Para que otras consultas sirve el indice (cliente_id, fecha)?

Sirve para listar todos los pedidos de un cliente, buscar los de un periodo o consultar sus pedidos mas recientes con ORDER BY fecha DESC y LIMIT.

##  ¿Por que el indice (fecha, cliente_id) es poco eficiente para buscar solo por cliente?

El indice agrupa primero por fecha. Los pedidos de un mismo cliente quedan repartidos entre distintas fechas. Sin un filtro de fecha, el optimizador eligio recorrer la tabla en paralelo.