Microsoft Windows [Versión 10.0.19045.6456]
(c) Microsoft Corporation. Todos los derechos reservados.

C:\Program Files\PostgreSQL\18\pgAdmin 4\runtime>"C:\Program Files\PostgreSQL\18\pgAdmin 4\runtime\psql.exe" "host=localhost
port=5432 dbname=practica user=postgres sslmode=prefer connect_timeout=10 keepalives=1 keepalives_idle=30 keepalives_interval
=10 keepalives_count=3" 2>>&1
psql (18.6)
WARNING: Console code page (850) differs from Windows code page (1252)
         8-bit characters might not work correctly. See psql reference
         page "Notes for Windows users" for details.
Type "help" for help.

practica=# \i 'C:/Users/moomo/Downloads/unidad04_dataset_postgresql.sql'
DROP DATABASE
CREATE DATABASE
You are now connected to database "comercial_desempeno" as user "postgres".
CREATE TABLE
INSERT 0 5
 setseed
---------

(1 row)


INSERT 0 49995
CREATE TABLE
INSERT 0 1000000
ANALYZE
ANALYZE
 clientes | pedidos
----------+---------
    50000 | 1000000
(1 row)


comercial_desempeno=# SELECT version();
                                 version
-------------------------------------------------------------------------
 PostgreSQL 18.6 on x86_64-windows, compiled by msvc-19.44.35229, 64-bit
(1 row)


comercial_desempeno=# SHOW max_parallel_workers_per_gather;
 max_parallel_workers_per_gather
---------------------------------
 2
(1 row)


comercial_desempeno=# SHOW shared_buffers;
 shared_buffers
----------------
 128MB
(1 row)


comercial_desempeno=# SELECT relname,
comercial_desempeno-#        pg_size_pretty(pg_total_relation_size(oid)) AS total,
comercial_desempeno-#        pg_size_pretty(pg_relation_size(oid))       AS tabla,
comercial_desempeno-#        reltuples::bigint                           AS filas_estimadas
comercial_desempeno-# FROM pg_class
comercial_desempeno-# WHERE relname IN ('clientes', 'pedidos')
comercial_desempeno-# ORDER BY relname;
 relname  |  total  |  tabla  | filas_estimadas
----------+---------+---------+-----------------
 clientes | 7504 kB | 6360 kB |           50000
 pedidos  | 102 MB  | 81 MB   |         1000000
(2 rows)


comercial_desempeno=# EXPLAIN
comercial_desempeno-# SELECT id, fecha, estado, total FROM pedidos
comercial_desempeno-# WHERE cliente_id = 3 AND fecha >= '2025-01-01' ORDER BY fecha DESC;
                                                 QUERY PLAN
------------------------------------------------------------------------------------------------------------
 Sort  (cost=17561.29..17561.32 rows=11 width=31)
   Sort Key: fecha DESC
   ->  Gather  (cost=1000.00..17561.10 rows=11 width=31)
         Workers Planned: 2
         ->  Parallel Seq Scan on pedidos  (cost=0.00..16560.00 rows=5 width=31)
               Filter: ((fecha >= '2025-01-01 00:00:00'::timestamp without time zone) AND (cliente_id = 3))
(6 rows)


comercial_desempeno=# EXPLAIN (ANALYZE, BUFFERS)
comercial_desempeno-# SELECT id, fecha, estado, total FROM pedidos
comercial_desempeno-# WHERE cliente_id = 3 AND fecha >= '2025-01-01' ORDER BY fecha DESC;
                                                          QUERY PLAN

-----------------------------------------------------------------------------------------------------------------------------
--
 Sort  (cost=17561.29..17561.32 rows=11 width=31) (actual time=1432.299..1703.024 rows=9.00 loops=1)
   Sort Key: fecha DESC
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=10310
   ->  Gather  (cost=1000.00..17561.10 rows=11 width=31) (actual time=8.000..1702.963 rows=9.00 loops=1)
         Workers Planned: 2
         Workers Launched: 2
         Buffers: shared hit=10310
         ->  Parallel Seq Scan on pedidos  (cost=0.00..16560.00 rows=5 width=31) (actual time=2.312..53.245 rows=3.00 loops=3
)
               Filter: ((fecha >= '2025-01-01 00:00:00'::timestamp without time zone) AND (cliente_id = 3))
               Rows Removed by Filter: 333330
               Buffers: shared hit=10310
 Planning Time: 0.190 ms
 Execution Time: 1703.080 ms
(14 rows)


comercial_desempeno=# SELECT attname, n_distinct, most_common_vals, most_common_freqs
comercial_desempeno-# FROM pg_stats
comercial_desempeno-# WHERE tablename = 'pedidos' AND attname IN ('estado', 'sucursal');
 attname  | n_distinct |                  most_common_vals                   |                  most_common_freqs

----------+------------+-----------------------------------------------------+-----------------------------------------------
-------
 estado   |          4 | {entregado,cancelado,enviado,pendiente}             | {0.8971,0.051033333,0.0318,0.020066667}
 sucursal |          5 | {Guasave,Navolato,"Los Mochis",Mazatl├ín,Culiac├ín} | {0.2031,0.20223333,0.20136666,0.19693333,0.196
36667}
(2 rows)


comercial_desempeno=# SELECT attname, n_distinct, correlation
comercial_desempeno-# FROM pg_stats
comercial_desempeno-# WHERE tablename = 'pedidos' AND attname IN ('id', 'cliente_id', 'fecha');
  attname   | n_distinct |  correlation
------------+------------+---------------
 id         |         -1 |             1
 cliente_id |      47458 |  -0.009818233
 fecha      |         -1 | -0.0004903389
(3 rows)


comercial_desempeno=# EXPLAIN ANALYZE SELECT count(*) FROM pedidos WHERE estado = 'pendiente';
                                                                QUERY PLAN

-----------------------------------------------------------------------------------------------------------------------------
-------------
 Finalize Aggregate  (cost=16539.45..16539.46 rows=1 width=8) (actual time=728.783..901.137 rows=1.00 loops=1)
   Buffers: shared hit=10310
   ->  Gather  (cost=16539.24..16539.45 rows=2 width=8) (actual time=194.380..901.113 rows=3.00 loops=1)
         Workers Planned: 2
         Workers Launched: 2
         Buffers: shared hit=10310
         ->  Partial Aggregate  (cost=15539.24..15539.25 rows=1 width=8) (actual time=64.511..64.512 rows=1.00 loops=3)
               Buffers: shared hit=10310
               ->  Parallel Seq Scan on pedidos  (cost=0.00..15518.33 rows=8361 width=0) (actual time=0.011..63.677 rows=6628
.00 loops=3)
                     Filter: ((estado)::text = 'pendiente'::text)
                     Rows Removed by Filter: 326705
                     Buffers: shared hit=10310
 Planning:
   Buffers: shared hit=8
 Planning Time: 0.242 ms
 Execution Time: 901.212 ms
(16 rows)


comercial_desempeno=# CREATE TABLE pedidos_2026 (LIKE pedidos INCLUDING DEFAULTS)
comercial_desempeno-#   WITH (autovacuum_enabled = off);
CREATE TABLE
comercial_desempeno=# INSERT INTO pedidos_2026 SELECT * FROM pedidos WHERE id <= 300000;
INSERT 0 300000
comercial_desempeno=#
comercial_desempeno=# SELECT relname, reltuples, last_analyze, last_autoanalyze
comercial_desempeno-# FROM pg_stat_user_tables JOIN pg_class USING (relname)
comercial_desempeno-# WHERE relname = 'pedidos_2026';
   relname    | reltuples | last_analyze | last_autoanalyze
--------------+-----------+--------------+------------------
 pedidos_2026 |        -1 |              |
(1 row)


comercial_desempeno=# EXPLAIN ANALYZE SELECT * FROM pedidos_2026 WHERE estado = 'pendiente';
                                                     QUERY PLAN
--------------------------------------------------------------------------------------------------------------------
 Seq Scan on pedidos_2026  (cost=0.00..4175.55 rows=433 width=260) (actual time=0.054..69.957 rows=6039.00 loops=1)
   Filter: ((estado)::text = 'pendiente'::text)
   Rows Removed by Filter: 293961
   Buffers: shared hit=3093
 Planning:
   Buffers: shared hit=14
 Planning Time: 0.244 ms
 Execution Time: 70.543 ms
(8 rows)


comercial_desempeno=# ANALYZE pedidos_2026;
ANALYZE
comercial_desempeno=# EXPLAIN ANALYZE SELECT * FROM pedidos_2026 WHERE estado = 'pendiente';
                                                            QUERY PLAN

-----------------------------------------------------------------------------------------------------------------------------
------
 Gather  (cost=1000.00..6263.50 rows=6080 width=49) (actual time=0.829..406.558 rows=6039.00 loops=1)
   Workers Planned: 2
   Workers Launched: 2
   Buffers: shared hit=3093
   ->  Parallel Seq Scan on pedidos_2026  (cost=0.00..4655.50 rows=2533 width=49) (actual time=0.011..19.879 rows=2013.00 loo
ps=3)
         Filter: ((estado)::text = 'pendiente'::text)
         Rows Removed by Filter: 97987
         Buffers: shared hit=3093
 Planning:
   Buffers: shared hit=20
 Planning Time: 2.511 ms
 Execution Time: 407.107 ms
(12 rows)


comercial_desempeno=# DROP TABLE pedidos_2026;
DROP TABLE
comercial_desempeno=# CREATE INDEX idx_pedidos_fecha ON pedidos (fecha);
CREATE INDEX
comercial_desempeno=# EXPLAIN ANALYZE SELECT count(*) FROM pedidos WHERE date(fecha) = '2025-03-15';
                                                                QUERY PLAN

-----------------------------------------------------------------------------------------------------------------------------
-------------
 Finalize Aggregate  (cost=17565.42..17565.43 rows=1 width=8) (actual time=634.385..680.702 rows=1.00 loops=1)
   Buffers: shared hit=10310
   ->  Gather  (cost=17565.21..17565.42 rows=2 width=8) (actual time=302.016..680.528 rows=3.00 loops=1)
         Workers Planned: 2
         Workers Launched: 2
         Buffers: shared hit=10310
         ->  Partial Aggregate  (cost=16565.21..16565.22 rows=1 width=8) (actual time=100.429..100.430 rows=1.00 loops=3)
               Buffers: shared hit=10310
               ->  Parallel Seq Scan on pedidos  (cost=0.00..16560.00 rows=2083 width=0) (actual time=0.176..100.224 rows=457
.33 loops=3)
                     Filter: (date(fecha) = '2025-03-15'::date)
                     Rows Removed by Filter: 332876
                     Buffers: shared hit=10310
 Planning:
   Buffers: shared hit=22 read=1
 Planning Time: 4.857 ms
 Execution Time: 680.779 ms
(16 rows)


comercial_desempeno=# EXPLAIN ANALYZE SELECT count(*) FROM pedidos
comercial_desempeno-# WHERE fecha >= '2025-03-15' AND fecha < '2025-03-16';
                                                                      QUERY PLAN

-----------------------------------------------------------------------------------------------------------------------------
-------------------------
 Aggregate  (cost=47.36..47.37 rows=1 width=8) (actual time=1.629..1.631 rows=1.00 loops=1)
   Buffers: shared hit=1 read=7
   ->  Index Only Scan using idx_pedidos_fecha on pedidos  (cost=0.42..43.92 rows=1375 width=0) (actual time=1.031..1.473 row
s=1372.00 loops=1)
         Index Cond: ((fecha >= '2025-03-15 00:00:00'::timestamp without time zone) AND (fecha < '2025-03-16 00:00:00'::times
tamp without time zone))
         Heap Fetches: 0
         Index Searches: 1
         Buffers: shared hit=1 read=7
 Planning Time: 0.190 ms
 Execution Time: 1.695 ms
(9 rows)


comercial_desempeno=# EXPLAIN ANALYZE SELECT id, nombre FROM clientes WHERE lower(correo) = 'maria.garcia@example.test';
                                                 QUERY PLAN
------------------------------------------------------------------------------------------------------------
 Seq Scan on clientes  (cost=0.00..1545.00 rows=250 width=23) (actual time=0.106..37.747 rows=1.00 loops=1)
   Filter: (lower((correo)::text) = 'maria.garcia@example.test'::text)
   Rows Removed by Filter: 49999
   Buffers: shared hit=795
 Planning:
   Buffers: shared hit=5 dirtied=1
 Planning Time: 0.267 ms
 Execution Time: 37.783 ms
(8 rows)


comercial_desempeno=# EXPLAIN ANALYZE SELECT id, fecha, total FROM pedidos ORDER BY id LIMIT 20 OFFSET 500000;
                                                                   QUERY PLAN

-----------------------------------------------------------------------------------------------------------------------------
--------------------
 Limit  (cost=18146.92..18147.65 rows=20 width=22) (actual time=247.422..247.431 rows=20.00 loops=1)
   Buffers: shared hit=6497 read=27
   ->  Index Scan using pedidos_pkey on pedidos  (cost=0.42..36293.43 rows=1000000 width=22) (actual time=0.034..212.125 rows
=500020.00 loops=1)
         Index Searches: 1
         Buffers: shared hit=6497 read=27
 Planning Time: 0.204 ms
 Execution Time: 247.464 ms
(7 rows)


comercial_desempeno=# EXPLAIN ANALYZE SELECT id, fecha, total FROM pedidos WHERE id > 500000 ORDER BY id LIMIT 20;
                                                                QUERY PLAN

-----------------------------------------------------------------------------------------------------------------------------
-------------
 Limit  (cost=0.42..1.20 rows=20 width=22) (actual time=0.078..0.089 rows=20.00 loops=1)
   Buffers: shared hit=7
   ->  Index Scan using pedidos_pkey on pedidos  (cost=0.42..19360.24 rows=498961 width=22) (actual time=0.075..0.083 rows=20
.00 loops=1)
         Index Cond: (id > 500000)
         Index Searches: 1
         Buffers: shared hit=7
 Planning:
   Buffers: shared hit=3
 Planning Time: 0.238 ms
 Execution Time: 0.120 ms
(10 rows)


comercial_desempeno=# \timing on
Timing is on.
comercial_desempeno=# CREATE INDEX idx_pedidos_cliente ON pedidos (cliente_id);
CREATE INDEX
Time: 2636.878 ms (00:02.637)
comercial_desempeno=# \timing off
Timing is off.
comercial_desempeno=# EXPLAIN (ANALYZE, BUFFERS)
comercial_desempeno-# SELECT id, fecha, estado, total FROM pedidos
comercial_desempeno-# WHERE cliente_id = 3 AND fecha >= '2025-01-01' ORDER BY fecha DESC;
                                                              QUERY PLAN

-----------------------------------------------------------------------------------------------------------------------------
----------
 Sort  (cost=86.25..86.27 rows=11 width=31) (actual time=0.289..0.292 rows=9.00 loops=1)
   Sort Key: fecha DESC
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=18 read=3
   ->  Bitmap Heap Scan on pedidos  (cost=4.59..86.06 rows=11 width=31) (actual time=0.230..0.272 rows=9.00 loops=1)
         Recheck Cond: (cliente_id = 3)
         Filter: (fecha >= '2025-01-01 00:00:00'::timestamp without time zone)
         Rows Removed by Filter: 9
         Heap Blocks: exact=18
         Buffers: shared hit=18 read=3
         ->  Bitmap Index Scan on idx_pedidos_cliente  (cost=0.00..4.58 rows=21 width=0) (actual time=0.167..0.167 rows=18.00
 loops=1)
               Index Cond: (cliente_id = 3)
               Index Searches: 1
               Buffers: shared read=3
 Planning:
   Buffers: shared hit=17 read=1
 Planning Time: 5.147 ms
 Execution Time: 0.341 ms
(18 rows)


comercial_desempeno=# DROP INDEX idx_pedidos_cliente;
DROP INDEX
comercial_desempeno=# CREATE INDEX idx_pedidos_cliente_fecha ON pedidos (cliente_id, fecha);
CREATE INDEX
comercial_desempeno=# EXPLAIN (ANALYZE, BUFFERS)
comercial_desempeno-# SELECT id, fecha, estado, total FROM pedidos
comercial_desempeno-# WHERE cliente_id = 3 AND fecha >= '2025-01-01' ORDER BY fecha DESC;
                                                                 QUERY PLAN

-----------------------------------------------------------------------------------------------------------------------------
---------------
 Sort  (cost=47.82..47.84 rows=11 width=31) (actual time=0.223..0.226 rows=9.00 loops=1)
   Sort Key: fecha DESC
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=9 read=3
   ->  Bitmap Heap Scan on pedidos  (cost=4.54..47.62 rows=11 width=31) (actual time=0.188..0.208 rows=9.00 loops=1)
         Recheck Cond: ((cliente_id = 3) AND (fecha >= '2025-01-01 00:00:00'::timestamp without time zone))
         Heap Blocks: exact=9
         Buffers: shared hit=9 read=3
         ->  Bitmap Index Scan on idx_pedidos_cliente_fecha  (cost=0.00..4.54 rows=11 width=0) (actual time=0.146..0.147 rows
=9.00 loops=1)
               Index Cond: ((cliente_id = 3) AND (fecha >= '2025-01-01 00:00:00'::timestamp without time zone))
               Index Searches: 1
               Buffers: shared read=3
 Planning:
   Buffers: shared hit=21 read=1
 Planning Time: 5.582 ms
 Execution Time: 0.268 ms
(16 rows)


comercial_desempeno=# DROP INDEX idx_pedidos_cliente_fecha;
DROP INDEX
comercial_desempeno=# CREATE INDEX idx_pedidos_fecha_cliente ON pedidos (fecha, cliente_id);
CREATE INDEX
comercial_desempeno=# EXPLAIN ANALYZE SELECT id, fecha FROM pedidos WHERE cliente_id = 3;
                                                       QUERY PLAN
-------------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1000.00..16520.43 rows=21 width=16) (actual time=5.636..644.649 rows=18.00 loops=1)
   Workers Planned: 2
   Workers Launched: 2
   Buffers: shared hit=10310
   ->  Parallel Seq Scan on pedidos  (cost=0.00..15518.33 rows=9 width=16) (actual time=1.613..85.521 rows=6.00 loops=3)
         Filter: (cliente_id = 3)
         Rows Removed by Filter: 333327
         Buffers: shared hit=10310
 Planning:
   Buffers: shared hit=21 read=1
 Planning Time: 5.289 ms
 Execution Time: 644.712 ms
(12 rows)


comercial_desempeno=# DROP INDEX idx_pedidos_fecha_cliente;
DROP INDEX
comercial_desempeno=# CREATE INDEX idx_pedidos_cliente_fecha ON pedidos (cliente_id, fecha);
CREATE INDEX
comercial_desempeno=# CREATE INDEX idx_clientes_correo_lower ON clientes (lower(correo));
CREATE INDEX
comercial_desempeno=# EXPLAIN ANALYZE SELECT id, nombre FROM clientes WHERE lower(correo) = 'maria.garcia@example.test';
                                                               QUERY PLAN

-----------------------------------------------------------------------------------------------------------------------------
-----------
 Bitmap Heap Scan on clientes  (cost=10.35..541.99 rows=250 width=23) (actual time=0.227..0.228 rows=1.00 loops=1)
   Recheck Cond: (lower((correo)::text) = 'maria.garcia@example.test'::text)
   Heap Blocks: exact=1
   Buffers: shared hit=1 read=3
   ->  Bitmap Index Scan on idx_clientes_correo_lower  (cost=0.00..10.29 rows=250 width=0) (actual time=0.185..0.185 rows=1.0
0 loops=1)
         Index Cond: (lower((correo)::text) = 'maria.garcia@example.test'::text)
         Index Searches: 1
         Buffers: shared read=3
 Planning:
   Buffers: shared hit=18 read=1
 Planning Time: 13.350 ms
 Execution Time: 0.268 ms
(12 rows)


comercial_desempeno=# CREATE UNIQUE INDEX uq_clientes_correo ON clientes (correo);
CREATE INDEX
comercial_desempeno=# INSERT INTO clientes (nombre, correo) VALUES ('Duplicado', 'maria.garcia@example.test');
ERROR:  llave duplicada viola restricción de unicidad «uq_clientes_correo»
DETAIL:  Ya existe la llave (correo)=(maria.garcia@example.test).
comercial_desempeno=# CREATE INDEX idx_pedidos_estado ON pedidos (estado);
CREATE INDEX
comercial_desempeno=# EXPLAIN ANALYZE SELECT count(*) FROM pedidos WHERE estado = 'pendiente';
                                                                     QUERY PLAN

-----------------------------------------------------------------------------------------------------------------------------
-----------------------
 Aggregate  (cost=473.77..473.78 rows=1 width=8) (actual time=7.454..7.456 rows=1.00 loops=1)
   Buffers: shared hit=1 read=20
   ->  Index Only Scan using idx_pedidos_estado on pedidos  (cost=0.42..423.60 rows=20067 width=0) (actual time=0.439..5.177
rows=19884.00 loops=1)
         Index Cond: (estado = 'pendiente'::text)
         Heap Fetches: 0
         Index Searches: 1
         Buffers: shared hit=1 read=20
 Planning:
   Buffers: shared hit=33 read=2 dirtied=1
 Planning Time: 8.152 ms
 Execution Time: 7.509 ms
(11 rows)


comercial_desempeno=# EXPLAIN ANALYZE SELECT count(*) FROM pedidos WHERE estado = 'entregado';
                                                                                  QUERY PLAN

-----------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------
 Finalize Aggregate  (cost=15501.29..15501.30 rows=1 width=8) (actual time=787.723..1023.869 rows=1.00 loops=1)
   Buffers: shared hit=2 read=771
   ->  Gather  (cost=15501.07..15501.28 rows=2 width=8) (actual time=523.543..1023.845 rows=3.00 loops=1)
         Workers Planned: 2
         Workers Launched: 2
         Buffers: shared hit=2 read=771
         ->  Partial Aggregate  (cost=14501.07..14501.08 rows=1 width=8) (actual time=174.231..174.231 rows=1.00 loops=3)
               Buffers: shared hit=2 read=771
               ->  Parallel Index Only Scan using idx_pedidos_estado on pedidos  (cost=0.42..13566.59 rows=373792 width=0) (a
ctual time=0.056..144.207 rows=300005.00 loops=3)
                     Index Cond: (estado = 'entregado'::text)
                     Heap Fetches: 0
                     Index Searches: 1
                     Buffers: shared hit=2 read=771
 Planning Time: 0.226 ms
 Execution Time: 1023.946 ms
(15 rows)


comercial_desempeno=# CREATE TABLE pedidos_carga (LIKE pedidos INCLUDING DEFAULTS INCLUDING CONSTRAINTS);
CREATE TABLE
comercial_desempeno=# ALTER TABLE pedidos_carga ADD PRIMARY KEY (id);
ALTER TABLE
comercial_desempeno=# \timing on
Timing is on.
comercial_desempeno=# INSERT INTO pedidos_carga SELECT * FROM pedidos WHERE id <= 200000;
INSERT 0 200000
Time: 2540.789 ms (00:02.541)
comercial_desempeno=# \timing off
Timing is off.
comercial_desempeno=# TRUNCATE pedidos_carga;
TRUNCATE TABLE
comercial_desempeno=# CREATE INDEX ON pedidos_carga (cliente_id, fecha);
CREATE INDEX
comercial_desempeno=# CREATE INDEX ON pedidos_carga (fecha);
CREATE INDEX
comercial_desempeno=# CREATE INDEX ON pedidos_carga (estado);
CREATE INDEX
comercial_desempeno=# CREATE INDEX ON pedidos_carga (sucursal, fecha);
CREATE INDEX
comercial_desempeno=# \timing on
Timing is on.
comercial_desempeno=# INSERT INTO pedidos_carga SELECT * FROM pedidos WHERE id <= 200000;
INSERT 0 200000
Time: 12727.541 ms (00:12.728)
comercial_desempeno=# \timing off
Timing is off.
comercial_desempeno=# SELECT pg_size_pretty(pg_relation_size('pedidos_carga')) AS tabla,
comercial_desempeno-#        pg_size_pretty(pg_indexes_size('pedidos_carga'))  AS indices;
 tabla | indices
-------+---------
 16 MB | 28 MB
(1 row)


comercial_desempeno=# DROP TABLE pedidos_carga;
DROP TABLE
comercial_desempeno=# SELECT indexrelname, idx_scan, pg_size_pretty(pg_relation_size(indexrelid)) AS tamano
comercial_desempeno-# FROM pg_stat_user_indexes
comercial_desempeno-# WHERE schemaname = 'public'
comercial_desempeno-# ORDER BY idx_scan, indexrelname;
       indexrelname        | idx_scan | tamano
---------------------------+----------+---------
 idx_pedidos_cliente_fecha |        0 | 30 MB
 uq_clientes_correo        |        0 | 2456 kB
 idx_clientes_correo_lower |        1 | 2456 kB
 idx_pedidos_fecha         |        1 | 21 MB
 idx_pedidos_estado        |        2 | 6904 kB
 pedidos_pkey              |        5 | 21 MB
 clientes_pkey             |  1000000 | 1112 kB
(7 rows)


comercial_desempeno=# SELECT indexname, indexdef FROM pg_indexes WHERE tablename IN ('clientes', 'pedidos') ORDER BY indexnam
e;
         indexname         |                                           indexdef
---------------------------+-----------------------------------------------------------------------------------------------
 clientes_pkey             | CREATE UNIQUE INDEX clientes_pkey ON public.clientes USING btree (id)
 idx_clientes_correo_lower | CREATE INDEX idx_clientes_correo_lower ON public.clientes USING btree (lower((correo)::text))
 idx_pedidos_cliente_fecha | CREATE INDEX idx_pedidos_cliente_fecha ON public.pedidos USING btree (cliente_id, fecha)
 idx_pedidos_estado        | CREATE INDEX idx_pedidos_estado ON public.pedidos USING btree (estado)
 idx_pedidos_fecha         | CREATE INDEX idx_pedidos_fecha ON public.pedidos USING btree (fecha)
 pedidos_pkey              | CREATE UNIQUE INDEX pedidos_pkey ON public.pedidos USING btree (id)
 uq_clientes_correo        | CREATE UNIQUE INDEX uq_clientes_correo ON public.clientes USING btree (correo)
(7 rows)

