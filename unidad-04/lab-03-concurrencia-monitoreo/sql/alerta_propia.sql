\set ON_ERROR_STOP on
\if :{?umbral}
\else
  \set umbral 20
\endif
SELECT n_dead_tup AS muertas, n_live_tup AS vivas,
       n_dead_tup * 100.0 > :umbral * n_live_tup AS alerta
FROM pg_stat_user_tables
WHERE relid = 'public.pedidos'::regclass \gset
\if :alerta
  \echo 'ALERTA:' :muertas 'filas muertas para' :vivas 'vivas (umbral' :umbral '%)'
  DO $$ BEGIN RAISE EXCEPTION 'exceso de filas muertas en pedidos'; END $$;
\else
  \echo 'OK:' :muertas 'filas muertas para' :vivas 'vivas (umbral' :umbral '%)'
\endif
