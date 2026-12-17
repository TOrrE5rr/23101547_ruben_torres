icrosoft Windows [Versión 10.0.19045.6456]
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