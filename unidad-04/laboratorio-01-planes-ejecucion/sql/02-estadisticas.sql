SELECT attname, n_distinct, most_common_vals, most_common_freqs
FROM pg_stats
WHERE tablename = 'pedidos' AND attname IN ('estado', 'sucursal');

SELECT attname, n_distinct, correlation
FROM pg_stats
WHERE tablename = 'pedidos' AND attname IN ('id', 'cliente_id', 'fecha');

EXPLAIN ANALYZE SELECT count(*) FROM pedidos WHERE estado = 'pendiente';

CREATE TABLE pedidos_2026 (LIKE pedidos INCLUDING DEFAULTS)
  WITH (autovacuum_enabled = off);
INSERT INTO pedidos_2026 SELECT * FROM pedidos WHERE id <= 300000;

SELECT relname, reltuples, last_analyze, last_autoanalyze
FROM pg_stat_user_tables JOIN pg_class USING (relname)
WHERE relname = 'pedidos_2026';

EXPLAIN ANALYZE SELECT * FROM pedidos_2026 WHERE estado = 'pendiente';

ANALYZE pedidos_2026;
EXPLAIN ANALYZE SELECT * FROM pedidos_2026 WHERE estado = 'pendiente';

DROP TABLE pedidos_2026;
