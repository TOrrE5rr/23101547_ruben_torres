CREATE INDEX idx_pedidos_fecha ON pedidos (fecha);

EXPLAIN ANALYZE SELECT count(*) FROM pedidos WHERE date(fecha) = '2025-03-15';

EXPLAIN ANALYZE SELECT count(*) FROM pedidos
WHERE fecha >= '2025-03-15' AND fecha < '2025-03-16';

EXPLAIN ANALYZE SELECT id, nombre FROM clientes WHERE lower(correo) = 'maria.garcia@example.test';

EXPLAIN ANALYZE SELECT id, fecha, total FROM pedidos ORDER BY id LIMIT 20 OFFSET 500000;

EXPLAIN ANALYZE SELECT id, fecha, total FROM pedidos WHERE id > 500000 ORDER BY id LIMIT 20;
