-- monitor
UPDATE pedidos SET total = 2023.02 WHERE id = 1;

-- sesion_1
BEGIN;

-- sesion_1
UPDATE pedidos SET estado = 'enviado' WHERE id = 10;

-- sesion_2
UPDATE pedidos SET estado = 'cancelado' WHERE id = 10;

-- monitor
SELECT pid, application_name, state, wait_event_type, wait_event,
       pg_blocking_pids(pid) AS bloqueado_por, left(query, 50) AS consulta
FROM pg_stat_activity
WHERE application_name IN ('sesion_1', 'sesion_2')
ORDER BY application_name;

-- monitor
SELECT l.pid, a.application_name, l.locktype, l.mode, l.granted
FROM pg_locks l JOIN pg_stat_activity a USING (pid)
WHERE a.application_name IN ('sesion_1', 'sesion_2')
  AND l.locktype IN ('transactionid', 'tuple')
ORDER BY a.application_name, l.granted DESC;

-- sesion_1
COMMIT;

-- monitor
UPDATE pedidos SET total = 2023.02 WHERE id = 1;

-- sesion_1
BEGIN; UPDATE pedidos SET total = total WHERE id = 1;

-- sesion_2
BEGIN; UPDATE pedidos SET total = total WHERE id = 2;

-- sesion_1
UPDATE pedidos SET total = total WHERE id = 2;

-- sesion_2
UPDATE pedidos SET total = total WHERE id = 1;

-- sesion_1
ROLLBACK;

-- sesion_2
COMMIT;

-- monitor
SELECT datname, deadlocks FROM pg_stat_database WHERE datname = current_database();

-- monitor
UPDATE pedidos SET total = 2023.02 WHERE id = 1;

-- sesion_1
BEGIN; UPDATE pedidos SET total = total WHERE id = 20;

-- sesion_2
SET lock_timeout = '1s';

-- sesion_2
UPDATE pedidos SET total = total WHERE id = 20;

-- sesion_1
COMMIT;

-- sesion_1
BEGIN; SELECT id FROM pedidos WHERE estado = 'pendiente' ORDER BY id LIMIT 3 FOR UPDATE SKIP LOCKED;

-- sesion_2
BEGIN; SELECT id FROM pedidos WHERE estado = 'pendiente' ORDER BY id LIMIT 3 FOR UPDATE SKIP LOCKED;

-- sesion_1
COMMIT;

-- sesion_2
COMMIT;

-- monitor
DROP TABLE apartados;

-- monitor
UPDATE pedidos SET total = 2023.02 WHERE id = 1;
