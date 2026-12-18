# Quien bloqueo el pedido 10

La sesion 1 con PID 11860 quedo en idle in transaction. La sesion 2 con PID 10192 esperaba un bloqueo de tipo transactionid. En pg_locks aparecio ShareLock con granted en f. Al confirmar la primera, la otra termino con UPDATE 1.

## Que columna te dice, sin leer pg_locks, quien bloquea a quien?

La columna bloqueado_por sale de pg_blocking_pids. En la fila de 10192 aparecio 11860.

## Un usuario abrio una transaccion en una herramienta grafica y se fue a comer. Como lo detectarias con pg_stat_activity?

Buscaria sesiones en idle in transaction. Revisaria xact_start para saber cuando abrieron la transaccion, state_change para ver cuanto llevan sin trabajar y query para entender que dejaron pendiente.

![captura](imagenes/act2.png)