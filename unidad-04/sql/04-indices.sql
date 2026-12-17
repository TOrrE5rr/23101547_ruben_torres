\timing on
CREATE INDEX idx_pedidos_cliente ON pedidos (cliente_id);
\timing off

EXPLAIN (ANALYZE, BUFFERS)
SELECT id, fecha, estado, total FROM pedidos
WHERE cliente_id = 3 AND fecha >= '2025-01-01' ORDER BY fecha DESC;

DROP INDEX idx_pedidos_cliente;
CREATE INDEX idx_pedidos_cliente_fecha ON pedidos (cliente_id, fecha);
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, fecha, estado, total FROM pedidos
WHERE cliente_id = 3 AND fecha >= '2025-01-01' ORDER BY fecha DESC;

DROP INDEX idx_pedidos_cliente_fecha;
CREATE INDEX idx_pedidos_fecha_cliente ON pedidos (fecha, cliente_id);
EXPLAIN ANALYZE SELECT id, fecha FROM pedidos WHERE cliente_id = 3;

DROP INDEX idx_pedidos_fecha_cliente;
CREATE INDEX idx_pedidos_cliente_fecha ON pedidos (cliente_id, fecha);

CREATE INDEX idx_clientes_correo_lower ON clientes (lower(correo));
EXPLAIN ANALYZE SELECT id, nombre FROM clientes WHERE lower(correo) = 'maria.garcia@example.test';

ANALYZE clientes;

CREATE UNIQUE INDEX uq_clientes_correo ON clientes (correo);
INSERT INTO clientes (nombre, correo) VALUES ('Duplicado', 'maria.garcia@example.test');

CREATE INDEX idx_pedidos_estado ON pedidos (estado);
EXPLAIN ANALYZE SELECT count(*) FROM pedidos WHERE estado = 'pendiente';

EXPLAIN ANALYZE SELECT count(*) FROM pedidos WHERE estado = 'entregado';

CREATE TABLE pedidos_carga (LIKE pedidos INCLUDING DEFAULTS INCLUDING CONSTRAINTS);
ALTER TABLE pedidos_carga ADD PRIMARY KEY (id);
\timing on
INSERT INTO pedidos_carga SELECT * FROM pedidos WHERE id <= 200000;
\timing off

TRUNCATE pedidos_carga;
CREATE INDEX ON pedidos_carga (cliente_id, fecha);
CREATE INDEX ON pedidos_carga (fecha);
CREATE INDEX ON pedidos_carga (estado);
CREATE INDEX ON pedidos_carga (sucursal, fecha);
\timing on
INSERT INTO pedidos_carga SELECT * FROM pedidos WHERE id <= 200000;
\timing off

SELECT pg_size_pretty(pg_relation_size('pedidos_carga')) AS tabla,
       pg_size_pretty(pg_indexes_size('pedidos_carga'))  AS indices;
DROP TABLE pedidos_carga;

SELECT indexrelname, idx_scan, pg_size_pretty(pg_relation_size(indexrelid)) AS tamano
FROM pg_stat_user_indexes
WHERE schemaname = 'public'
ORDER BY idx_scan, indexrelname;

SELECT indexname, indexdef FROM pg_indexes WHERE tablename IN ('clientes', 'pedidos') ORDER BY indexname;
