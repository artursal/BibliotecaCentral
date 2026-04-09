-- 1. Encontrar tabelas que dependem de peds (Fks apontando para peds)
SELECT
    tc.table_name AS tabela_filha,
    kcu.column_name AS coluna_filha,
    ccu.table_name AS tabela_pai,
    ccu.column_name AS coluna_pai
FROM
    information_schema.table_constraints AS tc
    JOIN information_schema.key_column_usage AS kcu
      ON tc.constraint_name = kcu.constraint_name
      AND tc.table_schema = kcu.table_schema
    JOIN information_schema.constraint_column_usage AS ccu
      ON ccu.constraint_name = tc.constraint_name
      AND ccu.table_schema = tc.table_schema
WHERE tc.constraint_type = 'FOREIGN KEY' 
  AND ccu.table_name = 'peds'
  AND tc.table_schema = 'public';

-- 2. Encontrar tabelas que dependem de itpeds
SELECT
    tc.table_name AS tabela_filha,
    kcu.column_name AS coluna_filha,
    ccu.table_name AS tabela_pai,
    ccu.column_name AS coluna_pai
FROM
    information_schema.table_constraints AS tc
    JOIN information_schema.key_column_usage AS kcu
      ON tc.constraint_name = kcu.constraint_name
      AND tc.table_schema = kcu.table_schema
    JOIN information_schema.constraint_column_usage AS ccu
      ON ccu.constraint_name = tc.constraint_name
      AND ccu.table_schema = tc.table_schema
WHERE tc.constraint_type = 'FOREIGN KEY' 
  AND ccu.table_name = 'itpeds'
  AND tc.table_schema = 'public';
