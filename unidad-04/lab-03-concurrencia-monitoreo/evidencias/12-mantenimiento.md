# Mantenimiento de pedidos y clientes

Desactive autovacuum solo en pedidos y actualice 150000 filas. Despues de ejecutar el archivo de mantenimiento restaure la configuracion de la tabla y verifique que el servidor sigue con autovacuum activo.

| Momento | Vivas | Muertas | Ultimo VACUUM | Ultimo ANALYZE |
| --- | --- | --- | --- | --- |
| Antes | 1000000 | 150018 | Sin registro | 2026-12-18 14:28:06.259662-06 |
| Despues | 1000000 | 0 | 2026-12-18 14:29:25.340684-06 | 2026-12-18 14:29:25.731646-06 |

Los tiempos de pedidos y clientes, en ese orden, fueron 1482.080 ms y 407.408 ms.

## Por que uq_clientes_correo puede aparecer sin uso y aun asi conviene conservarlo?

Aparecio en el listado de esta corrida. El contador registra busquedas. Aunque no haya lecturas por ese indice, sigue evitando que dos clientes compartan el mismo correo.

## Por que no se incluye VACUUM FULL en el mantenimiento rutinario?

VACUUM FULL reescribe la tabla, necesita espacio adicional y bloquea incluso las lecturas mientras trabaja. Para el mantenimiento normal basta con dejar el espacio libre para que la tabla lo vuelva a usar. Referencia REF-U4-34 de PostgreSQL 16.


![captura](imagenes/act5.png)