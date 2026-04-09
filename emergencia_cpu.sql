-- 1. Verificar workers de autovacuum ativos agora
SELECT datname, query, state, wait_event, backend_type, 
       now() - query_start as duracao
FROM pg_stat_activity 
WHERE backend_type = 'autovacuum worker';

-- 2. Verificar processos que mais consomem tempo ou estao esperando
SELECT pid, datname, usename, query, state, wait_event_type, wait_event
FROM pg_stat_activity
WHERE state != 'idle'
ORDER BY query_start ASC;
