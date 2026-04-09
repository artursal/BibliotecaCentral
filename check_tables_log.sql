-- 1. Tabelas que contêm 'peds' ou 'log' no nome
SELECT tablename 
FROM pg_tables 
WHERE schemaname = 'public' 
AND (tablename LIKE '%peds%' OR tablename LIKE '%log%')
ORDER BY tablename;

-- 2. Verificar se existe a coluna cnped em tabelas de log suspeitas
SELECT table_name, column_name
FROM information_schema.columns
WHERE table_name IN ('pedslog', 'pedslogs', 'itpedslog', 'itpedslogs', 'worklogs')
AND table_schema = 'public';
