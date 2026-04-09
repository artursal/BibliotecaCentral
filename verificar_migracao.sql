SELECT 'Gatilhos Antigos (Desejado: 0)' as status, count(*) 
FROM information_schema.triggers 
WHERE action_statement LIKE '%ftg_thor_u%' OR action_statement LIKE '%ftg_iut%';

SELECT 'Gatilhos Novos (Desejado: >0)' as status, count(*) 
FROM information_schema.triggers 
WHERE trigger_name LIKE '%_global';
