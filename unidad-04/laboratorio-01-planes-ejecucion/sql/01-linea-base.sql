SELECT version();
SHOW max_parallel_workers_per_gather;
SHOW shared_buffers;

SELECT relname,
       pg_size_pretty(pg_total_relation_size(oid)) AS total,
       pg_size_pretty(pg_relation_size(oid))       AS tabla,
       reltuples::bigint                           AS filas_estimadas
FROM pg_class
WHERE relname IN ('clientes', 'pedidos')
ORDER BY relname;

\timing on
SELECT id, fecha, estado, total
FROM pedidos
WHERE cliente_id = 3 AND fecha >= '2025-01-01'
ORDER BY fecha DESC;

EXPLAIN
SELECT id, fecha, estado, total FROM pedidos
WHERE cliente_id = 3 AND fecha >= '2025-01-01' ORDER BY fecha DESC;

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, fecha, estado, total FROM pedidos
WHERE cliente_id = 3 AND fecha >= '2025-01-01' ORDER BY fecha DESC;
