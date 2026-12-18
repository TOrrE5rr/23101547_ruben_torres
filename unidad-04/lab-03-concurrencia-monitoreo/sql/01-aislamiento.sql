-- sesion_1
SET application_name = 'sesion_1';   -- en la terminal 1

-- sesion_2
SET application_name = 'sesion_2';   -- en la terminal 2

-- monitor
SET application_name = 'monitor';    -- en la terminal 3

-- monitor
UPDATE pedidos SET total = 2023.02 WHERE id = 1;

-- sesion_1
BEGIN ISOLATION LEVEL READ COMMITTED;

-- sesion_1
SELECT total FROM pedidos WHERE id = 1;

-- sesion_2
UPDATE pedidos SET total = total + 100 WHERE id = 1;

-- sesion_1
SELECT total FROM pedidos WHERE id = 1;

-- sesion_1
COMMIT;

-- monitor
UPDATE pedidos SET total = 2023.02 WHERE id = 1;

-- sesion_1
BEGIN ISOLATION LEVEL REPEATABLE READ;

-- sesion_1
SELECT total FROM pedidos WHERE id = 1;

-- sesion_2
UPDATE pedidos SET total = total + 100 WHERE id = 1;

-- sesion_1
SELECT total FROM pedidos WHERE id = 1;

-- sesion_1
COMMIT;

-- sesion_1
SELECT total FROM pedidos WHERE id = 1;

-- monitor
UPDATE pedidos SET total = 2023.02 WHERE id = 1;

-- sesion_2
BEGIN;

-- sesion_2
UPDATE pedidos SET total = 0 WHERE id = 1;

-- sesion_1
BEGIN ISOLATION LEVEL READ UNCOMMITTED;

-- sesion_1
SELECT total FROM pedidos WHERE id = 1;

-- sesion_1
COMMIT;

-- sesion_2
ROLLBACK;

-- monitor
UPDATE pedidos SET total = 2023.02 WHERE id = 1;

-- sesion_1
BEGIN ISOLATION LEVEL REPEATABLE READ;

-- sesion_1
SELECT count(*) FROM pedidos WHERE cliente_id = 3 AND estado = 'pendiente';

-- sesion_2
INSERT INTO pedidos (cliente_id, fecha, estado, sucursal, total) VALUES (3, now(), 'pendiente', 'Mazatlán', 500);

-- sesion_1
SELECT count(*) FROM pedidos WHERE cliente_id = 3 AND estado = 'pendiente';

-- sesion_1
COMMIT;

-- sesion_1
SELECT count(*) FROM pedidos WHERE cliente_id = 3 AND estado = 'pendiente';

-- monitor
DELETE FROM pedidos WHERE cliente_id = 3 AND estado = 'pendiente' AND total = 500;

-- sesion_1
BEGIN ISOLATION LEVEL READ COMMITTED;

-- sesion_1
SELECT count(*) FROM pedidos WHERE cliente_id = 3 AND estado = 'pendiente';

-- sesion_2
INSERT INTO pedidos (cliente_id, fecha, estado, sucursal, total) VALUES (3, now(), 'pendiente', 'Mazatlán', 500);

-- sesion_1
SELECT count(*) FROM pedidos WHERE cliente_id = 3 AND estado = 'pendiente';

-- sesion_1
COMMIT;

-- sesion_1
SELECT count(*) FROM pedidos WHERE cliente_id = 3 AND estado = 'pendiente';

-- monitor
DELETE FROM pedidos WHERE cliente_id = 3 AND estado = 'pendiente' AND total = 500;

-- monitor
UPDATE pedidos SET total = 2023.02 WHERE id = 1;

-- monitor
CREATE TABLE apartados (
    id         SERIAL PRIMARY KEY,
    cliente_id BIGINT NOT NULL,
    creado     TIMESTAMP DEFAULT now()
);

-- sesion_1
BEGIN ISOLATION LEVEL READ COMMITTED;

-- sesion_1
SELECT count(*) FROM apartados WHERE cliente_id = 3;

-- sesion_2
BEGIN ISOLATION LEVEL READ COMMITTED;

-- sesion_2
SELECT count(*) FROM apartados WHERE cliente_id = 3;

-- sesion_1
INSERT INTO apartados (cliente_id) VALUES (3);

-- sesion_1
COMMIT;

-- sesion_2
INSERT INTO apartados (cliente_id) VALUES (3);

-- sesion_2
COMMIT;

-- monitor
SELECT count(*) FROM apartados WHERE cliente_id = 3;

-- monitor
TRUNCATE apartados;

-- sesion_1
BEGIN ISOLATION LEVEL SERIALIZABLE;

-- sesion_1
SELECT count(*) FROM apartados WHERE cliente_id = 3;

-- sesion_2
BEGIN ISOLATION LEVEL SERIALIZABLE;

-- sesion_2
SELECT count(*) FROM apartados WHERE cliente_id = 3;

-- sesion_1
INSERT INTO apartados (cliente_id) VALUES (3);

-- sesion_1
COMMIT;

-- sesion_2
INSERT INTO apartados (cliente_id) VALUES (3);

-- sesion_2
ROLLBACK;

-- monitor
SELECT count(*) FROM apartados WHERE cliente_id = 3;
