

## Situacion inicial y diagnostico

Los tiempos de explain proceden de executionTimeMillis. Los reportes de ventas usan Date.now. Los resultados se obtuvieron en la misma sesion de mongosh.

La consulta de un cliente obtiene seis pedidos de 2025 en una coleccion de 300000 documentos. La linea base combina un recorrido completo y un ordenamiento. SORT <- COLLSCAN, nReturned 6, totalKeysExamined 0, totalDocsExamined 300000, 356 ms.

## Indices creados y regla ESR

El indice por cliente y fecha permite recorrer directamente el periodo en orden descendente. FETCH <- IXSCAN, nReturned 6, totalKeysExamined 6, totalDocsExamined 6, 11 ms.

En cobranza se comparo estado, total y fecha con estado, fecha y total. ESR aprovecha la igualdad en estado y el orden de fecha antes del rango de total. Se retiro ers al terminar la prueba.

ERS. FETCH <- SORT <- IXSCAN, nReturned 3507, totalKeysExamined 3507, totalDocsExamined 3507, 82 ms.

ESR. FETCH <- IXSCAN, nReturned 3507, totalKeysExamined 5849, totalDocsExamined 3507, 54 ms.

## Selectividad

Pendiente representa cerca del 2 % de los pedidos y entregado cerca del 90 %. Con el estado mas frecuente, buscar cada llave y recuperar el documento puede costar mas que recorrer la coleccion.

Entregados con indice. FETCH <- IXSCAN, nReturned 270115, totalKeysExamined 270115, totalDocsExamined 270115, 1569 ms.

Entregados con recorrido natural. COLLSCAN, nReturned 270115, totalKeysExamined 0, totalDocsExamined 300000, 379 ms.

## Agregaciones y desnormalizacion

La ciudad embebida conserva el domicilio al momento de la venta. Filtrar el mes al inicio permite agrupar menos pedidos. La alternativa con referencias consulta la ciudad registrada en la ficha actual del cliente.

Filtro inicial. 218 ms.

Agrupacion inicial. 5691 ms.

Consulta con enlace a clientes. 5244 ms.

## Geoespacial y hashed

El indice 2dsphere permite consultar cercania y obtener las distancias a las cinco sucursales. Navolato es la mas cercana. El indice hashed permite buscar un correo por igualdad y pierde el orden que necesita la consulta por rango.

## Mantenimiento y cache

Se consultaron los usos y tamanos de los indices antes de ocultar esr. Al ocultar esr, el planificador deja de considerarlo mientras el servidor sigue manteniendolo. El ultimo paso de la prueba vuelve a habilitarlo.

Plan con esr oculto. FETCH <- IXSCAN, nReturned 3507, totalKeysExamined 300000, totalDocsExamined 300000, 2158 ms.

Cache de WiredTiger. Maximo de 5094 MB, 149 MB en cache y 2014 paginas leidas a cache.

## Tres semejanzas con PostgreSQL

Ambos motores permiten revisar el trabajo de una consulta con un plan de ejecucion.

En ambos importa el orden de las columnas o campos de un indice compuesto.

Los dos requieren espacio para indices y trabajo adicional al modificar datos.

## Tres diferencias con PostgreSQL

PostgreSQL estima costos con estadisticas. MongoDB puede evaluar planes candidatos durante una prueba.

En el LAB-01 los clientes y pedidos se relacionan por llaves. En el LAB-02 se puede consultar la ciudad dentro del pedido o buscarla en clientes.

PostgreSQL informa buffers por consulta y MongoDB expone contadores generales de WiredTiger en serverStatus.

## ¿Por que el diseno del documento es una decision de desempeno en MongoDB y no solo de modelado?

Determina si los datos necesarios se recuperan juntos o requieren otra busqueda. La ciudad embebida reduce el trabajo del reporte y ocupa espacio en cada pedido.

## ¿Que significa elegir planes por competencia y no por costo estimado? ¿Que ventaja y que riesgo tiene?

El motor compara el progreso inicial de varios planes. Puede elegir con datos observados, aunque una muestra poco representativa puede favorecer un plan que termine siendo mas lento.

## ¿Por que ocultar un indice es mas seguro que eliminarlo?

Permite observar el efecto sobre las consultas y restaurar su uso sin reconstruirlo.

## ¿Que indices sobrarian si la aplicacion nunca filtrara por estado?

Revisaria esr y descartaria ers. Ambos comienzan por estado. Conservaria el indice por cliente y fecha para la consulta individual y evaluaria fecha_1 segun las consultas por periodo.
