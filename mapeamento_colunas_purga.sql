-- Verificar todas as colunas de ligacao nas tabelas envolvidas
SELECT 
    table_name, 
    column_name 
FROM information_schema.columns 
WHERE table_name IN (
    'itpeds', 'peds', 'pedslogs', 'worklogs', 'scitpeds', 
    'caracitpeds', 'comsxvens', 'coringaforms', 'coringaprocess'
) 
AND column_name IN ('cnped', 'cnitped', 'cnitpedven')
ORDER BY table_name;
