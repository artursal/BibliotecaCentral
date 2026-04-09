-- 1. Contagem total de pedidos e itens candidatos
SELECT 
    COUNT(*) as total_peds_candidatos,
    MIN(dtpedido) as mais_antigo,
    MAX(dtpedido) as mais_recente_do_corte
FROM public.peds 
WHERE cnped < 0 
  AND dtpedido < (CURRENT_DATE - INTERVAL '360 days');

SELECT 
    COUNT(*) as total_itpeds_candidatos
FROM public.itpeds i
JOIN public.peds p ON i.cnped = p.cnped
WHERE p.cnped < 0 
  AND p.dtpedido < (CURRENT_DATE - INTERVAL '360 days');

-- 2. Verificar dependentes sem FK (pesquisa por nome de coluna)
SELECT 
    t.table_name, 
    c.column_name 
FROM 
    information_schema.columns c
JOIN 
    information_schema.tables t ON c.table_name = t.table_name
WHERE 
    (c.column_name = 'cnped' OR c.column_name = 'cdpedido')
    AND t.table_schema = 'public'
    AND t.table_name NOT IN ('peds', 'itpeds', 'pedsvens', 'caracitpeds', 'comsxvens', 'coringaforms', 'coringaprocess');
