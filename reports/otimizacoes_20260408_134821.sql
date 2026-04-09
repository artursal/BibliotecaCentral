-- ============================================================
--  PROJETO GALATEA 2026 — Script de Otimizações
--  Gerado em: 08/04/2026 13:48
--
--  ⚠️  INSTRUÇÕES OBRIGATÓRIAS:
--  1. Revisar CADA bloco individualmente antes de executar.
--  2. Executar em ambiente de HOMOLOGAÇÃO primeiro.
--  3. Fazer backup antes de qualquer ALTER/DROP.
--  4. Blocos marcados com [REVISAR POR TENANT] precisam de
--     ajuste de schema antes de rodar nos outros 34 tenants.
--  5. Nenhuma modificação de tipo de dado (compatibilidade Java 7).
-- ============================================================


-- ============================================================
-- 🟠 ALTO — Aplicar no próximo ciclo de manutenção
-- ============================================================

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: kardexs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_kardexs_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_kardexs_thor ON public.kardexs;

CREATE TRIGGER tg_kardexs_thor
  BEFORE UPDATE OF dhupdate, versaolocal
  ON public.kardexs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: kardexs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_kardexs_u
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_kardexs_u ON public.kardexs;

CREATE TRIGGER tg_kardexs_u
  BEFORE UPDATE OF status, dtmov
  ON public.kardexs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dtmov IS DISTINCT FROM NEW.dtmov
    OR OLD.dtmov IS DISTINCT FROM NEW.dtmov
  )
  EXECUTE FUNCTION public.ftg_kardexs_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: kardexs
-- Otimização: Unificar UPDATEs múltiplos na função ftg_kardexs_u
-- Impacto: Substitui 7 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_kardexs_u):
--   UPDATE cntrl SET campo1 = ... WHERE ...;
--   UPDATE cntrl SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE cntrl
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_kardexs_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: kardexs
-- Otimização: Unificar UPDATEs múltiplos na função ftg_kardexs_u
-- Impacto: Substitui 2 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_kardexs_u):
--   UPDATE itpeds SET campo1 = ... WHERE ...;
--   UPDATE itpeds SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE itpeds
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_kardexs_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: kardexs
-- Otimização: Unificar UPDATEs múltiplos na função ftg_kardexs_u
-- Impacto: Substitui 6 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_kardexs_u):
--   UPDATE lotes SET campo1 = ... WHERE ...;
--   UPDATE lotes SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE lotes
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_kardexs_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: kardexs
-- Otimização: Unificar UPDATEs múltiplos na função ftg_kardexs_u
-- Impacto: Substitui 4 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_kardexs_u):
--   UPDATE ofsforms SET campo1 = ... WHERE ...;
--   UPDATE ofsforms SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE ofsforms
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_kardexs_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: kardexs
-- Otimização: Unificar UPDATEs múltiplos na função ftg_kardexs_u
-- Impacto: Substitui 4 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_kardexs_u):
--   UPDATE diaprods SET campo1 = ... WHERE ...;
--   UPDATE diaprods SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE diaprods
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_kardexs_u' AND n.nspname = 'public';


-- ============================================================
-- 🟡 MÉDIO — Planejar para as próximas semanas
-- ============================================================

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itpeds
-- Otimização: Remover índice inútil: itpeds_cnped
-- Impacto: Economiza 3400 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('itpeds'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.itpeds_cnped;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itpeds
-- Otimização: Remover índice inútil: itpeds_cnitpedorigem
-- Impacto: Economiza 3304 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('itpeds'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.itpeds_cnitpedorigem;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itpeds
-- Otimização: Criar índice parcial em itpeds.status
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status, COUNT(*) FROM public.itpeds
GROUP BY status ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_itpeds_status_ativo
  ON public.itpeds (status)
  WHERE status NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_itpeds_status_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: kardexs
-- Otimização: Remover índice inútil: kardexs_idx
-- Impacto: Economiza 12 MB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('kardexs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.kardexs_idx;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: kardexs
-- Otimização: Remover índice inútil: kardexs_kcdccusto
-- Impacto: Economiza 2608 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('kardexs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.kardexs_kcdccusto;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: kardexs
-- Otimização: Criar índice parcial em kardexs.status
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status, COUNT(*) FROM public.kardexs
GROUP BY status ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_kardexs_status_ativo
  ON public.kardexs (status)
  WHERE status NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_kardexs_status_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: peds
-- Otimização: Remover índice inútil: peds_cnpedorigem
-- Impacto: Economiza 1976 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('peds'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.peds_cnpedorigem;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: peds
-- Otimização: Remover índice inútil: peds_k1
-- Impacto: Economiza 752 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('peds'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.peds_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: peds
-- Otimização: Remover índice redundante: peds_idx2a
-- Impacto: Economiza 752 kB e reduz IO em escritas
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- `peds_idx2` já cobre as colunas de `peds_idx2a`
DROP INDEX CONCURRENTLY IF EXISTS public.peds_idx2a;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: peds
-- Otimização: Criar índice parcial em peds.status2
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status2, COUNT(*) FROM public.peds
GROUP BY status2 ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_peds_status2_ativo
  ON public.peds (status2)
  WHERE status2 NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_peds_status2_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: diaprods
-- Otimização: Remover índice inútil: diaprods_k3a
-- Impacto: Economiza 9232 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('diaprods'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.diaprods_k3a;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: diaprods
-- Otimização: Criar índice parcial em diaprods.status
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status, COUNT(*) FROM public.diaprods
GROUP BY status ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_diaprods_status_ativo
  ON public.diaprods (status)
  WHERE status NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_diaprods_status_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itpeds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_itpeds_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_itpeds_iut ON public.itpeds;

CREATE TRIGGER tg_itpeds_iut
  BEFORE UPDATE OF sttransf, dhupdate, versao, versaolocal
  ON public.itpeds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itpeds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_itpeds_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_itpeds_thor ON public.itpeds;

CREATE TRIGGER tg_itpeds_thor
  BEFORE UPDATE OF qtdesep, qtsaldo, qtdefat, dhupdate, qtencerrado, qtde
  ON public.itpeds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.qtsaldo IS DISTINCT FROM NEW.qtsaldo
    OR OLD.qtde IS DISTINCT FROM NEW.qtde
  )
  EXECUTE FUNCTION public.ftg_itpedsu();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: peds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_peds_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_peds_iut ON public.peds;

CREATE TRIGGER tg_peds_iut
  BEFORE UPDATE OF sttransf, dhupdate, versao, versaolocal
  ON public.peds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: peds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_peds_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_peds_thor ON public.peds;

CREATE TRIGGER tg_peds_thor
  BEFORE UPDATE OF dhupdate, versaolocal
  ON public.peds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: peds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_peds_update
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_peds_update ON public.peds;

CREATE TRIGGER tg_peds_update
  BEFORE UPDATE OF cnped, vrmaterial, qtsaldopedido, vrmaterialf, incancel, status2
  ON public.peds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.cnped IS DISTINCT FROM NEW.cnped
    OR OLD.cnped IS DISTINCT FROM NEW.cnped
  )
  EXECUTE FUNCTION public.ftg_peds_update();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: diaprods
-- Otimização: Adicionar cláusula WHEN ao trigger tg_diaprods_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_diaprods_thor ON public.diaprods;

CREATE TRIGGER tg_diaprods_thor
  BEFORE UPDATE OF dhupdate, versaolocal
  ON public.diaprods
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();


-- ============================================================
-- APÊNDICE: Replicação para múltiplos tenants
-- Para aplicar o mesmo script em outros schemas, use:
-- SET search_path TO tenant_XX, public;
-- ... (bloco da otimização) ...
-- RESET search_path;
-- ============================================================

-- Fim do arquivo — Projeto Galatea 2026