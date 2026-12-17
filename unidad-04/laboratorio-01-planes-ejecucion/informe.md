
# Informe de desempeño y optimizacion de consultas en PostgreSQL

## 1. Situacion inicial

La base de datos comercial_desempeno cuenta con 50000 clientes y 1000000 de pedidos. Inicialmente, las tablas solo contaban con los indices de sus llaves primarias.

La consulta de pedidos de un cliente durante 2025 presento un tiempo de ejecucion de 1703.080 ms para obtener solamente 9 registros.

El plan de ejecucion mostro un Parallel Seq Scan que recorrio toda la tabla, consultando 10310 paginas y descartando aproximadamente 333330 filas por proceso. La principal causa de la lentitud fue la falta de un indice adecuado para los filtros de cliente y fecha.

## 2. Estadisticas

El optimizador utiliza las estadisticas para conocer la cantidad de registros, los valores distintos, la frecuencia de los datos y su distribucion dentro de la tabla.

En la tabla pedidos_2026, antes de ejecutar ANALYZE, el optimizador estimo 433 filas cuando realmente existian 6039 coincidencias.

Despues de ejecutar ANALYZE, la estimacion cambio a 6080 filas, acercandose al resultado real. Sin embargo, el tiempo aumento de 70.543 ms a 407.107 ms al utilizar un plan paralelo, demostrando que una mejor estimacion no siempre garantiza una ejecucion mas rapida.

## 3. Reescrituras

Aplicar funciones directamente sobre columnas indexadas puede impedir que el optimizador aproveche los indices existentes.

En la consulta de pedidos de un dia se sustituyo date(fecha) por un rango de fechas, reduciendo el tiempo de 680.779 ms a 1.695 ms.

En la busqueda por correo se creo un indice sobre lower(correo), permitiendo realizar busquedas sin distinguir mayusculas y minusculas.

Tambien se sustituyo la paginacion con OFFSET por la paginacion por llave, evitando recorrer 500000 registros innecesarios.

## 4. Indices creados

| Indice | Tipo | Columnas | Consulta que atiende | Justificacion |
|--------|------|----------|----------------------|---------------|
| idx_pedidos_fecha | B-tree simple | fecha | Pedidos de un dia | Permite realizar busquedas por rangos de fechas |
| idx_pedidos_cliente | B-tree simple | cliente_id | Pedidos de un cliente | Localiza los pedidos sin recorrer toda la tabla |
| idx_pedidos_cliente_fecha | B-tree compuesto | cliente_id, fecha | Pedidos de un cliente por periodo | Primero filtra por igualdad y despues por rango |
| idx_pedidos_fecha_cliente | B-tree compuesto | fecha, cliente_id | Busquedas por fecha y cliente | Se utilizo para comprobar la importancia del orden de las columnas y posteriormente se elimino |
| idx_clientes_correo_lower | B-tree sobre expresion | lower(correo) | Busqueda por correo | Permite buscar sin distinguir mayusculas y minusculas |
| uq_clientes_correo | B-tree unico | correo | Registro de clientes | Evita correos exactamente iguales |
| idx_pedidos_estado | B-tree simple | estado | Pedidos pendientes | Facilita la busqueda de estados poco frecuentes |

El indice simple sobre cliente_id fue eliminado al crear el indice compuesto, debido a que este tambien permite realizar busquedas solamente por cliente.

## 5. Costo de los indices

Se realizaron dos cargas de 200000 registros para medir el impacto de los indices en las operaciones de escritura.

| Concepto | Resultado |
|----------|-----------|
| Carga sin indices adicionales | 2540.789 ms |
| Carga con cuatro indices adicionales | 12727.541 ms |
| Incremento del tiempo de carga | 5.01 veces |
| Espacio de la tabla | 16 MB |
| Espacio total de los indices | 28 MB |

Los resultados muestran que los indices incrementan el tiempo de escritura y el consumo de almacenamiento, debido a que PostgreSQL debe actualizar cada indice durante la insercion de registros.

### Espacio de los indices adicionales conservados

| Indice | Espacio |
|--------|---------|
| idx_pedidos_cliente_fecha | 30 MB |
| idx_pedidos_fecha | 21 MB |
| idx_pedidos_estado | 6904 kB |
| idx_clientes_correo_lower | 2456 kB |
| uq_clientes_correo | 2456 kB |

## 6. Indices que no crearia

Evitaria crear un indice adicional sobre pedidos.id porque la llave primaria ya cuenta con uno.

Tampoco conservaria el indice (fecha, cliente_id) para buscar pedidos solamente por cliente, debido a que el optimizador realizo un Parallel Seq Scan con un tiempo de 644.712 ms.

Evitaria mantener un indice simple sobre cliente_id junto con el compuesto (cliente_id, fecha), ya que ambos permiten buscar por cliente y mantenerlos incrementaria el costo de escritura.

Finalmente, evitaria crear indices exclusivamente para consultas de pedidos entregados, debido a que representan aproximadamente el 90 % de los registros. En la prueba realizada, el optimizador utilizo un Parallel Index Only Scan que tardo 1023.946 ms.

## 7. Respuesta a Direccion

Los resultados obtenidos indican que para las consultas evaluadas fue suficiente optimizar las sentencias SQL y crear indices adecuados, sin necesidad de adquirir un servidor mas grande.

### Comparacion de resultados antes y despues

| Consulta | Antes (ms) | Correccion | Despues (ms) | Paginas leidas antes / despues | Costo de la correccion |
|----------|------------|------------|--------------|--------------------------------|------------------------|
| Pedidos de 2025 de un cliente | 1703.080 | Indice (cliente_id, fecha) | 0.268 | 10310 / 12 | 30 MB y costo de escritura |
| Pedidos de un dia | 680.779 | Reescritura por rango | 1.695 | 10310 / 8 | Sin costo adicional de reescritura |
| Busqueda por correo | 37.783 | Indice lower(correo) | 0.268 | 795 / 4 | 2456 kB y costo de escritura |
| Pagina 25 001 | 247.464 | Paginacion por llave | 0.120 | 6524 / 7 | Cambio en la aplicacion |
| Pedidos pendientes | 901.212 | Indice estado | 7.509 | 10310 / 21 | 6904 kB y costo de escritura |

### Mejora del rendimiento

| Consulta | Mejora aproximada |
|----------|-------------------|
| Pedidos de 2025 de un cliente | 6355 veces mas rapida |
| Pedidos de un dia | 402 veces mas rapida |
| Busqueda por correo | 141 veces mas rapida |
| Pagina 25 001 | 2062 veces mas rapida |
| Pedidos pendientes | 120 veces mas rapida |

La consulta principal paso de 1703.080 ms a 0.268 ms, logrando una reduccion superior al 99.98 % en el tiempo de ejecucion.

El costo de estas mejoras fue aproximadamente 62.54 MB de almacenamiento en indices adicionales, un mayor consumo de memoria y un incremento en el tiempo de escritura.

Los tiempos corresponden a las ejecuciones individuales registradas en PostgreSQL 18.6. Para obtener las medianas se requieren mediciones adicionales.

# 21. Preguntas de reflexion

## 1. ¿Por que medir antes de corregir es indispensable?

Porque permite identificar la causa real del problema, establecer una linea base y comprobar si los cambios realizados mejoraron el rendimiento.

## 2. ¿Que informacion proporciona EXPLAIN ANALYZE que el tiempo total no proporciona?

Muestra los nodos del plan de ejecucion, las filas estimadas y reales, los tiempos por operacion, los filtros aplicados y los indices utilizados.

## 3. Si el optimizador ignora un indice, ¿es un error del optimizador? ¿Como lo averiguas?

No necesariamente. Puede considerar mas eficiente recorrer la tabla completa debido a la cantidad de registros solicitados. Se comprueba mediante EXPLAIN ANALYZE, revisando las estadisticas y la selectividad de la consulta.

## 4. ¿Por que agregar indices a todas las columnas empeora el rendimiento de un sistema transaccional?

Porque cada insercion, actualizacion o eliminacion puede requerir mantenimiento de los indices, aumentando el consumo de recursos, almacenamiento y tiempo de escritura.

## 5. ¿Que cambiaria si pedidos tuviera 100 millones de filas en lugar de un millon?

Aumentaria el consumo de almacenamiento, memoria y tiempo de procesamiento. Los recorridos completos serian mas costosos, por lo que seria importante evaluar el particionamiento de tablas, mantener actualizadas las estadisticas y utilizar indices adecuados.
