-- ============================================================================
-- SCRIPT DE MANUTENÇÃO E LIMPEZA PRÉ-BACKUP - SISTEMA GALATEA
-- Versão otimizada pelo Projeto Galatea 2026
--
-- OTIMIZAÇÕES APLICADAS:
--   1. DELETEs consolidados em 1 passagem por tabela (era 15 passagens)
--      → de ~100M leituras/noite → ~7M leituras/noite em logins
--   2. VACUUM FULL cirúrgico apenas nas tabelas com DELETE massivo
--      → não trava as outras 237 tabelas desnecessariamente
--   3. ANALYZE após vacuum (planner atualizado para o dia seguinte)
-- ============================================================================

BEGIN;

-- ============================================================================
-- 1. LIMPEZA NA TABELA LOGINS
--    ANTES: 15 DELETE separados = 15 sequential scans em 6,8M linhas
--    DEPOIS: 1 DELETE com todas as condições = 1 sequential scan
-- ============================================================================

DELETE FROM logins
WHERE
    -- Retenção 10 dias
    (cdfuncao LIKE 'JOperacao: VerificaCoisasPresas%'                                          AND dhlogin  < current_date - 10)
    OR (cdfuncao LIKE 'JOperacao: ScreenSizeFull%'                                             AND dhlogin  < current_date - 10)
    OR (cdfuncao LIKE 'JShowMessage:- nao ha paginas%'                                         AND dhlogin  < current_date - 10)
    OR (cdfuncao LIKE 'JException:getCode=SELECT current_timestamp%'                           AND dhlogin  < current_date - 10)
    OR (cdfuncao LIKE 'JShowMessage:Aviso - vc nao pode ir para esta aba sem salvar%'          AND dhlogin  < current_date - 10)

    -- Retenção 30 dias
    OR (cdfuncao LIKE 'JOperacao: Update diaprods A atualiza%est% bloqueada!%'                 AND dhlogin  < current_date - 30)
    OR (cdfuncao LIKE 'JTroca EM%'                                                             AND dhlogin  < current_date - 30)
    OR (cdfuncao LIKE 'JOperacao: this order was proced%'                                      AND dhlogin  < current_date - 30)
    OR (cdfuncao LIKE 'JOperacao - %esperando%'                                                AND dhlogin  < current_date - 30)
    OR (cdfuncao LIKE '%A nota sera processada%'                                               AND dhupdate < current_date - 30)

    -- Retenção 60 dias
    OR (cdfuncao LIKE 'JOperacao: VerificaCoisasPresas%'                                       AND dhupdate < current_date - 60)
    OR (cdfuncao LIKE '%Aviso nao tem mais itens%'                                             AND dhupdate < current_date - 60)

    -- Retenção 90 dias
    OR (cdfuncao LIKE 'JShowMessage:Aviso nao tem mais itens%'                                 AND dhlogin  < current_date - 90)

    -- Retenção 180 dias
    OR (cdfuncao LIKE 'JOperacao: autoexec :-: Fechamento para%'                               AND dhlogin  < current_date - 180)

    -- Retenção 360-365 dias
    OR (cdfuncao LIKE 'JTroca Usuario - saida%'                                                AND dhlogin  < current_date - 365)
    OR (cdfuncao LIKE '%find-java.net.SocketException: Connection reset%'                      AND dhlogin  < current_date - 360)
    OR (cdfuncao LIKE '%JLogin inicial%'                                                       AND dhupdate < current_date - 365);


-- ============================================================================
-- 2. LIMPEZA NA TABELA WORKLOGS
--    Consolidado em 1 DELETE + 1 UPDATE
-- ============================================================================

DELETE FROM worklogs
WHERE
    (dstext LIKE 'Info - o tempo de calculo foi%'                                AND dhcriacao < current_date - 180)
    OR (dstext LIKE 'Info - o tempo de c%lculo foi%'                             AND dhcriacao < current_date - 360)
    OR (dstext LIKE 'Info - foi lembrado da observa%o de cr%dito Vendedor%'      AND dhcriacao < current_date - 360)
    OR (dstext LIKE 'Info - inicio query >%'                                     AND dhcriacao < current_date - 360)
    OR (dstext LIKE 'Info - fim query >%'                                        AND dhcriacao < current_date - 360)
    OR (dstext LIKE '%Info - transformado em pedid%'                             AND dhcriacao < current_date - 365)
    OR (dstext LIKE 'Aviso - atualizado quantidade site%'                        AND dhcriacao < current_date - 10)
    OR (dstext LIKE '%atualizado quantidade site%'                               AND dhcriacao < current_date - 30)
    OR (dstext LIKE '%atualiza%o ecotech%'                                       AND dhcriacao < current_date - 90);

-- UPDATE mantido separado (é DML diferente)
UPDATE worklogs
SET    cncli = 0
WHERE  cncli > 0
  AND  dstext   LIKE 'Info - separado/incluido%'
  AND  dhcriacao < current_date - 60;


-- ============================================================================
-- 3. LIMPEZA NA TABELA NFISCAISERRORS
--    Consolidado em 1 DELETE
-- ============================================================================

DELETE FROM nfiscaiserrors
WHERE
    (dstexto LIKE 'Falhou buscar cnped%'                                           AND dhcriacao < current_date - 30)
    OR (dstexto LIKE 'Aviso - entrei para ligar compra x nota fiscal%'             AND dhcriacao < current_date - 30)
    OR (dstexto LIKE 'ERRO - n%o achei item de pedido%'                            AND dhcriacao < current_date - 30)
    OR (trim(dstexto) LIKE 'Info - dados adicionais'                               AND dhcriacao < current_date - 30)
    OR (dstexto LIKE 'Aviso - a faturar%'                                          AND dhcriacao < current_date - 90);

COMMIT;

-- ============================================================================
-- VACUUM FULL cirúrgico — apenas nas 3 tabelas com DELETE massivo
-- Trava apenas essas tabelas, não o banco inteiro
-- Tempo estimado: muito menor do que vacuumdb -F -d comfitasdb (todas)
-- ============================================================================

VACUUM (FULL, ANALYZE, VERBOSE) logins;
VACUUM (FULL, ANALYZE, VERBOSE) worklogs;
VACUUM (FULL, ANALYZE, VERBOSE) nfiscaiserrors;

-- Para as demais 237 tabelas: plain VACUUM concorrente (sem lock)
-- Executar separado no shell:
--   vacuumdb -h 127.0.0.1 -p 5433 -z -j 4 -d comfitasdb
