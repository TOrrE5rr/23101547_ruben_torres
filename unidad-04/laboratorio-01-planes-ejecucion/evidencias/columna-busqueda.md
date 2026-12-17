## ¿Por que la consulta de pendientes visito 8823 paginas para obtener 19884 filas?

Los pedidos pendientes estan repartidos entre paginas que tambien contienen pedidos de otros estados. El Bitmap Heap Scan visita cada pagina con al menos una coincidencia.
## ¿Que indice compuesto propondrias si cobranza tambien filtra por sucursal?

Propondria un indice sobre (estado, sucursal). El orden permite usar el mismo indice para buscar todos los pendientes o solo los pendientes de una sucursal.