# Lecturas fantasma

| Nivel | Inicio | Tras el INSERT | Tras COMMIT |
| --- | --- | --- | --- |
| REPEATABLE READ | 0 | 0 | 1 |
| READ COMMITTED | 0 | 1 | 1 |

El pedido nuevo aparecio dentro de la transaccion con READ COMMITTED. Con REPEATABLE READ tuve que esperar a que terminara la transaccion. Borre el pedido de prueba en cada vuelta para repetir el caso desde cero.

## Por que READ COMMITTED es suficiente para la mayoria de las pantallas de consulta y no para un reporte que suma varias tablas en varias sentencias?

Una pantalla suele obtener lo que necesita con una consulta. En un reporte con varias consultas puede entrar un pedido entre dos sumas y las cifras dejan de cuadrar. Usaria REPEATABLE READ para leer todo al mismo corte.

## Que precio tiene un nivel mas estricto?

Mantener una misma vista puede retrasar la limpieza de versiones viejas. Con SERIALIZABLE tambien puede tocar repetir una transaccion completa si hay un conflicto.
