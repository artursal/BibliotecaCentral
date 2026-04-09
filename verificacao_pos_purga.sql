-- 1. Verificacao de Limpeza
SELECT 'Pedidos Candidatos Restantes: ' || COUNT(*) FROM peds WHERE cnped < 0 AND dtpedido < (CURRENT_DATE - INTERVAL '360 days');
SELECT 'Itens Candidatos Restantes: ' || COUNT(*) FROM itpeds WHERE cnped < 0;

-- 2. Manutencao
vacuum analyze public.peds;
vacuum analyze public.itpeds;
vacuum analyze public.worklogs;
vacuum analyze public.pedslogs;
