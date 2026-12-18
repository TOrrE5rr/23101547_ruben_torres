-- administrador
SHOW shared_preload_libraries;

-- Comprobar la lista previa. Esta instruccion se aplica solo a la instancia vacia del LAB-03.
-- administrador
ALTER SYSTEM SET shared_preload_libraries = 'pg_stat_statements';

-- administrador
SELECT pg_reload_conf();

-- administrador
SELECT name, setting, pending_restart FROM pg_settings WHERE name = 'shared_preload_libraries';

-- Reiniciar solo la instancia de practica y reconectar antes de continuar.
-- monitor
SELECT pg_postmaster_start_time();

-- monitor
SHOW shared_preload_libraries;

-- monitor
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

-- monitor
SELECT pg_stat_statements_reset();

-- Carga del LAB-01. Variar el cliente entre 1 y 30.
SELECT id, fecha, estado, total
FROM pedidos
WHERE cliente_id = 3 AND fecha >= '2025-01-01'
ORDER BY fecha DESC;
-- Repetir 5 veces
SELECT id, fecha, total FROM pedidos ORDER BY id LIMIT 20 OFFSET 500000;
-- Repetir cada reporte 3 veces
SELECT c.ciudad, count(*), sum(p.total) FROM pedidos p JOIN clientes c ON c.id = p.cliente_id GROUP BY c.ciudad;
SELECT count(*) FROM pedidos WHERE date(fecha) = '2025-03-15';
-- Ejecutar n_mas_1.sql y una_consulta.sql antes del ranking.

-- monitor
SELECT left(regexp_replace(query, '\s+', ' ', 'g'), 70) AS consulta,
       calls,
       round(total_exec_time::numeric, 1) AS total_ms,
       round(mean_exec_time::numeric, 2)  AS media_ms,
       rows
FROM pg_stat_statements
WHERE dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
  AND query NOT ILIKE '%pg_stat_statements%'
ORDER BY total_exec_time DESC
LIMIT 6;

-- monitor
SELECT left(query, 60) AS consulta, calls, round(total_exec_time::numeric, 2) AS total_ms
FROM pg_stat_statements
WHERE query LIKE 'SELECT nombre FROM clientes%'
   OR query LIKE 'SELECT id, nombre FROM clientes WHERE id = ANY%';

-- monitor
SELECT datname, numbackends, xact_commit, xact_rollback, deadlocks, temp_files,
       round(100.0 * blks_hit / nullif(blks_hit + blks_read, 0), 2) AS pct_cache
FROM pg_stat_database WHERE datname = current_database();

-- monitor
SELECT pg_postmaster_start_time() AS inicio,
       date_trunc('second', now() - pg_postmaster_start_time()) AS tiempo_activo,
       pg_is_in_recovery() AS en_recuperacion;

-- monitor
SELECT count(*) AS conexiones, current_setting('max_connections')::int AS maximo,
       round(100.0 * count(*) / current_setting('max_connections')::int, 1) AS pct_uso
FROM pg_stat_activity WHERE backend_type = 'client backend';

-- monitor
SELECT pg_size_pretty(pg_database_size(current_database())) AS base;

-- monitor
SELECT relname, pg_size_pretty(pg_total_relation_size(relid)) AS total,
       n_live_tup, n_dead_tup, seq_scan, idx_scan, last_autovacuum
FROM pg_stat_user_tables ORDER BY pg_total_relation_size(relid) DESC;

-- sesion_2
SET application_name = 'reporte_lento';

-- sesion_2
SELECT pg_sleep(30);

-- monitor
SELECT pid, application_name, state,
       date_trunc('second', now() - query_start) AS duracion,
       left(query, 40) AS consulta
FROM pg_stat_activity
WHERE state = 'active' AND now() - query_start > interval '1 second'
  AND pid <> pg_backend_pid();

-- Confirmar que el unico reporte_lento es el pg_sleep de la sesion 2.
-- monitor
SELECT pg_cancel_backend(pid) FROM pg_stat_activity WHERE application_name = 'reporte_lento';

-- administrador
ALTER TABLE pedidos SET (autovacuum_enabled = off);

-- administrador
UPDATE pedidos SET total = total WHERE id <= 150000;

-- Antes del RESET, probar alerta_propia.sql con umbral 1 y ejecutar en la terminal
-- psql -U postgres -d comercial_desempeno -X -f unidad04_mantenimiento.sql
-- administrador
ALTER TABLE pedidos RESET (autovacuum_enabled);
