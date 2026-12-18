
\echo '== Antes'
SELECT relname, n_live_tup, n_dead_tup, last_vacuum, last_analyze
FROM pg_stat_user_tables ORDER BY relname;
\timing on
VACUUM (ANALYZE) pedidos;
VACUUM (ANALYZE) clientes;
\timing off
\echo '== Después'
SELECT relname, n_live_tup, n_dead_tup, last_vacuum, last_analyze
FROM pg_stat_user_tables ORDER BY relname;
\echo '== Índices sin uso desde el último reinicio de estadísticas'
SELECT indexrelname, pg_size_pretty(pg_relation_size(indexrelid)) AS tamano
FROM pg_stat_user_indexes WHERE idx_scan = 0 ORDER BY pg_relation_size(indexrelid) DESC;
