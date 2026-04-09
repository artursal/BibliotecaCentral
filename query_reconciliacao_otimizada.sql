-- ============================================================================
-- QUERY ORIGINAL: Reconciliação de saldo de estoque
-- PROBLEMA: thor_getqtsaldoinicial chamada 2x por produto (sem cache se VOLATILE)
--           Se houver 3.000 produtos → 6.000 chamadas em vez de 3.000
-- ============================================================================

-- VERSÃO ORIGINAL (problemática):
/*
SELECT
    thor_acdiaprods(cdproduto, '10'),
    cdproduto, s1, qtlanca, s2
FROM (
    SELECT cdproduto, qtlanca,
        thor_getqtsaldoinicial(cdproduto, '2022-01-01'::date, '10'::char(2)) AS s1,
        thor_getqtsaldofinal(cdproduto, current_date, '10') AS s2
    FROM (
        SELECT cdproduto, sum(qtde * qtsinal) AS qtlanca
        FROM kardexs
        WHERE status = '10' AND tpestoque = '10' AND dtmov > '2022-01-01'
        GROUP BY cdproduto
    ) movimento
    WHERE
        -- ⚠ AQUI: chama thor_getqtsaldoinicial NOVAMENTE (2ª vez por produto)
        thor_getqtsaldoinicial(cdproduto, '2022-01-01'::date, '10'::char(2))
        + qtlanca
        <> thor_getqtsaldofinal(cdproduto, current_date, '10')
) diferenca;
*/

-- ============================================================================
-- VERSÃO OTIMIZADA: CTE materializa os resultados — cada função chamada 1x
-- ============================================================================
WITH movimento AS (
    -- Passo 1: agregar kardexs 1 única vez
    SELECT
        cdproduto,
        sum(qtde * qtsinal) AS qtlanca
    FROM kardexs
    WHERE status    = '10'
      AND tpestoque = '10'
      AND dtmov     > '2022-01-01'
    GROUP BY cdproduto
),
saldos AS (
    -- Passo 2: calcular saldos 1 única vez por produto
    SELECT
        m.cdproduto,
        m.qtlanca,
        thor_getqtsaldoinicial(m.cdproduto, '2022-01-01'::date, '10'::char(2)) AS s1,
        thor_getqtsaldofinal(m.cdproduto, current_date, '10')                  AS s2
    FROM movimento m
)
-- Passo 3: filtrar e exibir — s1 e s2 já calculados, sem rechamada
SELECT
    thor_acdiaprods(cdproduto, '10') AS acd,
    cdproduto,
    s1,
    qtlanca,
    s2,
    (s1 + qtlanca)  AS saldo_calculado,
    s2              AS saldo_final,
    (s1 + qtlanca) - s2 AS diferenca_qtde
FROM saldos
WHERE (s1 + qtlanca) <> s2
ORDER BY ABS((s1 + qtlanca) - s2) DESC;  -- maiores divergências primeiro

-- ============================================================================
-- DIAGNÓSTICO ADICIONAL: verificar volatilidade das funções
-- Se estiver VOLATILE e deveria ser STABLE → o planner não cacheará resultados
-- ============================================================================
SELECT
    proname                                          AS funcao,
    CASE provolatile
        WHEN 'v' THEN '⚠ VOLATILE  (recalcula sempre)'
        WHEN 's' THEN '✅ STABLE    (cache por transação)'
        WHEN 'i' THEN '✅ IMMUTABLE (cache permanente)'
    END                                              AS volatilidade,
    CASE proparallel
        WHEN 'u' THEN '⚠ PARALLEL UNSAFE'
        WHEN 's' THEN '✅ PARALLEL SAFE'
        WHEN 'r' THEN 'PARALLEL RESTRICTED'
    END                                              AS paralelismo
FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE n.nspname = 'public'
  AND proname IN (
    'thor_acdiaprods',
    'thor_getqtsaldoinicial',
    'thor_getqtsaldofinal'
  );
