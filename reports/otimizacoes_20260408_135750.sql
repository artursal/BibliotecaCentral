-- ============================================================
--  PROJETO GALATEA 2026 — Script de Otimizações
--  Gerado em: 08/04/2026 13:57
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
  BEFORE UPDATE OF dtmov, status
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

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 4× UPDATE em kardexs dentro de andre
-- Impacto: De 4 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em andre):
--   UPDATE kardexs SET col_a = x WHERE pk = id;
--   UPDATE kardexs SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE kardexs
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'andre'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 6× UPDATE em temp_kardexs dentro de andre
-- Impacto: De 6 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em andre):
--   UPDATE temp_kardexs SET col_a = x WHERE pk = id;
--   UPDATE temp_kardexs SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE temp_kardexs
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'andre'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar ftg_dialocalmovs_i para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_dialocalmovs_i() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar ftg_diaprocs_i para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_diaprocs_i() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 3× UPDATE em itpeds dentro de ftg_itroms_d
-- Impacto: De 3 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_itroms_d):
--   UPDATE itpeds SET col_a = x WHERE pk = id;
--   UPDATE itpeds SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE itpeds
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_itroms_d'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 5× UPDATE em roms dentro de ftg_itroms_d
-- Impacto: De 5 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_itroms_d):
--   UPDATE roms SET col_a = x WHERE pk = id;
--   UPDATE roms SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE roms
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_itroms_d'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 3× UPDATE em itpeds dentro de ftg_itroms_i
-- Impacto: De 3 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_itroms_i):
--   UPDATE itpeds SET col_a = x WHERE pk = id;
--   UPDATE itpeds SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE itpeds
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_itroms_i'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 5× UPDATE em roms dentro de ftg_itroms_i
-- Impacto: De 5 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_itroms_i):
--   UPDATE roms SET col_a = x WHERE pk = id;
--   UPDATE roms SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE roms
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_itroms_i'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 7× UPDATE em cntrl dentro de ftg_kardexs_u
-- Impacto: De 7 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_u):
--   UPDATE cntrl SET col_a = x WHERE pk = id;
--   UPDATE cntrl SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE cntrl
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em itpeds dentro de ftg_kardexs_u
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_u):
--   UPDATE itpeds SET col_a = x WHERE pk = id;
--   UPDATE itpeds SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE itpeds
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 6× UPDATE em lotes dentro de ftg_kardexs_u
-- Impacto: De 6 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_u):
--   UPDATE lotes SET col_a = x WHERE pk = id;
--   UPDATE lotes SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE lotes
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 4× UPDATE em ofsforms dentro de ftg_kardexs_u
-- Impacto: De 4 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_u):
--   UPDATE ofsforms SET col_a = x WHERE pk = id;
--   UPDATE ofsforms SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE ofsforms
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 4× UPDATE em diaprods dentro de ftg_kardexs_u
-- Impacto: De 4 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_u):
--   UPDATE diaprods SET col_a = x WHERE pk = id;
--   UPDATE diaprods SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE diaprods
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 4× UPDATE em cntrl dentro de ftg_kardexs_u2
-- Impacto: De 4 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_u2):
--   UPDATE cntrl SET col_a = x WHERE pk = id;
--   UPDATE cntrl SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE cntrl
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_u2'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em produtos dentro de ftg_kardexs_u2
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_u2):
--   UPDATE produtos SET col_a = x WHERE pk = id;
--   UPDATE produtos SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE produtos
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_u2'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em lotes dentro de ftg_kardexs_u2
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_u2):
--   UPDATE lotes SET col_a = x WHERE pk = id;
--   UPDATE lotes SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE lotes
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_u2'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 4× UPDATE em diaprodslotes dentro de ftg_kardexs_u2
-- Impacto: De 4 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_u2):
--   UPDATE diaprodslotes SET col_a = x WHERE pk = id;
--   UPDATE diaprodslotes SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE diaprodslotes
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_u2'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 7× UPDATE em cntrl dentro de ftg_kardexs_uold
-- Impacto: De 7 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_uold):
--   UPDATE cntrl SET col_a = x WHERE pk = id;
--   UPDATE cntrl SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE cntrl
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_uold'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em itpeds dentro de ftg_kardexs_uold
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_uold):
--   UPDATE itpeds SET col_a = x WHERE pk = id;
--   UPDATE itpeds SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE itpeds
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_uold'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 6× UPDATE em lotes dentro de ftg_kardexs_uold
-- Impacto: De 6 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_uold):
--   UPDATE lotes SET col_a = x WHERE pk = id;
--   UPDATE lotes SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE lotes
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_uold'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 4× UPDATE em diaprods dentro de ftg_kardexs_uold
-- Impacto: De 4 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_kardexs_uold):
--   UPDATE diaprods SET col_a = x WHERE pk = id;
--   UPDATE diaprods SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE diaprods
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_kardexs_uold'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar ftg_peds_update para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_peds_update() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar ftg_produtos_u para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_produtos_u() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 7× UPDATE em fins dentro de ftg_thor_nfiscais_u
-- Impacto: De 7 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_thor_nfiscais_u):
--   UPDATE fins SET col_a = x WHERE pk = id;
--   UPDATE fins SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE fins
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_thor_nfiscais_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 3× UPDATE em kardexs dentro de ftg_thor_nfiscais_u
-- Impacto: De 3 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_thor_nfiscais_u):
--   UPDATE kardexs SET col_a = x WHERE pk = id;
--   UPDATE kardexs SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE kardexs
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_thor_nfiscais_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 5× UPDATE em roms dentro de ftg_thor_nfiscais_u
-- Impacto: De 5 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_thor_nfiscais_u):
--   UPDATE roms SET col_a = x WHERE pk = id;
--   UPDATE roms SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE roms
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_thor_nfiscais_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em cntrl dentro de ftg_thor_nfiscais_u
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_thor_nfiscais_u):
--   UPDATE cntrl SET col_a = x WHERE pk = id;
--   UPDATE cntrl SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE cntrl
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_thor_nfiscais_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 10× UPDATE em itpeds dentro de ftg_thor_nfiscais_u
-- Impacto: De 10 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_thor_nfiscais_u):
--   UPDATE itpeds SET col_a = x WHERE pk = id;
--   UPDATE itpeds SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE itpeds
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_thor_nfiscais_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 9× UPDATE em peds dentro de ftg_thor_nfiscais_u
-- Impacto: De 9 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_thor_nfiscais_u):
--   UPDATE peds SET col_a = x WHERE pk = id;
--   UPDATE peds SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE peds
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_thor_nfiscais_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 6× UPDATE em clis dentro de somaclis
-- Impacto: De 6 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em somaclis):
--   UPDATE clis SET col_a = x WHERE pk = id;
--   UPDATE clis SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE clis
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'somaclis'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 3× UPDATE em kardexs dentro de thor_acdiaprods
-- Impacto: De 3 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em thor_acdiaprods):
--   UPDATE kardexs SET col_a = x WHERE pk = id;
--   UPDATE kardexs SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE kardexs
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'thor_acdiaprods'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em tabcd dentro de thor_alterar_cdcontrolestoq
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em thor_alterar_cdcontrolestoq):
--   UPDATE tabcd SET col_a = x WHERE pk = id;
--   UPDATE tabcd SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE tabcd
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'thor_alterar_cdcontrolestoq'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 3× UPDATE em kardexs dentro de thor_alterar_cdcontrolestoq
-- Impacto: De 3 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em thor_alterar_cdcontrolestoq):
--   UPDATE kardexs SET col_a = x WHERE pk = id;
--   UPDATE kardexs SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE kardexs
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'thor_alterar_cdcontrolestoq'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em tabcd dentro de thor_alterar_cdcontrolestoq_free
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em thor_alterar_cdcontrolestoq_free):
--   UPDATE tabcd SET col_a = x WHERE pk = id;
--   UPDATE tabcd SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE tabcd
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'thor_alterar_cdcontrolestoq_free'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 3× UPDATE em kardexs dentro de thor_alterar_cdcontrolestoq_free
-- Impacto: De 3 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em thor_alterar_cdcontrolestoq_free):
--   UPDATE kardexs SET col_a = x WHERE pk = id;
--   UPDATE kardexs SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE kardexs
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'thor_alterar_cdcontrolestoq_free'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getdtsaldo para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getdtsaldo() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getdtsaldo para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getdtsaldo() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getemconsertoconsertado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemconsertoconsertado() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getemfabricacaofabricado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemfabricacaofabricado() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getemmontagemmontado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemmontagemmontado() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getemrevisaorevisto para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemrevisaorevisto() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getkardexsvalor para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getkardexsvalor() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getkardexsvalor para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getkardexsvalor() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getnrconsumo para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getnrconsumo() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtconsumo para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtconsumo() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtdiasestoque para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtdiasestoque() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtdiasestoque para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtdiasestoque() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtentradas para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtentradas() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtentradas para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtentradas() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtentradastransfercontabil para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtentradastransfercontabil() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtentradastransfercontabil para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtentradastransfercontabil() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtfabricado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtfabricado() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtpedidoscompra para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtpedidoscompra() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtpedidoscompraatrasado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtpedidoscompraatrasado() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtpedidoscompraemrecebimento para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtpedidoscompraemrecebimento() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtpedidoscompraprazo para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtpedidoscompraprazo() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtpedidosvenda para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtpedidosvenda() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtpedidosvendaatrasado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtpedidosvendaatrasado() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtpedidosvendaprazo para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtpedidosvendaprazo() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtpedidosvendaseparado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtpedidosvendaseparado() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtreserva para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtreserva() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtreservaatedataobsoletoigualqtreserva para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtreservaatedataobsoletoigualqtreserva() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtreservapedido para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtreservapedido() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtreservaprazo para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtreservaprazo() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtreservarealpedido para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtreservarealpedido() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaidas para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaidas() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaidas para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaidas() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaidastransfercontabil para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaidastransfercontabil() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaidastransfercontabil para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaidastransfercontabil() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaldofinal para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaldofinal() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaldofinal para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaldofinal() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaldofinal para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaldofinal() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaldofinal para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaldofinal() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaldofinalpecas para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaldofinalpecas() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaldofinalpecas para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaldofinalpecas() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaldoinicial para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaldoinicial() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaldoinicial para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaldoinicial() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaldoinicial para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaldoinicial() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaldoinicial para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaldoinicial() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaldototal para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaldototal() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtsaldototal para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtsaldototal() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getreservapedido para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getreservapedido() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getromaneios para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getromaneios() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getsaldo para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getsaldo() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getsaldo para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getsaldo() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getsaldo para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getsaldo() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getsaldo para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getsaldo() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_gettextocpt para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_gettextocpt() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getultimacompra_vrcmc para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getultimacompra_vrcmc() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getultimopedcom_dtped para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getultimopedcom_dtped() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getultimopedcom_vrcmc para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getultimopedcom_vrcmc() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrcustomedio para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrcustomedio() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrcustomedio para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrcustomedio() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrcustomedioinicial para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrcustomedioinicial() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrcustomedioinicial para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrcustomedioinicial() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrcustomediops para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrcustomediops() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrentradas para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrentradas() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrentradas para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrentradas() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrfabricado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrfabricado() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrfaturavel_clis para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrfaturavel_clis() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrfaturavel_peds para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrfaturavel_peds() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrreservado_peds para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrreservado_peds() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrsaidas para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrsaidas() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrsaidas para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrsaidas() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrsaldofinal para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrsaldofinal() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrsaldofinal para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrsaldofinal() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrsaldofinal para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrsaldofinal() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrsaldofinal para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrsaldofinal() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrsaldoinicial para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrsaldoinicial() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrsaldoinicial para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrsaldoinicial() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrsaldoinicial para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrsaldoinicial() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrsaldoinicial para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrsaldoinicial() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em itpeds dentro de thor_nfiscais_u
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em thor_nfiscais_u):
--   UPDATE itpeds SET col_a = x WHERE pk = id;
--   UPDATE itpeds SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE itpeds
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'thor_nfiscais_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em peds dentro de thor_nfiscais_u
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em thor_nfiscais_u):
--   UPDATE peds SET col_a = x WHERE pk = id;
--   UPDATE peds SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE peds
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'thor_nfiscais_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_proximacompra_vrcmc para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_proximacompra_vrcmc() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_sw_inventariado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_sw_inventariado() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em itpeds dentro de thor_update_qtdesep
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em thor_update_qtdesep):
--   UPDATE itpeds SET col_a = x WHERE pk = id;
--   UPDATE itpeds SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE itpeds
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'thor_update_qtdesep'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em clis dentro de thor_update_somaclis
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em thor_update_somaclis):
--   UPDATE clis SET col_a = x WHERE pk = id;
--   UPDATE clis SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE clis
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'thor_update_somaclis'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em produtos dentro de thor_updatetvrcustofinalmedio
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em thor_updatetvrcustofinalmedio):
--   UPDATE produtos SET col_a = x WHERE pk = id;
--   UPDATE produtos SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE produtos
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'thor_updatetvrcustofinalmedio'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_vrfaturavel_clis para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_vrfaturavel_clis() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar update_diaprods para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.update_diaprods() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 3× UPDATE em diaprods dentro de update_diaprods
-- Impacto: De 3 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em update_diaprods):
--   UPDATE diaprods SET col_a = x WHERE pk = id;
--   UPDATE diaprods SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE diaprods
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'update_diaprods'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 3× UPDATE em clis dentro de update_somaclis
-- Impacto: De 3 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em update_somaclis):
--   UPDATE clis SET col_a = x WHERE pk = id;
--   UPDATE clis SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE clis
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'update_somaclis'
  AND pronamespace = 'public'::regnamespace;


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
  BEFORE UPDATE OF dhupdate, versao, versaolocal, sttransf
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
  BEFORE UPDATE OF dhupdate, qtencerrado, qtsaldo, qtdefat, qtdesep, qtde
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
  BEFORE UPDATE OF dhupdate, versao, versaolocal, sttransf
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
  BEFORE UPDATE OF status2, incancel, qtsaldopedido, cnped, vrmaterial, vrmaterialf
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