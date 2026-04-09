-- 1. Listar todas as tabelas e seus gatilhos vinculados às funções ftg_thor_u e ftg_iut
SELECT 
    event_object_table AS tabela, 
    trigger_name AS gatilho, 
    action_statement AS acao
FROM information_schema.triggers
WHERE event_object_schema = 'public'
AND (action_statement LIKE '%ftg_thor_u%' OR action_statement LIKE '%ftg_iut%')
ORDER BY event_object_table;

-- 2. Verificar colunas de controle na tabela produtos do instrudb
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'produtos' 
AND column_name IN ('dhcriacao', 'dhupdate', 'versao', 'versaolocal', 'sttransf');
