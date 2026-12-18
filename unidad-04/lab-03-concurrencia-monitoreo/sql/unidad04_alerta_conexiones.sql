
\set ON_ERROR_STOP on
\if :{?umbral}
\else
  \set umbral 80
\endif
SELECT count(*) AS conexiones,
       current_setting('max_connections')::int AS maximo,
       count(*) * 100 / current_setting('max_connections')::int >= :umbral AS alerta
FROM pg_stat_activity
WHERE backend_type = 'client backend' \gset
\if :alerta
  \echo 'ALERTA:' :conexiones 'de' :maximo 'conexiones en uso (umbral' :umbral '%)'
  DO $$ BEGIN RAISE EXCEPTION 'umbral de conexiones alcanzado'; END $$;
\else
  \echo 'OK:' :conexiones 'de' :maximo 'conexiones en uso (umbral' :umbral '%)'
\endif
