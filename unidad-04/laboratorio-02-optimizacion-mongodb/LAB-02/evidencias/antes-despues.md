# Antes y despues

| Consulta | Antes | Correccion | Despues | Costo |
|---|---|---|---|---|
| Pedidos de 2025 de un cliente | SORT <- COLLSCAN, nReturned 6, totalKeysExamined 0, totalDocsExamined 300000, 356 ms | cliente.id ascendente y fecha descendente | FETCH <- IXSCAN, nReturned 6, totalKeysExamined 6, totalDocsExamined 6, 11 ms | Espacio y mantenimiento |
| Pendientes de al menos 3000 MXN por fecha | FETCH <- SORT <- IXSCAN, nReturned 3507, totalKeysExamined 3507, totalDocsExamined 3507, 82 ms | ESR | FETCH <- IXSCAN, nReturned 3507, totalKeysExamined 5849, totalDocsExamined 3507, 54 ms | Mas llaves examinadas |
| Pendientes por estado | COLLSCAN, nReturned 5849, totalKeysExamined 0, totalDocsExamined 300000, 344 ms | Usar esr | FETCH <- IXSCAN, nReturned 5849, totalKeysExamined 5849, totalDocsExamined 5849, 45 ms | Lectura del indice y documentos |
| Entregados por estado | FETCH <- IXSCAN, nReturned 270115, totalKeysExamined 270115, totalDocsExamined 270115, 1569 ms | Probar recorrido natural | COLLSCAN, nReturned 270115, totalKeysExamined 0, totalDocsExamined 300000, 379 ms | Recorrer toda la coleccion |
| Ventas por ciudad | 5691 ms | Filtrar primero con ciudad embebida | 218 ms | Mantener el indice |
| Ciudad por referencia | 5244 ms | Leer la ciudad embebida | 218 ms | Repetir la ciudad en cada venta |
| Sucursal mas cercana | Error de indice al usar near | 2dsphere | Navolato a 7.8 km en 07-geoespacial.png | Espacio del indice espacial |

Los tiempos de explain proceden de executionTimeMillis. Los reportes de ventas usan Date.now. Los resultados se obtuvieron en la misma sesion de mongosh. Las consultas de cercania muestran el error y las distancias.
