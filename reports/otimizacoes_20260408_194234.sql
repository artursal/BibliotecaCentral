-- ============================================================
--  PROJETO GALATEA 2026 — Script de Otimizações
--  Gerado em: 08/04/2026 19:42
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
-- 🔴 CRÍTICO — Aplicar com urgência
-- ============================================================

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lprecostemps
-- Otimização: VACUUM ANALYZE imediato (fora do horário de pico)
-- Impacto: Libera espaço físico e atualiza estatísticas do planner
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Executar fora do horário de pico, por um DBA
VACUUM (ANALYZE, VERBOSE) public.lprecostemps;

-- Verificar resultado:
SELECT relname, n_dead_tup, last_vacuum
FROM pg_stat_user_tables WHERE relname = 'lprecostemps';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lprecostemps
-- Otimização: Ajustar autovacuum_vacuum_scale_factor para esta tabela
-- Impacto: AUTOVACUUM dispara mais cedo, evitando acúmulo de dead tuples
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Reduzir o limiar de 20% (padrão) para 5%
ALTER TABLE public.lprecostemps
  SET (autovacuum_vacuum_scale_factor = 0.05,
       autovacuum_analyze_scale_factor = 0.02,
       autovacuum_vacuum_cost_delay = 2);

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: sysfile
-- Otimização: VACUUM ANALYZE imediato (fora do horário de pico)
-- Impacto: Libera espaço físico e atualiza estatísticas do planner
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Executar fora do horário de pico, por um DBA
VACUUM (ANALYZE, VERBOSE) public.sysfile;

-- Verificar resultado:
SELECT relname, n_dead_tup, last_vacuum
FROM pg_stat_user_tables WHERE relname = 'sysfile';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: sysfile
-- Otimização: Ajustar autovacuum_vacuum_scale_factor para esta tabela
-- Impacto: AUTOVACUUM dispara mais cedo, evitando acúmulo de dead tuples
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Reduzir o limiar de 20% (padrão) para 5%
ALTER TABLE public.sysfile
  SET (autovacuum_vacuum_scale_factor = 0.05,
       autovacuum_analyze_scale_factor = 0.02,
       autovacuum_vacuum_cost_delay = 2);

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: logins
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.logins;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.logins WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: worklogs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.worklogs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.worklogs WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: worklogs
-- Otimização: Revisar e remover índices desnecessários para aumentar HOT updates
-- Impacto: Reduz WAL e I/O por UPDATE; melhora throughput de escrita
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Ver índices desta tabela com idx_scan = 0:
SELECT indexrelname, idx_scan, pg_size_pretty(pg_relation_size(indexrelid))
FROM pg_stat_user_indexes
WHERE relname = 'worklogs'
  AND schemaname = 'public'
ORDER BY idx_scan ASC;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: clislog
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.clislog;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.clislog WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: clislog
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.clislog_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.clislog;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: outrosxmls
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.outrosxmls;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.outrosxmls WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: docums
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.docums;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.docums WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitnotam
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfitnotam;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfitnotam WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitnotam
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.zdfitnotam_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.zdfitnotam;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotam
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfnotam;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfnotam WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotam
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.zdfnotam_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.zdfnotam;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: icmstipislog
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.icmstipislog;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.icmstipislog WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfatend
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfatend;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfatend WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitatend
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfitatend;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfitatend WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfduplic
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfduplic;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfduplic WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitem
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfitem;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfitem WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfpedido
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfpedido;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfpedido WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfpedido
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.zdfpedido_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.zdfpedido;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfrls
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfrls;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfrls WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfls
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfls;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfls WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcptnotam
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfcptnotam;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfcptnotam WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfapnotam
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfapnotam;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfapnotam WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdferrnotar
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdferrnotar;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdferrnotar WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitpec
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfitpec;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfitpec WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcptitnot
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfcptitnot;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfcptitnot WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lotesmovs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.lotesmovs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.lotesmovs WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobsvenda
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfobsvenda;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfobsvenda WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdforpag
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdforpag;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdforpag WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdforpag
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.zdforpag_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.zdforpag;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: matsaldo
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.matsaldo;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.matsaldo WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcliente
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfcliente;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfcliente WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcliente
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.zdfcliente_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.zdfcliente;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lprecos
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.lprecos;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.lprecos WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lprecos
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.lprecos_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.lprecos;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dwpfaturamento
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.dwpfaturamento;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.dwpfaturamento WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcptitpec
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfcptitpec;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfcptitpec WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tipislog
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.tipislog;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.tipislog WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfpedcom
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfpedcom;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfpedcom WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobsitem
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfobsitem;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfobsitem WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobsorp
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfobsorp;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfobsorp WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracprods
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.caracprods;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.caracprods WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfrlen
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfrlen;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfrlen WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdflen
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdflen;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdflen WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfmaterial
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfmaterial;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfmaterial WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfmaterial
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.zdfmaterial_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.zdfmaterial;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: romsvens
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.romsvens;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.romsvens WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofshist
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.ofshist;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.ofshist WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cidades
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cidades;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cidades WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: produtoslog
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.produtoslog;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.produtoslog WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: produtoslog
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.produtoslog_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.produtoslog;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobsdupl
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfobsdupl;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfobsdupl WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscaisctes
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.nfiscaisctes;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.nfiscaisctes WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobscom
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfobscom;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfobscom WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdftransp
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdftransp;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdftransp WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tabcdlog
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.tabcdlog;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.tabcdlog WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dwpestoque
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.dwpestoque;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.dwpestoque WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfequivale
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfequivale;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfequivale WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: equivaleclientes
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.equivaleclientes;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.equivaleclientes WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfndebito
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfndebito;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfndebito WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcptcli
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfcptcli;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfcptcli WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: invents
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.invents;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.invents WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: invents
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.invents_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.invents;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: icms
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.icms;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.icms WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tabservs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.tabservs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.tabservs WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: similares
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.similares;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.similares WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: produtossvalores
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.produtossvalores;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.produtossvalores WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: forms
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.forms;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.forms WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.dialocalmovs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.dialocalmovs WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcntrl
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfcntrl;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfcntrl WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: sysmenunew
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.sysmenunew;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.sysmenunew WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_campos
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.tela_campos;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.tela_campos WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: process
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.process;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.process WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsforms
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.ofsforms;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.ofsforms WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: alternativas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.alternativas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.alternativas WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_permissions
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.tela_permissions;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.tela_permissions WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaforms
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.coringaforms;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.coringaforms WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: rsproduct
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.rsproduct;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.rsproduct WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: rsproduct
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.rsproduct_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.rsproduct;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfsyslocal
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfsyslocal;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfsyslocal WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdftabelas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdftabelas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdftabelas WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfprepec
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfprepec;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfprepec WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobscli
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfobscli;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfobscli WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lprecostemps
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.lprecostemps;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.lprecostemps WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lprecostemps
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.lprecostemps_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.lprecostemps;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maquinasfinstx
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.maquinasfinstx;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.maquinasfinstx WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcdpag
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfcdpag;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfcdpag WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: telas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.telas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.telas WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cdpagsvens
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cdpagsvens;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cdpagsvens WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: motivoprods
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.motivoprods;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.motivoprods WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitnotamxxx
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfitnotamxxx;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfitnotamxxx WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitnotamxxx
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.zdfitnotamxxx_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.zdfitnotamxxx;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfsysfile3
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfsysfile3;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfsysfile3 WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsprocess
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.ofsprocess;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.ofsprocess WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsprocess
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.ofsprocess_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.ofsprocess;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfkardex
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfkardex;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfkardex WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ctas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.ctas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.ctas WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotamxxx
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfnotamxxx;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfnotamxxx WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotamxxx
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.zdfnotamxxx_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.zdfnotamxxx;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfhistcb
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfhistcb;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfhistcb WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: locais
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.locais;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.locais WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfvendedor
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfvendedor;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfvendedor WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais2
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.nfiscais2;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.nfiscais2 WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais2
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.nfiscais2_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.nfiscais2;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cores
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cores;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cores WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tbcddocums
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.tbcddocums;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.tbcddocums WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: paises
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.paises;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.paises WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotar
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfnotar;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfnotar WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotar
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.zdfnotar_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.zdfnotar;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdficms
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdficms;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdficms WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lins
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.lins;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.lins WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: elecustos
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.elecustos;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.elecustos WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitnotar
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfitnotar;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfitnotar WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfsysfile
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfsysfile;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfsysfile WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfsysfile
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.zdfsysfile_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.zdfsysfile;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cdpags
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cdpags;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cdpags WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaprocess
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.coringaprocess;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.coringaprocess WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaprocess
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.coringaprocess_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.coringaprocess;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: carts
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.carts;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.carts WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: carts
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.carts_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.carts;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maquinas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.maquinas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.maquinas WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dwpsimplesfaturamento
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.dwpsimplesfaturamento;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.dwpsimplesfaturamento WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cxcaixas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cxcaixas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cxcaixas WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maqs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.maqs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.maqs WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: setors
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.setors;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.setors WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: opers
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.opers;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.opers WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: operafinalidades
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.operafinalidades;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.operafinalidades WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fams
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.fams;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.fams WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: regs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.regs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.regs WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maquinasfins
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.maquinasfins;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.maquinasfins WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfsysfilel
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfsysfilel;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfsysfilel WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: bancosdados
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.bancosdados;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.bancosdados WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracofsprocess
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.caracofsprocess;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.caracofsprocess WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracitpeds
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.caracitpeds;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.caracitpeds WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: productchannels
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.productchannels;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.productchannels WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cartsxcdpags
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cartsxcdpags;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cartsxcdpags WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tipoprodutos
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.tipoprodutos;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.tipoprodutos WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracmodel
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.caracmodel;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.caracmodel WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: mercs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.mercs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.mercs WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maqcalcs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.maqcalcs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.maqcalcs WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maqcalcs
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.maqcalcs_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.maqcalcs;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cidadesnicks
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cidadesnicks;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cidadesnicks WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfzagf01
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfzagf01;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfzagf01 WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscaisvols
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.nfiscaisvols;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.nfiscaisvols WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: pessoas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.pessoas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.pessoas WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: sysfile
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.sysfile;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.sysfile WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: semanas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.semanas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.semanas WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: metas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.metas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.metas WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: alembic_version
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.alembic_version;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.alembic_version WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dftabvenre
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.dftabvenre;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.dftabvenre WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cpadroes
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cpadroes;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cpadroes WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cpadroes
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.cpadroes_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.cpadroes;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfrastro
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdfrastro;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdfrastro WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: pess
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.pess;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.pess WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dwppedido
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.dwppedido;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.dwppedido WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: productchannelsimages
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.productchannelsimages;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.productchannelsimages WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dis
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.dis;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.dis WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsprocesshists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.ofsprocesshists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.ofsprocesshists WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsprocesshists
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.ofsprocesshists_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.ofsprocesshists;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: obras
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.obras;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.obras WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: aponts
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.aponts;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.aponts WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: memorias
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.memorias;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.memorias WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: memorias
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.memorias_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.memorias;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: processhists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.processhists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.processhists WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: funcoes
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.funcoes;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.funcoes WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: scits
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.scits;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.scits WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: docs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.docs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.docs WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: conscreds
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.conscreds;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.conscreds WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: infoncm
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.infoncm;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.infoncm WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: columnsorder
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.columnsorder;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.columnsorder WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: scitpeds
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.scitpeds;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.scitpeds WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: diaprodsall
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.diaprodsall;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.diaprodsall WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: diaprodsall
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.diaprodsall_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.diaprodsall;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: acmaxacum
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.acmaxacum;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.acmaxacum WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdflote
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdflote;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdflote WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itreps
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.itreps;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.itreps WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: comsxvens
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.comsxvens;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.comsxvens WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: formssimilaresclis
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.formssimilaresclis;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.formssimilaresclis WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: localmovs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.localmovs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.localmovs WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscaisregs5x
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.nfiscaisregs5x;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.nfiscaisregs5x WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: precos
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.precos;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.precos WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaprocesshists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.coringaprocesshists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.coringaprocesshists WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaprocesshists
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.coringaprocesshists_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.coringaprocesshists;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cardsvens
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cardsvens;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cardsvens WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cargassetorsdetalhesworks
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cargassetorsdetalhesworks;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cargassetorsdetalhesworks WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: perfis
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.perfis;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.perfis WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cargassetors
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cargassetors;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cargassetors WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cargasetorsdetalhes
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cargasetorsdetalhes;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cargasetorsdetalhes WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsformshists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.ofsformshists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.ofsformshists WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: funpers
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.funpers;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.funpers WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cargassetorsdetalhes
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cargassetorsdetalhes;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cargassetorsdetalhes WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracprocess
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.caracprocess;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.caracprocess WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaformslog
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.coringaformslog;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.coringaformslog WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cargassetorsworks
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cargassetorsworks;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cargassetorsworks WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: calendariossetors
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.calendariossetors;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.calendariossetors WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaformshists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.coringaformshists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.coringaformshists WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: calendarios
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.calendarios;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.calendarios WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: pedsvens
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.pedsvens;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.pedsvens WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: xcnlote
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.xcnlote;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.xcnlote WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nmces
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.nmces;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.nmces WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscaishoje
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.nfiscaishoje;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.nfiscaishoje WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscaishoje
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.nfiscaishoje_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.nfiscaishoje;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: formshists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.formshists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.formshists WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: empresasdb
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.empresasdb;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.empresasdb WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracprodshists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.caracprodshists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.caracprodshists WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cnae
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cnae;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cnae WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: marcs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.marcs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.marcs WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: bandeiras
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.bandeiras;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.bandeiras WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tamanhos
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.tamanhos;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.tamanhos WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ccustos
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.ccustos;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.ccustos WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: comislinhasrepres
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.comislinhasrepres;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.comislinhasrepres WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: formssimilaresworks
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.formssimilaresworks;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.formssimilaresworks WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: formssimilares
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.formssimilares;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.formssimilares WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaprocesslog
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.coringaprocesslog;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.coringaprocesslog WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: uspers
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.uspers;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.uspers WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: users
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.users;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.users WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: msysconf
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.msysconf;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.msysconf WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: junf10
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.junf10;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.junf10 WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: inventslog
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.inventslog;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.inventslog WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: inventslog
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.inventslog_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.inventslog;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracofsprocesshists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.caracofsprocesshists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.caracofsprocesshists WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracprocesshists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.caracprocesshists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.caracprocesshists WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: formssimilaresclishists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.formssimilaresclishists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.formssimilaresclishists WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracmodelhists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.caracmodelhists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.caracmodelhists WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: calendariosmaquinas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.calendariosmaquinas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.calendariosmaquinas WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cofins
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cofins;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cofins WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: formssimilareshists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.formssimilareshists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.formssimilareshists WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: uclog
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.uclog;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.uclog WHERE <coluna_filtro> = <valor>;


-- ============================================================
-- 🟠 ALTO — Aplicar no próximo ciclo de manutenção
-- ============================================================

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: carts
-- Otimização: Ajustar autovacuum_vacuum_scale_factor
-- Impacto: AUTOVACUUM mais agressivo; reduz bloat gradualmente
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER TABLE public.carts
  SET (autovacuum_vacuum_scale_factor = 0.05,
       autovacuum_analyze_scale_factor = 0.02);

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: roms
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.roms_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.roms;
-- (Não aplicar sem validação com o código Java)

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cntrl
-- Otimização: Revisar e remover índices desnecessários para aumentar HOT updates
-- Impacto: Reduz WAL e I/O por UPDATE; melhora throughput de escrita
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Ver índices desta tabela com idx_scan = 0:
SELECT indexrelname, idx_scan, pg_size_pretty(pg_relation_size(indexrelid))
FROM pg_stat_user_indexes
WHERE relname = 'cntrl'
  AND schemaname = 'public'
ORDER BY idx_scan ASC;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fins
-- Otimização: Remover índice inútil: fins_k_cncxtrans_saida
-- Impacto: Economiza 2248 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('fins'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fins_k_cncxtrans_saida;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fins
-- Otimização: Remover índice inútil: fins_dtven
-- Impacto: Economiza 1928 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('fins'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fins_dtven;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fins
-- Otimização: Remover índice inútil: fins_dtemi
-- Impacto: Economiza 1848 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('fins'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fins_dtemi;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fins
-- Otimização: Remover índice inútil: fins_idx4
-- Impacto: Economiza 1728 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('fins'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fins_idx4;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fins
-- Otimização: Remover índice inútil: fins_k_nrcorp
-- Impacto: Economiza 1728 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('fins'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fins_k_nrcorp;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fins
-- Otimização: Criar índice parcial em fins.status
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status, COUNT(*) FROM public.fins
GROUP BY status ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_fins_status_ativo
  ON public.fins (status)
  WHERE status NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_fins_status_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Remover índice inútil: nfiscais_k2
-- Impacto: Economiza 3104 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('nfiscais'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.nfiscais_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Remover índice inútil: nfiscais_k1
-- Impacto: Economiza 2232 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('nfiscais'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.nfiscais_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Remover índice inútil: fki_dwnfiscais_finalidades_fk
-- Impacto: Economiza 720 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('nfiscais'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_dwnfiscais_finalidades_fk;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Remover índice inútil: nfiscais_k_xcomp
-- Impacto: Economiza 720 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('nfiscais'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.nfiscais_k_xcomp;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Remover índice inútil: nfiscais_k_xped
-- Impacto: Economiza 704 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('nfiscais'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.nfiscais_k_xped;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Criar índice parcial em nfiscais.status
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status, COUNT(*) FROM public.nfiscais
GROUP BY status ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_nfiscais_status_ativo
  ON public.nfiscais (status)
  WHERE status NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_nfiscais_status_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: docums
-- Otimização: Remover índice inútil: docums_k5_cdproduto
-- Impacto: Economiza 40 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('docums'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.docums_k5_cdproduto;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: docums
-- Otimização: Remover índice inútil: docums_k3_cnos
-- Impacto: Economiza 32 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('docums'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.docums_k3_cnos;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: docums
-- Otimização: Remover índice inútil: docums_k1_cncli
-- Impacto: Economiza 32 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('docums'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.docums_k1_cncli;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfatend
-- Otimização: Remover índice inútil: zdfatend_k3
-- Impacto: Economiza 5280 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfatend'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfatend_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfatend
-- Otimização: Remover índice inútil: zdfatend_k4
-- Impacto: Economiza 4136 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfatend'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfatend_k4;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfatend
-- Otimização: Remover índice inútil: zdfatend_k10
-- Impacto: Economiza 4040 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfatend'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfatend_k10;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfatend
-- Otimização: Remover índice inútil: zdfatend_k2
-- Impacto: Economiza 4040 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfatend'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfatend_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfatend
-- Otimização: Remover índice inútil: zdfatend_k5
-- Impacto: Economiza 3208 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfatend'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfatend_k5;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfatend
-- Otimização: Remover índice inútil: zdfatend_k7
-- Impacto: Economiza 3192 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfatend'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfatend_k7;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfatend
-- Otimização: Remover índice inútil: zdfatend_k1
-- Impacto: Economiza 2288 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfatend'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfatend_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfatend
-- Otimização: Criar índice parcial em zdfatend.status
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status, COUNT(*) FROM public.zdfatend
GROUP BY status ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_zdfatend_status_ativo
  ON public.zdfatend (status)
  WHERE status NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_zdfatend_status_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lotes
-- Otimização: Remover índice inútil: lotes_k2h
-- Impacto: Economiza 5720 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('lotes'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.lotes_k2h;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lotes
-- Otimização: Remover índice inútil: lotes_k_cdlote_cdproduto
-- Impacto: Economiza 2792 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('lotes'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.lotes_k_cdlote_cdproduto;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lotes
-- Otimização: Remover índice inútil: lotes_k3recnum
-- Impacto: Economiza 1336 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('lotes'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.lotes_k3recnum;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lotes
-- Otimização: Remover índice inútil: lotes_k1
-- Impacto: Economiza 576 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('lotes'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.lotes_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lotes
-- Otimização: Remover índice inútil: lotes_k_cdlocal
-- Impacto: Economiza 568 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('lotes'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.lotes_k_cdlocal;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lotes
-- Otimização: Criar índice parcial em lotes.status
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status, COUNT(*) FROM public.lotes
GROUP BY status ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_lotes_status_ativo
  ON public.lotes (status)
  WHERE status NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_lotes_status_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitatend
-- Otimização: Remover índice inútil: zdfitatend_k3
-- Impacto: Economiza 6720 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitatend'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitatend_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitatend
-- Otimização: Remover índice inútil: zdfitatend_k2
-- Impacto: Economiza 6128 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitatend'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitatend_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitatend
-- Otimização: Remover índice inútil: zdfitatend_k1
-- Impacto: Economiza 6120 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitatend'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitatend_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitem
-- Otimização: Remover índice inútil: zdfitem_k9
-- Impacto: Economiza 3712 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitem'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitem_k9;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitem
-- Otimização: Remover índice inútil: zdfitem_k4
-- Impacto: Economiza 3704 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitem'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitem_k4;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitem
-- Otimização: Remover índice inútil: zdfitem_k2
-- Impacto: Economiza 3600 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitem'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitem_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitem
-- Otimização: Remover índice inútil: zdfitem_k1
-- Impacto: Economiza 3592 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitem'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitem_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitem
-- Otimização: Remover índice inútil: zdfitem_k3
-- Impacto: Economiza 2800 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitem'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitem_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: clis
-- Otimização: Remover índice inútil: clis_cdcnpjlike
-- Impacto: Economiza 720 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('clis'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.clis_cdcnpjlike;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: clis
-- Otimização: Remover índice inútil: clis_k_nrtranspdf
-- Impacto: Economiza 248 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('clis'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.clis_k_nrtranspdf;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: clis
-- Otimização: Remover índice inútil: clis_k_nrtranspdftransp
-- Impacto: Economiza 232 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('clis'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.clis_k_nrtranspdftransp;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: clis
-- Otimização: Remover índice inútil: clis_idx_sttransf
-- Impacto: Economiza 216 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('clis'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.clis_idx_sttransf;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: clis
-- Otimização: Remover índice inútil: clis_idx3
-- Impacto: Economiza 216 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('clis'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.clis_idx3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfpedido
-- Otimização: Remover índice inútil: zdfpedido_k3
-- Impacto: Economiza 2032 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfpedido'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfpedido_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfpedido
-- Otimização: Remover índice inútil: zdfpedido_k2
-- Impacto: Economiza 2032 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfpedido'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfpedido_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfpedido
-- Otimização: Remover índice inútil: zdfpedido_k1
-- Impacto: Economiza 1440 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfpedido'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfpedido_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfrls
-- Otimização: Remover índice inútil: zdfrls_k2
-- Impacto: Economiza 3816 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfrls'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfrls_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfrls
-- Otimização: Remover índice inútil: zdfrls_k1
-- Impacto: Economiza 3264 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfrls'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfrls_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfrls
-- Otimização: Remover índice inútil: zdfrls_k3
-- Impacto: Economiza 3088 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfrls'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfrls_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfrls
-- Otimização: Criar índice parcial em zdfrls.status
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status, COUNT(*) FROM public.zdfrls
GROUP BY status ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_zdfrls_status_ativo
  ON public.zdfrls (status)
  WHERE status NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_zdfrls_status_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitpec
-- Otimização: Remover índice inútil: zdfitpec_k2
-- Impacto: Economiza 2472 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitpec'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitpec_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitpec
-- Otimização: Remover índice inútil: zdfitpec_k1
-- Impacto: Economiza 1640 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitpec'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitpec_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitpec
-- Otimização: Remover índice inútil: zdfitpec_k3
-- Impacto: Economiza 1640 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitpec'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitpec_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: matsaldo
-- Otimização: Remover índice inútil: matsaldo_k4
-- Impacto: Economiza 1536 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('matsaldo'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.matsaldo_k4;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: matsaldo
-- Otimização: Remover índice inútil: matsaldo_k1
-- Impacto: Economiza 1536 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('matsaldo'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.matsaldo_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: matsaldo
-- Otimização: Remover índice inútil: matsaldo_k2
-- Impacto: Economiza 1280 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('matsaldo'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.matsaldo_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: matsaldo
-- Otimização: Remover índice inútil: matsaldo_k3
-- Impacto: Economiza 264 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('matsaldo'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.matsaldo_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcliente
-- Otimização: Remover índice inútil: zdfcliente_k4
-- Impacto: Economiza 824 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcliente'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcliente_k4;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcliente
-- Otimização: Remover índice inútil: zdfcliente_k2
-- Impacto: Economiza 712 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcliente'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcliente_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcliente
-- Otimização: Remover índice inútil: zdfcliente_k9
-- Impacto: Economiza 576 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcliente'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcliente_k9;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcliente
-- Otimização: Remover índice inútil: zdfcliente_k3
-- Impacto: Economiza 512 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcliente'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcliente_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcliente
-- Otimização: Remover índice inútil: zdfcliente_k5
-- Impacto: Economiza 320 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcliente'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcliente_k5;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcliente
-- Otimização: Remover índice inútil: zdfcliente_k1
-- Impacto: Economiza 296 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcliente'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcliente_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcliente
-- Otimização: Remover índice inútil: zdfcliente_kcnthor
-- Impacto: Economiza 296 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcliente'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcliente_kcnthor;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcliente
-- Otimização: Remover índice inútil: zdfcliente_k6
-- Impacto: Economiza 296 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcliente'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcliente_k6;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfpedcom
-- Otimização: Remover índice inútil: zdfpedcom_k3
-- Impacto: Economiza 824 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfpedcom'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfpedcom_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfpedcom
-- Otimização: Remover índice inútil: zdfpedcom_k2
-- Impacto: Economiza 648 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfpedcom'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfpedcom_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfpedcom
-- Otimização: Remover índice inútil: zdfpedcom_k1
-- Impacto: Economiza 472 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfpedcom'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfpedcom_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfpedcom
-- Otimização: Criar índice parcial em zdfpedcom.status
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status, COUNT(*) FROM public.zdfpedcom
GROUP BY status ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_zdfpedcom_status_ativo
  ON public.zdfpedcom (status)
  WHERE status NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_zdfpedcom_status_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: comprascasadas
-- Otimização: Remover índice inútil: comprascasadas_cnitpedven
-- Impacto: Economiza 328 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('comprascasadas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.comprascasadas_cnitpedven;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: comprascasadas
-- Otimização: Remover índice inútil: comprascasadas_cnpedven
-- Impacto: Economiza 304 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('comprascasadas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.comprascasadas_cnpedven;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: comprascasadas
-- Otimização: Remover índice inútil: comprascasadas_cdproduto
-- Impacto: Economiza 144 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('comprascasadas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.comprascasadas_cdproduto;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfmaterial
-- Otimização: Remover índice inútil: zdfmaterial_k10
-- Impacto: Economiza 104 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfmaterial'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfmaterial_k10;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfmaterial
-- Otimização: Remover índice inútil: zdfmaterial_k5
-- Impacto: Economiza 96 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfmaterial'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfmaterial_k5;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfmaterial
-- Otimização: Remover índice inútil: zdfmaterial_k2
-- Impacto: Economiza 96 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfmaterial'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfmaterial_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfmaterial
-- Otimização: Remover índice inútil: zdfmaterial_k1
-- Impacto: Economiza 72 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfmaterial'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfmaterial_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfmaterial
-- Otimização: Remover índice inútil: zdfmaterial_kcnthor
-- Impacto: Economiza 56 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfmaterial'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfmaterial_kcnthor;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfmaterial
-- Otimização: Criar índice parcial em zdfmaterial.tipo
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT tipo, COUNT(*) FROM public.zdfmaterial
GROUP BY tipo ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_zdfmaterial_tipo_ativo
  ON public.zdfmaterial (tipo)
  WHERE tipo NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_zdfmaterial_tipo_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdftransp
-- Otimização: Remover índice inútil: zdftransp_k2
-- Impacto: Economiza 88 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdftransp'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdftransp_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdftransp
-- Otimização: Remover índice inútil: zdftransp_k3
-- Impacto: Economiza 64 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdftransp'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdftransp_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdftransp
-- Otimização: Remover índice inútil: zdftransp_k14
-- Impacto: Economiza 64 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdftransp'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdftransp_k14;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdftransp
-- Otimização: Remover índice inútil: zdftransp_k1
-- Impacto: Economiza 56 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdftransp'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdftransp_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: similares
-- Otimização: Remover índice inútil: fki_similares_produto1_FK
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('similares'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_similares_produto1_FK;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: similares
-- Otimização: Remover índice inútil: similares_k_cdcomercial2
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('similares'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.similares_k_cdcomercial2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: similares
-- Otimização: Remover índice inútil: similares_k_cdcomercial1
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('similares'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.similares_k_cdcomercial1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: similares
-- Otimização: Remover índice inútil: similares_k_cdproduto2
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('similares'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.similares_k_cdproduto2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Remover índice inútil: dialocalmovs_k_cdlocal
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('dialocalmovs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.dialocalmovs_k_cdlocal;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Remover índice inútil: dialocalmovs_k_cdlocal_produto_lote
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('dialocalmovs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.dialocalmovs_k_cdlocal_produto_lote;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Remover índice inútil: dialocalmovs_cdproduto
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('dialocalmovs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.dialocalmovs_cdproduto;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Remover índice inútil: dialocalmovs_k_dtmov
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('dialocalmovs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.dialocalmovs_k_dtmov;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Remover índice inútil: dialocalmovs_k_qtsaldofinal
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('dialocalmovs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.dialocalmovs_k_qtsaldofinal;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Remover índice inútil: dialocalmovs_lotes
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('dialocalmovs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.dialocalmovs_lotes;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Remover índice inútil: dialocalmovs_k_cdlocal_cdproduto_cnlote_dtmov
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('dialocalmovs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.dialocalmovs_k_cdlocal_cdproduto_cnlote_dtmov;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Remover índice inútil: dialocalmovs_cdlocal
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('dialocalmovs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.dialocalmovs_cdlocal;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Remover índice redundante: dialocalmovs_k_cdlocal
-- Impacto: Economiza 8192 bytes e reduz IO em escritas
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- `dialocalmovs_k_cdlocal_produto_lote` já cobre as colunas de `dialocalmovs_k_cdlocal`
DROP INDEX CONCURRENTLY IF EXISTS public.dialocalmovs_k_cdlocal;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Remover índice redundante: dialocalmovs_k_cdlocal
-- Impacto: Economiza 8192 bytes e reduz IO em escritas
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- `dialocalmovs_k_cdlocal_cdproduto_cnlote_dtmov` já cobre as colunas de `dialocalmovs_k_cdlocal`
DROP INDEX CONCURRENTLY IF EXISTS public.dialocalmovs_k_cdlocal;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Remover índice redundante: dialocalmovs_k_cdlocal_produto_lote
-- Impacto: Economiza 8192 bytes e reduz IO em escritas
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- `dialocalmovs_k_cdlocal_cdproduto_cnlote_dtmov` já cobre as colunas de `dialocalmovs_k_cdlocal_produto_lote`
DROP INDEX CONCURRENTLY IF EXISTS public.dialocalmovs_k_cdlocal_produto_lote;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcntrl
-- Otimização: Remover índice inútil: zdfcntrl_k1
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcntrl'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcntrl_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcntrl
-- Otimização: Remover índice inútil: zdfcntrl_k2
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcntrl'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcntrl_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcntrl
-- Otimização: Remover índice inútil: zdfcntrl_k3
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcntrl'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcntrl_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_campos
-- Otimização: Remover índice inútil: idx_tela_campos_empresa_id
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('tela_campos'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_tela_campos_empresa_id;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_campos
-- Otimização: Remover índice inútil: idx_tela_campos_tela_id
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('tela_campos'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_tela_campos_tela_id;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_campos
-- Otimização: Remover índice inútil: idx_tela_campos_nome_campo
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('tela_campos'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_tela_campos_nome_campo;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_campos
-- Otimização: Remover índice inútil: idx_tela_campos_area_funcional_id
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('tela_campos'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_tela_campos_area_funcional_id;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_campos
-- Otimização: Remover índice inútil: idx_tela_campos_user_id
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('tela_campos'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_tela_campos_user_id;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_campos
-- Otimização: Remover índice inútil: idx_tela_campos_nivel_acesso
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('tela_campos'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_tela_campos_nivel_acesso;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: alternativas
-- Otimização: Remover índice inútil: alternativas_k_cnos
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('alternativas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.alternativas_k_cnos;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: alternativas
-- Otimização: Remover índice inútil: fki_alternativas_produto1_FK
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('alternativas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_alternativas_produto1_FK;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: alternativas
-- Otimização: Remover índice inútil: alternativas_k_cdcomercial1
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('alternativas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.alternativas_k_cdcomercial1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: alternativas
-- Otimização: Remover índice inútil: alternativas_k_cdcomercial2
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('alternativas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.alternativas_k_cdcomercial2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: alternativas
-- Otimização: Remover índice inútil: alternativas_k_cdproduto2
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('alternativas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.alternativas_k_cdproduto2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: alternativas
-- Otimização: Remover índice inútil: alternativas_k_cnform
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('alternativas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.alternativas_k_cnform;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: alternativas
-- Otimização: Remover índice inútil: alternativas_k_cnofsform
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('alternativas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.alternativas_k_cnofsform;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_permissions
-- Otimização: Remover índice inútil: idx_tela_permissions_permission_id
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('tela_permissions'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_tela_permissions_permission_id;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_permissions
-- Otimização: Remover índice inútil: idx_tela_permissions_area_funcional_id
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('tela_permissions'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_tela_permissions_area_funcional_id;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_permissions
-- Otimização: Remover índice inútil: idx_tela_permissions_nivel_acesso
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('tela_permissions'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_tela_permissions_nivel_acesso;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_permissions
-- Otimização: Remover índice inútil: idx_tela_permissions_user_id
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('tela_permissions'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_tela_permissions_user_id;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_permissions
-- Otimização: Remover índice inútil: idx_tela_permissions_empresa_id
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('tela_permissions'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_tela_permissions_empresa_id;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaforms
-- Otimização: Remover índice inútil: coringaforms_kcdprodutoc
-- Impacto: Economiza 32 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('coringaforms'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.coringaforms_kcdprodutoc;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaforms
-- Otimização: Remover índice inútil: coringaforms_kitpeds
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('coringaforms'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.coringaforms_kitpeds;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaforms
-- Otimização: Remover índice inútil: fki_coringaforms_coringaprocess_fk
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('coringaforms'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_coringaforms_coringaprocess_fk;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: rsproduct
-- Otimização: Remover índice inútil: rsproduct_k4_manufcode
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('rsproduct'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.rsproduct_k4_manufcode;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: rsproduct
-- Otimização: Remover índice inútil: rsproduct_k5_descr
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('rsproduct'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.rsproduct_k5_descr;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: rsproduct
-- Otimização: Remover índice inútil: rsproduct_k1_cccn
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('rsproduct'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.rsproduct_k1_cccn;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: rsproduct
-- Otimização: Remover índice inútil: rsproduct_k2_artdes
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('rsproduct'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.rsproduct_k2_artdes;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: rsproduct
-- Otimização: Remover índice inútil: rsproduct_k3_manuf
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('rsproduct'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.rsproduct_k3_manuf;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: telas
-- Otimização: Remover índice inútil: idx_telas_tipo_sistema
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('telas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_telas_tipo_sistema;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: telas
-- Otimização: Remover índice inútil: idx_telas_parent_id
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('telas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_telas_parent_id;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: telas
-- Otimização: Remover índice inútil: idx_telas_ativo
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('telas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_telas_ativo;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: telas
-- Otimização: Remover índice inútil: idx_telas_posicao_menu
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('telas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_telas_posicao_menu;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: telas
-- Otimização: Remover índice inútil: idx_telas_versao
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('telas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.idx_telas_versao;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: telas
-- Otimização: Criar índice parcial em telas.ativo
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT ativo, COUNT(*) FROM public.telas
GROUP BY ativo ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_telas_ativo_ativo
  ON public.telas (ativo)
  WHERE ativo NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_telas_ativo_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitnotamxxx
-- Otimização: Remover índice inútil: zdfitnotam_k2
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitnotamxxx'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitnotam_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitnotamxxx
-- Otimização: Remover índice inútil: zdfitnotam_k3
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitnotamxxx'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitnotam_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitnotamxxx
-- Otimização: Remover índice inútil: zdfitnotam_k1
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitnotamxxx'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitnotam_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitnotamxxx
-- Otimização: Remover índice inútil: zdfitnotam_k4
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitnotamxxx'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitnotam_k4;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfkardex
-- Otimização: Remover índice inútil: zdfkardex_k1
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfkardex'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfkardex_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfkardex
-- Otimização: Remover índice inútil: zdfkardex_k3
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfkardex'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfkardex_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfkardex
-- Otimização: Remover índice inútil: zdfkardex_k4
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfkardex'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfkardex_k4;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfkardex
-- Otimização: Remover índice inútil: zdfkardex_k5
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfkardex'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfkardex_k5;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfkardex
-- Otimização: Remover índice inútil: zdfkardex_k2
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfkardex'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfkardex_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfkardex
-- Otimização: Criar índice parcial em zdfkardex.tipo
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT tipo, COUNT(*) FROM public.zdfkardex
GROUP BY tipo ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_zdfkardex_tipo_ativo
  ON public.zdfkardex (tipo)
  WHERE tipo NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_zdfkardex_tipo_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotamxxx
-- Otimização: Remover índice inútil: zdfnotam_k1
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfnotamxxx'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfnotam_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotamxxx
-- Otimização: Remover índice inútil: zdfnotam_k3
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfnotamxxx'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfnotam_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotamxxx
-- Otimização: Remover índice inútil: zdfnotam_k2
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfnotamxxx'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfnotam_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais2
-- Otimização: Remover índice inútil: nfiscais2_nfekey
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('nfiscais2'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.nfiscais2_nfekey;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais2
-- Otimização: Remover índice inútil: nfiscais2_k_cdnrnota
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('nfiscais2'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.nfiscais2_k_cdnrnota;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais2
-- Otimização: Remover índice inútil: nfiscais2_k1
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('nfiscais2'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.nfiscais2_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotar
-- Otimização: Remover índice inútil: zdfnotar_k4
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfnotar'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfnotar_k4;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotar
-- Otimização: Remover índice inútil: zdfnotar_k3
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfnotar'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfnotar_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotar
-- Otimização: Remover índice inútil: zdfnotar_k2
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfnotar'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfnotar_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfnotar
-- Otimização: Remover índice inútil: zdfnotar_k1
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfnotar'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfnotar_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitnotar
-- Otimização: Remover índice inútil: zdfitnotar_k9
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitnotar'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitnotar_k9;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitnotar
-- Otimização: Remover índice inútil: zdfitnotar_k1
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitnotar'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitnotar_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfitnotar
-- Otimização: Remover índice inútil: zdfitnotar_k2
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfitnotar'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfitnotar_k2;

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
  BEFORE UPDATE OF versaolocal, dhupdate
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

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfiscais_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfiscais_iut ON public.nfiscais;

CREATE TRIGGER tg_nfiscais_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.nfiscais
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfiscais_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfiscais_thor ON public.nfiscais;

CREATE TRIGGER tg_nfiscais_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.nfiscais
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfiscais_u
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfiscais_u ON public.nfiscais;

CREATE TRIGGER tg_nfiscais_u
  BEFORE UPDATE OF status, dtnota, dtref, innotapropria
  ON public.nfiscais
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.innotapropria IS DISTINCT FROM NEW.innotapropria
    OR OLD.dtref IS DISTINCT FROM NEW.dtref
  )
  EXECUTE FUNCTION public.ftg_thor_nfiscais_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Unificar UPDATEs múltiplos na função ftg_thor_nfiscais_u
-- Impacto: Substitui 7 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_thor_nfiscais_u):
--   UPDATE fins SET campo1 = ... WHERE ...;
--   UPDATE fins SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE fins
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_thor_nfiscais_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Unificar UPDATEs múltiplos na função ftg_thor_nfiscais_u
-- Impacto: Substitui 3 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_thor_nfiscais_u):
--   UPDATE kardexs SET campo1 = ... WHERE ...;
--   UPDATE kardexs SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE kardexs
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_thor_nfiscais_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Unificar UPDATEs múltiplos na função ftg_thor_nfiscais_u
-- Impacto: Substitui 5 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_thor_nfiscais_u):
--   UPDATE roms SET campo1 = ... WHERE ...;
--   UPDATE roms SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE roms
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_thor_nfiscais_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Unificar UPDATEs múltiplos na função ftg_thor_nfiscais_u
-- Impacto: Substitui 2 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_thor_nfiscais_u):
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
WHERE proname = 'ftg_thor_nfiscais_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Unificar UPDATEs múltiplos na função ftg_thor_nfiscais_u
-- Impacto: Substitui 10 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_thor_nfiscais_u):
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
WHERE proname = 'ftg_thor_nfiscais_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Unificar UPDATEs múltiplos na função ftg_thor_nfiscais_u
-- Impacto: Substitui 9 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_thor_nfiscais_u):
--   UPDATE peds SET campo1 = ... WHERE ...;
--   UPDATE peds SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE peds
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_thor_nfiscais_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cxmovs
-- Otimização: Unificar UPDATEs múltiplos na função ftg_cxmovs_d
-- Impacto: Substitui 2 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_cxmovs_d):
--   UPDATE fins SET campo1 = ... WHERE ...;
--   UPDATE fins SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE fins
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_cxmovs_d' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cxmovs
-- Otimização: Unificar UPDATEs múltiplos na função ftg_cxmovs_i
-- Impacto: Substitui 2 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_cxmovs_i):
--   UPDATE fins SET campo1 = ... WHERE ...;
--   UPDATE fins SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE fins
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_cxmovs_i' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cxmovs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cxmovs_u
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cxmovs_u ON public.cxmovs;

CREATE TRIGGER tg_cxmovs_u
  BEFORE UPDATE OF codigodc, cdsinal, natureza, cdconta
  ON public.cxmovs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.natureza IS DISTINCT FROM NEW.natureza
    OR OLD.cdconta IS DISTINCT FROM NEW.cdconta
  )
  EXECUTE FUNCTION public.ftg_cxmovs_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cxmovs
-- Otimização: Unificar UPDATEs múltiplos na função ftg_cxmovs_u
-- Impacto: Substitui 3 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_cxmovs_u):
--   UPDATE diactas SET campo1 = ... WHERE ...;
--   UPDATE diactas SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE diactas
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_cxmovs_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cxmovs
-- Otimização: Unificar UPDATEs múltiplos na função ftg_cxmovs_u
-- Impacto: Substitui 11 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_cxmovs_u):
--   UPDATE fins SET campo1 = ... WHERE ...;
--   UPDATE fins SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE fins
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_cxmovs_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itroms
-- Otimização: Unificar UPDATEs múltiplos na função ftg_itroms_d
-- Impacto: Substitui 3 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_itroms_d):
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
WHERE proname = 'ftg_itroms_d' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itroms
-- Otimização: Unificar UPDATEs múltiplos na função ftg_itroms_d
-- Impacto: Substitui 5 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_itroms_d):
--   UPDATE roms SET campo1 = ... WHERE ...;
--   UPDATE roms SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE roms
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_itroms_d' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itroms
-- Otimização: Unificar UPDATEs múltiplos na função ftg_itroms_i
-- Impacto: Substitui 3 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_itroms_i):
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
WHERE proname = 'ftg_itroms_i' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itroms
-- Otimização: Unificar UPDATEs múltiplos na função ftg_itroms_i
-- Impacto: Substitui 5 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_itroms_i):
--   UPDATE roms SET campo1 = ... WHERE ...;
--   UPDATE roms SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE roms
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_itroms_i' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itroms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_itroms_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_itroms_thor ON public.itroms;

CREATE TRIGGER tg_itroms_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.itroms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itroms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_itroms_u
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_itroms_u ON public.itroms;

CREATE TRIGGER tg_itroms_u
  BEFORE UPDATE OF qtde, cnrom, cdproduto, tpestoque, cnitrom, cnlote, cnnota
  ON public.itroms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.cnrom IS DISTINCT FROM NEW.cnrom
    OR OLD.cnnota IS DISTINCT FROM NEW.cnnota
  )
  EXECUTE FUNCTION public.ftg_itroms_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscaisvens
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfiscaisvens_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfiscaisvens_thor ON public.nfiscaisvens;

CREATE TRIGGER tg_nfiscaisvens_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.nfiscaisvens
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscaisvens
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfiscaisvens_u
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfiscaisvens_u ON public.nfiscaisvens;

CREATE TRIGGER tg_nfiscaisvens_u
  BEFORE UPDATE OF cnfinvc
  ON public.nfiscaisvens
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.cnfinvc IS DISTINCT FROM NEW.cnfinvc
    OR OLD.cnfinvc IS DISTINCT FROM NEW.cnfinvc
  )
  EXECUTE FUNCTION public.ftg_nfiscaisvens_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscaisvens
-- Otimização: Unificar UPDATEs múltiplos na função ftg_nfiscaisvens_u
-- Impacto: Substitui 2 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_nfiscaisvens_u):
--   UPDATE fins SET campo1 = ... WHERE ...;
--   UPDATE fins SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE fins
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_nfiscaisvens_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cntrl
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cntrl_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cntrl_thor ON public.cntrl;

CREATE TRIGGER tg_cntrl_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.cntrl
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cntrl
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cntrl_u
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cntrl_u ON public.cntrl;

CREATE TRIGGER tg_cntrl_u
  BEFORE UPDATE OF cdproduto, status
  ON public.cntrl
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.cdproduto IS DISTINCT FROM NEW.cdproduto
    OR OLD.cdproduto IS DISTINCT FROM NEW.cdproduto
  )
  EXECUTE FUNCTION public.ftg_cntrl_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cntrl
-- Otimização: Unificar UPDATEs múltiplos na função ftg_cntrl_u
-- Impacto: Substitui 4 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_cntrl_u):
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
WHERE proname = 'ftg_cntrl_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cxtrans
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cxtrans_u
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cxtrans_u ON public.cxtrans;

CREATE TRIGGER tg_cxtrans_u
  BEFORE UPDATE OF dtpagto, cdtptrans, status, cdoperador, dttrans
  ON public.cxtrans
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dttrans IS DISTINCT FROM NEW.dttrans
    OR OLD.dttrans IS DISTINCT FROM NEW.dttrans
  )
  EXECUTE FUNCTION public.ftg_cxtrans_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cxtrans
-- Otimização: Unificar UPDATEs múltiplos na função ftg_cxtrans_u
-- Impacto: Substitui 4 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_cxtrans_u):
--   UPDATE cxmovs SET campo1 = ... WHERE ...;
--   UPDATE cxmovs SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE cxmovs
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_cxtrans_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsforms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_ofsforms_hists
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_ofsforms_hists ON public.ofsforms;

CREATE TRIGGER tg_ofsforms_hists
  BEFORE UPDATE OF dhupdate
  ON public.ofsforms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
  )
  EXECUTE FUNCTION public.ftg_ofsforms_hists();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsforms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_ofsforms_ut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_ofsforms_ut ON public.ofsforms;

CREATE TRIGGER tg_ofsforms_ut
  BEFORE UPDATE OF inreservadolote, cdprodutoc, qttotform, cnlote, qtencerrado, qtrequisitado, qtsaldo
  ON public.ofsforms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.qtsaldo IS DISTINCT FROM NEW.qtsaldo
    OR OLD.qttotform IS DISTINCT FROM NEW.qttotform
  )
  EXECUTE FUNCTION public.ftg_thor_ofsforms_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsforms
-- Otimização: Unificar UPDATEs múltiplos na função ftg_thor_ofsforms_u
-- Impacto: Substitui 2 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_thor_ofsforms_u):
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
WHERE proname = 'ftg_thor_ofsforms_u' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsforms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_osforms_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_osforms_thor ON public.ofsforms;

CREATE TRIGGER tg_osforms_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.ofsforms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: localmovs
-- Otimização: Unificar UPDATEs múltiplos na função ftg_localmovs_i_verifica_e_atualiza
-- Impacto: Substitui 3 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_localmovs_i_verifica_e_atualiza):
--   UPDATE dialocalmovs SET campo1 = ... WHERE ...;
--   UPDATE dialocalmovs SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE dialocalmovs
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_localmovs_i_verifica_e_atualiza' AND n.nspname = 'public';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: localmovs
-- Otimização: Unificar UPDATEs múltiplos na função ftg_localmovs_u_desfaz_atualizacoes
-- Impacto: Substitui 3 escritas WAL por 1 por execução de trigger. Impacto direto na redução dos 6M registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Antes (múltiplos UPDATEs separados em ftg_localmovs_u_desfaz_atualizacoes):
--   UPDATE dialocalmovs SET campo1 = ... WHERE ...;
--   UPDATE dialocalmovs SET campo2 = ... WHERE ...;

-- Depois (um único UPDATE atômico):
--   UPDATE dialocalmovs
--     SET campo1 = ...,
--         campo2 = ...
--   WHERE ...;

-- Ver código completo da função:
SELECT prosrc FROM pg_proc
JOIN pg_namespace n ON n.oid = pronamespace
WHERE proname = 'ftg_localmovs_u_desfaz_atualizacoes' AND n.nspname = 'public';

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
-- Otimização: Alterar caixasdb para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.caixasdb() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar ftg_clis_iu para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_clis_iu() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar ftg_cnofsproces_nextval para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_cnofsproces_nextval() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 4× UPDATE em lotes dentro de ftg_cntrl_u
-- Impacto: De 4 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_cntrl_u):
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
WHERE proname = 'ftg_cntrl_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em fins dentro de ftg_cxmovs_d
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_cxmovs_d):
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
WHERE proname = 'ftg_cxmovs_d'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em fins dentro de ftg_cxmovs_i
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_cxmovs_i):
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
WHERE proname = 'ftg_cxmovs_i'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 3× UPDATE em diactas dentro de ftg_cxmovs_u
-- Impacto: De 3 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_cxmovs_u):
--   UPDATE diactas SET col_a = x WHERE pk = id;
--   UPDATE diactas SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE diactas
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_cxmovs_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 11× UPDATE em fins dentro de ftg_cxmovs_u
-- Impacto: De 11 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_cxmovs_u):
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
WHERE proname = 'ftg_cxmovs_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 4× UPDATE em cxmovs dentro de ftg_cxtrans_u
-- Impacto: De 4 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_cxtrans_u):
--   UPDATE cxmovs SET col_a = x WHERE pk = id;
--   UPDATE cxmovs SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE cxmovs
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_cxtrans_u'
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
-- Otimização: Alterar ftg_locais_i para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_locais_i() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar ftg_localmovs_d_bloquear_exclusao para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_localmovs_d_bloquear_exclusao() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 3× UPDATE em dialocalmovs dentro de ftg_localmovs_i_verifica_e_atualiza
-- Impacto: De 3 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_localmovs_i_verifica_e_atualiza):
--   UPDATE dialocalmovs SET col_a = x WHERE pk = id;
--   UPDATE dialocalmovs SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE dialocalmovs
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_localmovs_i_verifica_e_atualiza'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 3× UPDATE em dialocalmovs dentro de ftg_localmovs_u_desfaz_atualizacoes
-- Impacto: De 3 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_localmovs_u_desfaz_atualizacoes):
--   UPDATE dialocalmovs SET col_a = x WHERE pk = id;
--   UPDATE dialocalmovs SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE dialocalmovs
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'ftg_localmovs_u_desfaz_atualizacoes'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em fins dentro de ftg_nfiscaisvens_u
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_nfiscaisvens_u):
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
WHERE proname = 'ftg_nfiscaisvens_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar ftg_ofsforms_i para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_ofsforms_i() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar ftg_ofsprocess_i para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_ofsprocess_i() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar ftg_orcaitpro_i para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_orcaitpro_i() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar ftg_osforms_nextval para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_osforms_nextval() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar ftg_osprocess_nextval para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_osprocess_nextval() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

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
-- Otimização: Alterar ftg_produtos_rs_iu para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.ftg_produtos_rs_iu() PARALLEL SAFE;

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
-- Otimização: Unificar 2× UPDATE em cntrl dentro de ftg_thor_ofsforms_u
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em ftg_thor_ofsforms_u):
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
WHERE proname = 'ftg_thor_ofsforms_u'
  AND pronamespace = 'public'::regnamespace;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar get_cdcarac para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.get_cdcarac() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar get_cdtg para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.get_cdtg() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar getcnpjempresa para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.getcnpjempresa() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar gettxcofins para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.gettxcofins() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar gettxcssl para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.gettxcssl() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar gettxir para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.gettxir() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar gettxpis para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.gettxpis() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar iseppempresa para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.iseppempresa() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar islucropresumidoempresa para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.islucropresumidoempresa() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar islucrorealempresa para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.islucrorealempresa() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar nextvalautocadfins para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.nextvalautocadfins() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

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
-- Otimização: Alterar thor_dataultimavisita para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_dataultimavisita() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_dataultimocontato para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_dataultimocontato() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_get_data_aberta para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_get_data_aberta() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_get_data_engenharia_aberta para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_get_data_engenharia_aberta() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getcdalu para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getcdalu() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getcdlote para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getcdlote() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getcdpags_dsnome para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getcdpags_dsnome() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getcdrastro para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getcdrastro() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getclis_nmnick para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getclis_nmnick() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getcnlotes para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getcnlotes() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getcnlotesreservados para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getcnlotesreservados() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getcoringadsobs para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getcoringadsobs() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getcorrida para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getcorrida() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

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
-- Otimização: Alterar thor_getemconserto para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemconserto() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getemconsertoatrasado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemconsertoatrasado() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getemfabricacao para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemfabricacao() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getemfabricacaoatrasado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemfabricacaoatrasado() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getemmontagem para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemmontagem() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getemmontagematrasado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemmontagematrasado() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getemrecebimento para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemrecebimento() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getemrevisao para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemrevisao() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getemrevisaoatrasado para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getemrevisaoatrasado() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getinreservadoofs para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getinreservadoofs() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getmovimentacaowms para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getmovimentacaowms() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getnmlote para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getnmlote() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getprodutoxfornecs_cdprodutofornecedor para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getprodutoxfornecs_cdprodutofornecedor() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtcaraclotes para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtcaraclotes() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtcomponentesofs para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtcomponentesofs() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getqtcxmovs para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtcxmovs() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtdeforms para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtdeforms() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtdeforms para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtdeforms() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtdelotes para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtdelotes() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtdelotes para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtdelotes() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtdesimilares para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtdesimilares() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtdesimilares para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtdesimilares() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getqtmaxproduzivel para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtmaxproduzivel() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtmaxremessaentregafutura para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtmaxremessaentregafutura() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtofs para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtofs() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getqtremessaentregafutura para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtremessaentregafutura() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getqtreservacntrl para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtreservacntrl() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getqtreservaofs para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getqtreservaofs() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getultimacotacao_dtcotacao para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getultimacotacao_dtcotacao() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getultimacotacao_vrmaxcmc para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getultimacotacao_vrmaxcmc() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getultimacotacao_vrmedcmc para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getultimacotacao_vrmedcmc() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getultimacotacao_vrmincmc para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getultimacotacao_vrmincmc() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getunidadesfilhas para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getunidadesfilhas() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getuser para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getuser() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrcontabilfinal para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrcontabilfinal() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrcontabilinicial para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrcontabilinicial() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrcredito para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrcredito() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getvrdebito para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrdebito() PARALLEL SAFE;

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
-- Otimização: Alterar thor_getvrmoeda para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrmoeda() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_getvrmoeda_ptax para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_getvrmoeda_ptax() PARALLEL SAFE;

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
-- Otimização: Alterar thor_nrcorp para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_nrcorp() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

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
-- Otimização: Alterar thor_ultimacompra_cncli para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompra_cncli() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompra_cnitnfiscal para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompra_cnitnfiscal() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompra_cnnota para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompra_cnnota() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompra_dtref para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompra_dtref() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompra_vrcustomedio para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompra_vrcustomedio() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_cncli para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_cncli() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_cnitnfiscal para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_cnitnfiscal() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_cnnota para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_cnnota() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_dtref para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_dtref() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_nrnotan para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_nrnotan() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_qtde para STABLE
-- Impacto: O planner pode cachear o resultado da função dentro da mesma transação, evitando múltiplas execuções para o mesmo parâmetro na mesma query.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_qtde() STABLE;

-- Validar: STABLE garante que dentro de uma transação, chamadas idênticas retornam o mesmo valor.
-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA transação, mantenha VOLATILE.

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_qtde para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_qtde() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_txicms para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_txicms() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_txipi para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_txipi() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_txiva para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_txiva() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_vrbaseicmssubst para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_vrbaseicmssubst() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_vrbaseicmssubstunit para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_vrbaseicmssubstunit() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_vrcmc para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_vrcmc() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_vrcofins para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_vrcofins() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_vricms para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_vricms() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_vricmssubst para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_vricmssubst() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_vricmssubstunit para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_vricmssubstunit() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_vricmsunit para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_vricmsunit() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_vripi para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_vripi() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_vrpis para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_vrpis() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Alterar thor_ultimacompratransferencia_vrpunit para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.thor_ultimacompratransferencia_vrpunit() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 3× UPDATE em fins dentro de thor_update_fins_dtprog
-- Impacto: De 3 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em thor_update_fins_dtprog):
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
WHERE proname = 'thor_update_fins_dtprog'
  AND pronamespace = 'public'::regnamespace;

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
-- Otimização: Alterar txaliqcsslmaisir para PARALLEL SAFE
-- Impacto: Permite uso de Parallel Workers (PG16) em queries que chamam esta função, reduzindo tempo de queries analíticas/relatórios.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ALTER FUNCTION public.txaliqcsslmaisir() PARALLEL SAFE;

-- ATENÇÃO: só marcar PARALLEL SAFE se a função:
--   1. Não faz escrita (INSERT/UPDATE/DELETE)
--   2. Não acessa sequences
--   3. Não usa SET LOCAL ou variáveis de sessão
--   4. Não acessa tabelas temporárias

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: functions
-- Otimização: Unificar 2× UPDATE em diactas dentro de update_diactas
-- Impacto: De 2 escritas WAL → 1 por chamada. Impacto direto na saturação de I/O e no log de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Padrão antes (em update_diactas):
--   UPDATE diactas SET col_a = x WHERE pk = id;
--   UPDATE diactas SET col_b = y WHERE pk = id;

-- Padrão depois (atômico):
--   UPDATE diactas
--     SET col_a = x,
--         col_b = y
--   WHERE pk = id;

-- Ver código completo:
SELECT pg_get_functiondef(oid)
FROM pg_proc
WHERE proname = 'update_diactas'
  AND pronamespace = 'public'::regnamespace;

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
-- Schema: public  |  Objeto: worklogs
-- Otimização: Remover índice inútil: worklogs_cnlote
-- Impacto: Economiza 52 MB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('worklogs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.worklogs_cnlote;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: worklogs
-- Otimização: Remover índice inútil: worklogs_cnnota_k2
-- Impacto: Economiza 52 MB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('worklogs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.worklogs_cnnota_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itpeds
-- Otimização: Remover índice inútil: itpeds_cnped
-- Impacto: Economiza 3408 kB em disco e reduz WAL por INSERT/UPDATE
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
-- Schema: public  |  Objeto: conts
-- Otimização: Remover índice inútil: conts_cnorca
-- Impacto: Economiza 3040 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('conts'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.conts_cnorca;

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
-- Schema: public  |  Objeto: roms
-- Otimização: Remover índice inútil: roms_kcnnota
-- Impacto: Economiza 680 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('roms'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.roms_kcnnota;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfls
-- Otimização: Remover índice inútil: zdfls_k2
-- Impacto: Economiza 3176 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfls'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfls_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfls
-- Otimização: Remover índice inútil: zdfls_k1
-- Impacto: Economiza 2624 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfls'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfls_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcptnotam
-- Otimização: Remover índice inútil: zdfcptnotam_k1
-- Impacto: Economiza 2744 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcptnotam'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcptnotam_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdferrnotar
-- Otimização: Remover índice inútil: zdferrnotar_k1
-- Impacto: Economiza 2608 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdferrnotar'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdferrnotar_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cntrl
-- Otimização: Remover índice inútil: cntrl_k1
-- Impacto: Economiza 512 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('cntrl'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.cntrl_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cntrl
-- Otimização: Criar índice parcial em cntrl.status
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status, COUNT(*) FROM public.cntrl
GROUP BY status ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_cntrl_status_ativo
  ON public.cntrl (status)
  WHERE status NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_cntrl_status_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcptitnot
-- Otimização: Remover índice inútil: zdfcptitnot_k1
-- Impacto: Economiza 3056 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcptitnot'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcptitnot_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobsvenda
-- Otimização: Remover índice inútil: zdfobsvenda_k1
-- Impacto: Economiza 1928 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfobsvenda'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfobsvenda_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dwpfaturamento
-- Otimização: Remover índice inútil: dwpfaturamento_kdtref
-- Impacto: Economiza 584 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('dwpfaturamento'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.dwpfaturamento_kdtref;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dwpfaturamento
-- Otimização: Remover índice inútil: dwpfaturamento_kcdproduto
-- Impacto: Economiza 584 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('dwpfaturamento'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.dwpfaturamento_kcdproduto;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobsitem
-- Otimização: Remover índice inútil: zdfobsitem_k1
-- Impacto: Economiza 1000 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfobsitem'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfobsitem_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobsorp
-- Otimização: Remover índice inútil: zdfobsorp_k1
-- Impacto: Economiza 592 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfobsorp'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfobsorp_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: produtos
-- Otimização: Remover índice inútil: produtos_k2
-- Impacto: Economiza 160 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('produtos'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.produtos_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfrlen
-- Otimização: Remover índice inútil: zdfrlen_k2
-- Impacto: Economiza 288 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfrlen'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfrlen_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfrlen
-- Otimização: Remover índice inútil: zdfrlen_k1
-- Impacto: Economiza 288 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfrlen'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfrlen_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdflen
-- Otimização: Remover índice inútil: zdflen_k2
-- Impacto: Economiza 248 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdflen'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdflen_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdflen
-- Otimização: Remover índice inútil: zdflen_k1
-- Impacto: Economiza 248 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdflen'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdflen_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobsdupl
-- Otimização: Remover índice inútil: zdfobsdupl_k1
-- Impacto: Economiza 160 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfobsdupl'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfobsdupl_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobscom
-- Otimização: Remover índice inútil: zdfobscom_k1
-- Impacto: Economiza 152 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfobscom'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfobscom_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: finalidadescfos
-- Otimização: Remover índice inútil: finalidadescfos_k3
-- Impacto: Economiza 32 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('finalidadescfos'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.finalidadescfos_k3;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dwpestoque
-- Otimização: Remover índice inútil: dwpestoque_kcdproduto
-- Impacto: Economiza 104 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('dwpestoque'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.dwpestoque_kcdproduto;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfequivale
-- Otimização: Remover índice inútil: zdfequivale_k1
-- Impacto: Economiza 56 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfequivale'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfequivale_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfequivale
-- Otimização: Remover índice inútil: zdfequivale_k2
-- Impacto: Economiza 56 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfequivale'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfequivale_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfndebito
-- Otimização: Remover índice inútil: zdfndebito_kcnthor
-- Impacto: Economiza 40 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfndebito'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfndebito_kcnthor;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcptcli
-- Otimização: Remover índice inútil: zdfcptcli_k1
-- Impacto: Economiza 32 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcptcli'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcptcli_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: invents
-- Otimização: Remover índice inútil: invents_k1
-- Impacto: Economiza 32 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('invents'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.invents_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: forms
-- Otimização: Remover índice inútil: forms_k2h
-- Impacto: Economiza 32 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('forms'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.forms_k2h;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: process
-- Otimização: Remover índice inútil: fki_process_opers_fk
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('process'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_process_opers_fk;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: process
-- Otimização: Remover índice inútil: fki_process_maqs_fk
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('process'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_process_maqs_fk;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsforms
-- Otimização: Remover índice inútil: fki_ofs_ofsprocess_fk
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('ofsforms'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_ofs_ofsprocess_fk;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsforms
-- Otimização: Remover índice inútil: ofsforms_cnofsformsdg
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('ofsforms'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.ofsforms_cnofsformsdg;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsforms
-- Otimização: Remover índice redundante: ofsforms_kcnos
-- Impacto: Economiza 8192 bytes e reduz IO em escritas
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- `ofsforms_k1h` já cobre as colunas de `ofsforms_kcnos`
DROP INDEX CONCURRENTLY IF EXISTS public.ofsforms_kcnos;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsforms
-- Otimização: Remover índice redundante: ofsforms_kcnos
-- Impacto: Economiza 8192 bytes e reduz IO em escritas
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- `ofsforms_k2h` já cobre as colunas de `ofsforms_kcnos`
DROP INDEX CONCURRENTLY IF EXISTS public.ofsforms_kcnos;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfsyslocal
-- Otimização: Remover índice inútil: zdfsyslocal_k2
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfsyslocal'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfsyslocal_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfsyslocal
-- Otimização: Remover índice inútil: zdfsyslocal_k1
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfsyslocal'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfsyslocal_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdftabelas
-- Otimização: Remover índice inútil: zdftabelas_k1
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdftabelas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdftabelas_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdftabelas
-- Otimização: Criar índice parcial em zdftabelas.tipo
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT tipo, COUNT(*) FROM public.zdftabelas
GROUP BY tipo ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_zdftabelas_tipo_ativo
  ON public.zdftabelas (tipo)
  WHERE tipo NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_zdftabelas_tipo_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfprepec
-- Otimização: Remover índice inútil: zdfprepec_k2
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfprepec'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfprepec_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfprepec
-- Otimização: Remover índice inútil: zdfprepec_k1
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfprepec'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfprepec_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobscli
-- Otimização: Remover índice inútil: zdfobscli_k2
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfobscli'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfobscli_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobscli
-- Otimização: Remover índice inútil: zdfobscli_k1
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfobscli'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfobscli_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfobscli
-- Otimização: Criar índice parcial em zdfobscli.status
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status, COUNT(*) FROM public.zdfobscli
GROUP BY status ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_zdfobscli_status_ativo
  ON public.zdfobscli (status)
  WHERE status NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_zdfobscli_status_ativo';

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lprecostemps
-- Otimização: Remover índice inútil: lprecostemps_k2
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('lprecostemps'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.lprecostemps_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lprecostemps
-- Otimização: Remover índice inútil: lprecostemps_k1
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('lprecostemps'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.lprecostemps_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maquinasfinstx
-- Otimização: Remover índice inútil: fki_maquinasfinstx_carts_fk
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('maquinasfinstx'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_maquinasfinstx_carts_fk;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfcdpag
-- Otimização: Remover índice inútil: zdfcdpag_k1
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfcdpag'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfcdpag_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfsysfile3
-- Otimização: Remover índice inútil: zdfsysfile3_k1
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfsysfile3'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfsysfile3_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsprocess
-- Otimização: Remover índice inútil: ofsforms_cnofsprocessdg
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('ofsprocess'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.ofsforms_cnofsprocessdg;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfvendedor
-- Otimização: Remover índice inútil: zdfvendedor_k1
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfvendedor'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfvendedor_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdficms
-- Otimização: Remover índice inútil: zdficms_k1
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdficms'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdficms_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaprocess
-- Otimização: Remover índice inútil: fki_coringaprocess_maqs_fk
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('coringaprocess'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_coringaprocess_maqs_fk;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaprocess
-- Otimização: Remover índice inútil: fki_coringaprocess_opers_fk
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('coringaprocess'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_coringaprocess_opers_fk;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maquinas
-- Otimização: Remover índice inútil: fki_maquinas_produtos
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('maquinas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_maquinas_produtos;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maquinas
-- Otimização: Remover índice inútil: fki_maquinas_grupo_fk
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('maquinas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_maquinas_grupo_fk;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dwpsimplesfaturamento
-- Otimização: Remover índice inútil: dwpsimplesfaturamento_kcdproduto
-- Impacto: Economiza 16 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('dwpsimplesfaturamento'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.dwpsimplesfaturamento_kcdproduto;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracitpeds
-- Otimização: Remover índice inútil: caracitpeds_k_cnitped
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('caracitpeds'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.caracitpeds_k_cnitped;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cartsxcdpags
-- Otimização: Remover índice inútil: fki_cartsxcdpags_cdcarts_fk
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('cartsxcdpags'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_cartsxcdpags_cdcarts_fk;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cartsxcdpags
-- Otimização: Remover índice inútil: fki_cartsxcdpags_cdpags_fk
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('cartsxcdpags'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_cartsxcdpags_cdpags_fk;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maqcalcs
-- Otimização: Remover índice inútil: maqcalcs_k_dhcriacao0
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('maqcalcs'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.maqcalcs_k_dhcriacao0;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfzagf01
-- Otimização: Remover índice inútil: zdfzagf01_k1
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfzagf01'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfzagf01_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscaisvols
-- Otimização: Remover índice inútil: nfiscaisvols_cdetiqueta
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('nfiscaisvols'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.nfiscaisvols_cdetiqueta;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscaisvols
-- Otimização: Remover índice inútil: nfiscaisvols_cnped
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('nfiscaisvols'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.nfiscaisvols_cnped;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: pessoas
-- Otimização: Remover índice inútil: fki_pessoas_grupo_fk
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('pessoas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_pessoas_grupo_fk;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: metas
-- Otimização: Remover índice inútil: fki_metas_clis
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('metas'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_metas_clis;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdfrastro
-- Otimização: Remover índice inútil: zdfrastro_k2
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdfrastro'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdfrastro_k2;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: diaprodsall
-- Otimização: Remover índice inútil: diaprodsall_k1
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('diaprodsall'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.diaprodsall_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: acmaxacum
-- Otimização: Remover índice inútil: acmaxacum_k1
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('acmaxacum'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.acmaxacum_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: zdflote
-- Otimização: Remover índice inútil: zdflote_k1
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('zdflote'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.zdflote_k1;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: comsxvens
-- Otimização: Remover índice inútil: fki_comsxvens_itpedsvens
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('comsxvens'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fki_comsxvens_itpedsvens;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: logins
-- Otimização: Adicionar cláusula WHEN ao trigger tg_logins_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_logins_thor ON public.logins;

CREATE TRIGGER tg_logins_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.logins
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: worklogs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_worklogs
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_worklogs ON public.worklogs;

CREATE TRIGGER tg_worklogs
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.worklogs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: worklogs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_worklogs_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_worklogs_thor ON public.worklogs;

CREATE TRIGGER tg_worklogs_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.worklogs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfes
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfes_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfes_thor ON public.nfes;

CREATE TRIGGER tg_nfes_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.nfes
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: outrosxmls
-- Otimização: Adicionar cláusula WHEN ao trigger tg_outrosxmls_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_outrosxmls_thor ON public.outrosxmls;

CREATE TRIGGER tg_outrosxmls_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.outrosxmls
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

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
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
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
  BEFORE UPDATE OF dhupdate, qtde, qtdesep, qtdefat, qtencerrado, qtsaldo
  ON public.itpeds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.qtsaldo IS DISTINCT FROM NEW.qtsaldo
    OR OLD.qtde IS DISTINCT FROM NEW.qtde
  )
  EXECUTE FUNCTION public.ftg_itpedsu();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fins
-- Otimização: Adicionar cláusula WHEN ao trigger tg_fins_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_fins_iut ON public.fins;

CREATE TRIGGER tg_fins_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.fins
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fins
-- Otimização: Adicionar cláusula WHEN ao trigger tg_fins_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_fins_thor ON public.fins;

CREATE TRIGGER tg_fins_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.fins
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fins
-- Otimização: Adicionar cláusula WHEN ao trigger tg_fins_u
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_fins_u ON public.fins;

CREATE TRIGGER tg_fins_u
  BEFORE UPDATE OF dtpagto, dhupdate, status, cdcartoriginal, cdcontaoriginal
  ON public.fins
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.cdcartoriginal IS DISTINCT FROM NEW.cdcartoriginal
    OR OLD.cdcartoriginal IS DISTINCT FROM NEW.cdcartoriginal
  )
  EXECUTE FUNCTION public.ftg_fins_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itnfiscais
-- Otimização: Adicionar cláusula WHEN ao trigger tg_itnfiscais_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_itnfiscais_thor ON public.itnfiscais;

CREATE TRIGGER tg_itnfiscais_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.itnfiscais
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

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
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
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
  BEFORE UPDATE OF versaolocal, dhupdate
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
  BEFORE UPDATE OF cnped, incancel, status2, qtsaldopedido, vrmaterialf, vrmaterial
  ON public.peds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.cnped IS DISTINCT FROM NEW.cnped
    OR OLD.cnped IS DISTINCT FROM NEW.cnped
  )
  EXECUTE FUNCTION public.ftg_peds_update();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: conts
-- Otimização: Adicionar cláusula WHEN ao trigger tg_conts_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_conts_thor ON public.conts;

CREATE TRIGGER tg_conts_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.conts
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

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
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.diaprods
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: docums
-- Otimização: Adicionar cláusula WHEN ao trigger tg_docums_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_docums_thor ON public.docums;

CREATE TRIGGER tg_docums_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.docums
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: icmstipis
-- Otimização: Adicionar cláusula WHEN ao trigger tg_icmstipis_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_icmstipis_iut ON public.icmstipis;

CREATE TRIGGER tg_icmstipis_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.icmstipis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: icmstipis
-- Otimização: Adicionar cláusula WHEN ao trigger tg_icmstipis_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_icmstipis_thor ON public.icmstipis;

CREATE TRIGGER tg_icmstipis_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.icmstipis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caraclotes
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caraclotes_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caraclotes_thor ON public.caraclotes;

CREATE TRIGGER tg_caraclotes_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.caraclotes
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lotes
-- Otimização: Adicionar cláusula WHEN ao trigger tg_lotes_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_lotes_thor ON public.lotes;

CREATE TRIGGER tg_lotes_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.lotes
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lotes
-- Otimização: Adicionar cláusula WHEN ao trigger tg_lotes_u
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_lotes_u ON public.lotes;

CREATE TRIGGER tg_lotes_u
  BEFORE UPDATE OF status, qtreserva, qtsaldo, qtliberado
  ON public.lotes
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.qtliberado IS DISTINCT FROM NEW.qtliberado
    OR OLD.qtsaldo IS DISTINCT FROM NEW.qtsaldo
  )
  EXECUTE FUNCTION public.ftg_lotes_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: clis
-- Otimização: Adicionar cláusula WHEN ao trigger tg_clis_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_clis_iut ON public.clis;

CREATE TRIGGER tg_clis_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.clis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: clis
-- Otimização: Adicionar cláusula WHEN ao trigger tg_clis_log
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_clis_log ON public.clis;

CREATE TRIGGER tg_clis_log
  BEFORE UPDATE OF dhupdate
  ON public.clis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
  )
  EXECUTE FUNCTION public.ftg_clis_log();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: clis
-- Otimização: Adicionar cláusula WHEN ao trigger tg_clis_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_clis_thor ON public.clis;

CREATE TRIGGER tg_clis_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.clis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: roms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_roms_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_roms_thor ON public.roms;

CREATE TRIGGER tg_roms_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.roms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: permetodos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_permetodos_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_permetodos_thor ON public.permetodos;

CREATE TRIGGER tg_permetodos_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.permetodos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: produtos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_produtos_historico
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_produtos_historico ON public.produtos;

CREATE TRIGGER tg_produtos_historico
  BEFORE UPDATE OF vrprecovenda, qtreposicao, dtcustohistorico, qtpontopedido, qtestoqueminimo, vrcustohistorico, vrcustobase, qtderepmin
  ON public.produtos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.vrprecovenda IS DISTINCT FROM NEW.vrprecovenda
    OR OLD.vrcustobase IS DISTINCT FROM NEW.vrcustobase
  )
  EXECUTE FUNCTION public.ftg_produtos_historico();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: produtos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_produtos_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_produtos_iut ON public.produtos;

CREATE TRIGGER tg_produtos_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.produtos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: produtos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_produtos_log
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_produtos_log ON public.produtos;

CREATE TRIGGER tg_produtos_log
  BEFORE UPDATE OF cdfabricante, cdbarra, cdproduto, cdcomercial, status, dsproduto, cdcficms, cdprodutobaixa
  ON public.produtos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.status IS DISTINCT FROM NEW.status
    OR OLD.cdproduto IS DISTINCT FROM NEW.cdproduto
  )
  EXECUTE FUNCTION public.ftg_produtos_log();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: produtos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_produtos_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_produtos_thor ON public.produtos;

CREATE TRIGGER tg_produtos_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.produtos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: produtos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_produtos_u
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_produtos_u ON public.produtos;

CREATE TRIGGER tg_produtos_u
  BEFORE UPDATE OF cdproduto, cdcontrolestoq
  ON public.produtos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.cdcontrolestoq IS DISTINCT FROM NEW.cdcontrolestoq
    OR OLD.cdproduto IS DISTINCT FROM NEW.cdproduto
  )
  EXECUTE FUNCTION public.ftg_produtos_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_ofs_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_ofs_thor ON public.ofs;

CREATE TRIGGER tg_ofs_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.ofs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracprods
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caracprods_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caracprods_thor ON public.caracprods;

CREATE TRIGGER tg_caracprods_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.caracprods
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: romsvens
-- Otimização: Adicionar cláusula WHEN ao trigger tg_romsvens_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_romsvens_iut ON public.romsvens;

CREATE TRIGGER tg_romsvens_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.romsvens
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cidades
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cidades_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cidades_iut ON public.cidades;

CREATE TRIGGER tg_cidades_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.cidades
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cidades
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cidades_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cidades_thor ON public.cidades;

CREATE TRIGGER tg_cidades_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.cidades
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: produtoxfornecs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_produtoxfornecs_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_produtoxfornecs_thor ON public.produtoxfornecs;

CREATE TRIGGER tg_produtoxfornecs_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.produtoxfornecs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: finalidadescfos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_finalidadescfos_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_finalidadescfos_iut ON public.finalidadescfos;

CREATE TRIGGER tg_finalidadescfos_iut
  BEFORE UPDATE OF sttransf, cdfinalidade, cdcfo, cdsticms
  ON public.finalidadescfos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.sttransf IS DISTINCT FROM NEW.sttransf
    OR OLD.sttransf IS DISTINCT FROM NEW.sttransf
  )
  EXECUTE FUNCTION public.ftg_thor_finalidadescfos_iu();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: finalidadescfos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_finalidadescfos_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_finalidadescfos_thor ON public.finalidadescfos;

CREATE TRIGGER tg_finalidadescfos_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.finalidadescfos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tabcd
-- Otimização: Adicionar cláusula WHEN ao trigger tg_tabcd_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_tabcd_thor ON public.tabcd;

CREATE TRIGGER tg_tabcd_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.tabcd
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: moedas
-- Otimização: Adicionar cláusula WHEN ao trigger tg_moedas_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_moedas_thor ON public.moedas;

CREATE TRIGGER tg_moedas_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.moedas
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cfos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cfos_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cfos_iut ON public.cfos;

CREATE TRIGGER tg_cfos_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.cfos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cfos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cfos_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cfos_thor ON public.cfos;

CREATE TRIGGER tg_cfos_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.cfos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caractabs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caracts_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caracts_thor ON public.caractabs;

CREATE TRIGGER tg_caracts_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.caractabs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tipis
-- Otimização: Adicionar cláusula WHEN ao trigger tg_tipis_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_tipis_thor ON public.tipis;

CREATE TRIGGER tg_tipis_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.tipis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: icms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_icms_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_icms_thor ON public.icms;

CREATE TRIGGER tg_icms_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.icms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tabservs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_tabservs_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_tabservs_thor ON public.tabservs;

CREATE TRIGGER tg_tabservs_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.tabservs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: similares
-- Otimização: Adicionar cláusula WHEN ao trigger tg_similares_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_similares_thor ON public.similares;

CREATE TRIGGER tg_similares_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.similares
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: finalidades
-- Otimização: Adicionar cláusula WHEN ao trigger tg_finalidades_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_finalidades_thor ON public.finalidades;

CREATE TRIGGER tg_finalidades_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.finalidades
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: statuscores
-- Otimização: Adicionar cláusula WHEN ao trigger tg_statuscores_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_statuscores_thor ON public.statuscores;

CREATE TRIGGER tg_statuscores_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.statuscores
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: clicon
-- Otimização: Adicionar cláusula WHEN ao trigger tg_clicon_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_clicon_thor ON public.clicon;

CREATE TRIGGER tg_clicon_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.clicon
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: forms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_forms_hists
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_forms_hists ON public.forms;

CREATE TRIGGER tg_forms_hists
  BEFORE UPDATE OF dhupdate
  ON public.forms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
  )
  EXECUTE FUNCTION public.ftg_forms_hists();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: forms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_forms_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_forms_thor ON public.forms;

CREATE TRIGGER tg_forms_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.forms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_dialocalmovs_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_dialocalmovs_thor ON public.dialocalmovs;

CREATE TRIGGER tg_dialocalmovs_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.dialocalmovs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_campos
-- Otimização: Adicionar cláusula WHEN ao trigger update_tela_campos_updated_at
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS update_tela_campos_updated_at ON public.tela_campos;

CREATE TRIGGER update_tela_campos_updated_at
  BEFORE UPDATE OF updated_at
  ON public.tela_campos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.updated_at IS DISTINCT FROM NEW.updated_at
  )
  EXECUTE FUNCTION public.update_updated_at_column();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: process
-- Otimização: Adicionar cláusula WHEN ao trigger tg_process_hists
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_process_hists ON public.process;

CREATE TRIGGER tg_process_hists
  BEFORE UPDATE OF dhupdate
  ON public.process
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
  )
  EXECUTE FUNCTION public.ftg_process_hists();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: process
-- Otimização: Adicionar cláusula WHEN ao trigger tg_process_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_process_thor ON public.process;

CREATE TRIGGER tg_process_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.process
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tela_permissions
-- Otimização: Adicionar cláusula WHEN ao trigger update_tela_permissions_updated_at
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS update_tela_permissions_updated_at ON public.tela_permissions;

CREATE TRIGGER update_tela_permissions_updated_at
  BEFORE UPDATE OF updated_at
  ON public.tela_permissions
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.updated_at IS DISTINCT FROM NEW.updated_at
  )
  EXECUTE FUNCTION public.update_updated_at_column();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaforms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_coringaforms_hists
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_coringaforms_hists ON public.coringaforms;

CREATE TRIGGER tg_coringaforms_hists
  BEFORE UPDATE OF dhupdate
  ON public.coringaforms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
  )
  EXECUTE FUNCTION public.ftg_coringaforms_hists();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaforms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_coringaforms_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_coringaforms_thor ON public.coringaforms;

CREATE TRIGGER tg_coringaforms_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.coringaforms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: sysmenu
-- Otimização: Adicionar cláusula WHEN ao trigger tg_sysmenu_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_sysmenu_thor ON public.sysmenu;

CREATE TRIGGER tg_sysmenu_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.sysmenu
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maquinasfinstx
-- Otimização: Adicionar cláusula WHEN ao trigger tg_maquinasfinstx_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_maquinasfinstx_thor ON public.maquinasfinstx;

CREATE TRIGGER tg_maquinasfinstx_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.maquinasfinstx
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: telas
-- Otimização: Adicionar cláusula WHEN ao trigger update_telas_updated_at
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS update_telas_updated_at ON public.telas;

CREATE TRIGGER update_telas_updated_at
  BEFORE UPDATE OF updated_at
  ON public.telas
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.updated_at IS DISTINCT FROM NEW.updated_at
  )
  EXECUTE FUNCTION public.update_updated_at_column();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cdpagsvens
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cdpagsvens_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cdpagsvens_thor ON public.cdpagsvens;

CREATE TRIGGER tg_cdpagsvens_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.cdpagsvens
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: motivoprods
-- Otimização: Adicionar cláusula WHEN ao trigger tg_motivoprods_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_motivoprods_thor ON public.motivoprods;

CREATE TRIGGER tg_motivoprods_thor
  BEFORE UPDATE OF cdmotivoprodreduz, versaolocal, dhupdate
  ON public.motivoprods
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.cdmotivoprodreduz IS DISTINCT FROM NEW.cdmotivoprodreduz
    OR OLD.cdmotivoprodreduz IS DISTINCT FROM NEW.cdmotivoprodreduz
  )
  EXECUTE FUNCTION public.ftg_motivoprods_i();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsprocess
-- Otimização: Adicionar cláusula WHEN ao trigger tg_ofsprocess_hists
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_ofsprocess_hists ON public.ofsprocess;

CREATE TRIGGER tg_ofsprocess_hists
  BEFORE UPDATE OF dhupdate
  ON public.ofsprocess
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
  )
  EXECUTE FUNCTION public.ftg_ofsprocess_hists();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsprocess
-- Otimização: Adicionar cláusula WHEN ao trigger tg_ofsprocess_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_ofsprocess_thor ON public.ofsprocess;

CREATE TRIGGER tg_ofsprocess_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.ofsprocess
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ctas
-- Otimização: Adicionar cláusula WHEN ao trigger tg_ctas_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_ctas_thor ON public.ctas;

CREATE TRIGGER tg_ctas_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.ctas
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: uccaduser
-- Otimização: Adicionar cláusula WHEN ao trigger tg_uccaduser_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_uccaduser_thor ON public.uccaduser;

CREATE TRIGGER tg_uccaduser_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.uccaduser
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais2
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfiscais2_iu
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfiscais2_iu ON public.nfiscais2;

CREATE TRIGGER tg_nfiscais2_iu
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.nfiscais2
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais2
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfiscais2_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfiscais2_thor ON public.nfiscais2;

CREATE TRIGGER tg_nfiscais2_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.nfiscais2
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais2
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfiscais_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfiscais_iut ON public.nfiscais2;

CREATE TRIGGER tg_nfiscais_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.nfiscais2
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tbcddocums
-- Otimização: Adicionar cláusula WHEN ao trigger tg_tbcddocums_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_tbcddocums_thor ON public.tbcddocums;

CREATE TRIGGER tg_tbcddocums_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.tbcddocums
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: paises
-- Otimização: Adicionar cláusula WHEN ao trigger tg_pais_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_pais_thor ON public.paises;

CREATE TRIGGER tg_pais_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.paises
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: paises
-- Otimização: Adicionar cláusula WHEN ao trigger tg_paises_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_paises_thor ON public.paises;

CREATE TRIGGER tg_paises_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.paises
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lins
-- Otimização: Adicionar cláusula WHEN ao trigger tg_lins_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_lins_iut ON public.lins;

CREATE TRIGGER tg_lins_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.lins
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lins
-- Otimização: Adicionar cláusula WHEN ao trigger tg_lins_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_lins_thor ON public.lins;

CREATE TRIGGER tg_lins_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.lins
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: elecustos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_elecustos_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_elecustos_iut ON public.elecustos;

CREATE TRIGGER tg_elecustos_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.elecustos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: elecustos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_elecustos_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_elecustos_thor ON public.elecustos;

CREATE TRIGGER tg_elecustos_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.elecustos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cdpags
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cdpags_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cdpags_thor ON public.cdpags;

CREATE TRIGGER tg_cdpags_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.cdpags
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaprocess
-- Otimização: Adicionar cláusula WHEN ao trigger tg_coringaprocess_hists
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_coringaprocess_hists ON public.coringaprocess;

CREATE TRIGGER tg_coringaprocess_hists
  BEFORE UPDATE OF dhupdate
  ON public.coringaprocess
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
  )
  EXECUTE FUNCTION public.ftg_coringaprocess_hists();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaprocess
-- Otimização: Adicionar cláusula WHEN ao trigger tg_coringaprocess_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_coringaprocess_thor ON public.coringaprocess;

CREATE TRIGGER tg_coringaprocess_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.coringaprocess
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: carts
-- Otimização: Adicionar cláusula WHEN ao trigger tg_carts_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_carts_iut ON public.carts;

CREATE TRIGGER tg_carts_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.carts
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: carts
-- Otimização: Adicionar cláusula WHEN ao trigger tg_carts_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_carts_thor ON public.carts;

CREATE TRIGGER tg_carts_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.carts
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maquinas
-- Otimização: Adicionar cláusula WHEN ao trigger tg_maquinas_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_maquinas_thor ON public.maquinas;

CREATE TRIGGER tg_maquinas_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.maquinas
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: scs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_scs_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_scs_thor ON public.scs;

CREATE TRIGGER tg_scs_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.scs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maqs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_maqs_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_maqs_thor ON public.maqs;

CREATE TRIGGER tg_maqs_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.maqs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: setors
-- Otimização: Adicionar cláusula WHEN ao trigger tg_setors_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_setors_thor ON public.setors;

CREATE TRIGGER tg_setors_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.setors
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: opers
-- Otimização: Adicionar cláusula WHEN ao trigger tg_opers_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_opers_thor ON public.opers;

CREATE TRIGGER tg_opers_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.opers
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fams
-- Otimização: Adicionar cláusula WHEN ao trigger tg_fams_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_fams_iut ON public.fams;

CREATE TRIGGER tg_fams_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.fams
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fams
-- Otimização: Adicionar cláusula WHEN ao trigger tg_fams_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_fams_thor ON public.fams;

CREATE TRIGGER tg_fams_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.fams
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cxdocs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cxdocs_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cxdocs_thor ON public.cxdocs;

CREATE TRIGGER tg_cxdocs_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.cxdocs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracts
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caracts_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caracts_thor ON public.caracts;

CREATE TRIGGER tg_caracts_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.caracts
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maquinasfins
-- Otimização: Adicionar cláusula WHEN ao trigger tg_maquinasfins_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_maquinasfins_thor ON public.maquinasfins;

CREATE TRIGGER tg_maquinasfins_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.maquinasfins
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracofsprocess
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caracofsprocess_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caracofsprocess_thor ON public.caracofsprocess;

CREATE TRIGGER tg_caracofsprocess_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.caracofsprocess
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracitpeds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caracitpeds_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caracitpeds_thor ON public.caracitpeds;

CREATE TRIGGER tg_caracitpeds_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.caracitpeds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: unids
-- Otimização: Adicionar cláusula WHEN ao trigger tg_unids_iut
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_unids_iut ON public.unids;

CREATE TRIGGER tg_unids_iut
  BEFORE UPDATE OF versaolocal, sttransf, dhupdate, versao
  ON public.unids
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versao IS DISTINCT FROM NEW.versao
  )
  EXECUTE FUNCTION public.ftg_iut();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: unids
-- Otimização: Adicionar cláusula WHEN ao trigger tg_unids_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_unids_thor ON public.unids;

CREATE TRIGGER tg_unids_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.unids
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracmodel
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caracmodel_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caracmodel_thor ON public.caracmodel;

CREATE TRIGGER tg_caracmodel_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.caracmodel
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: mercs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_mercs_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_mercs_thor ON public.mercs;

CREATE TRIGGER tg_mercs_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.mercs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cidadesnicks
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cidadesnicks_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cidadesnicks_thor ON public.cidadesnicks;

CREATE TRIGGER tg_cidadesnicks_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.cidadesnicks
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: pessoas
-- Otimização: Adicionar cláusula WHEN ao trigger tg_pessoas_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_pessoas_thor ON public.pessoas;

CREATE TRIGGER tg_pessoas_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.pessoas
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: sysfile
-- Otimização: Adicionar cláusula WHEN ao trigger tg_sysfile_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_sysfile_thor ON public.sysfile;

CREATE TRIGGER tg_sysfile_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.sysfile
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: metas
-- Otimização: Adicionar cláusula WHEN ao trigger tg_metas_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_metas_thor ON public.metas;

CREATE TRIGGER tg_metas_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.metas
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: pess
-- Otimização: Adicionar cláusula WHEN ao trigger tg_pess_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_pess_thor ON public.pess;

CREATE TRIGGER tg_pess_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.pess
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: productchannelsimages
-- Otimização: Adicionar cláusula WHEN ao trigger tg_productchannelsimages_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_productchannelsimages_thor ON public.productchannelsimages;

CREATE TRIGGER tg_productchannelsimages_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.productchannelsimages
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dis
-- Otimização: Adicionar cláusula WHEN ao trigger tg_dis_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_dis_thor ON public.dis;

CREATE TRIGGER tg_dis_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.dis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: aponts
-- Otimização: Adicionar cláusula WHEN ao trigger ft_aponts_u
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS ft_aponts_u ON public.aponts;

CREATE TRIGGER ft_aponts_u
  BEFORE UPDATE OF qtminutos
  ON public.aponts
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.qtminutos IS DISTINCT FROM NEW.qtminutos
    OR OLD.qtminutos IS DISTINCT FROM NEW.qtminutos
  )
  EXECUTE FUNCTION public.ftg_aponts_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: aponts
-- Otimização: Adicionar cláusula WHEN ao trigger tg_aponts_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_aponts_thor ON public.aponts;

CREATE TRIGGER tg_aponts_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.aponts
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: scits
-- Otimização: Adicionar cláusula WHEN ao trigger tg_scits_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_scits_thor ON public.scits;

CREATE TRIGGER tg_scits_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.scits
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: conscreds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_conscreds_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_conscreds_thor ON public.conscreds;

CREATE TRIGGER tg_conscreds_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.conscreds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: scitpeds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_scitpeds_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_scitpeds_thor ON public.scitpeds;

CREATE TRIGGER tg_scitpeds_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.scitpeds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itreps
-- Otimização: Adicionar cláusula WHEN ao trigger tg_itreps_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_itreps_thor ON public.itreps;

CREATE TRIGGER tg_itreps_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.itreps
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: formssimilaresclis
-- Otimização: Adicionar cláusula WHEN ao trigger tg_formssimilareslis_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_formssimilareslis_thor ON public.formssimilaresclis;

CREATE TRIGGER tg_formssimilareslis_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.formssimilaresclis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cardsvens
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cardsvens_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cardsvens_thor ON public.cardsvens;

CREATE TRIGGER tg_cardsvens_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.cardsvens
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: marcs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_marcs_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_marcs_thor ON public.marcs;

CREATE TRIGGER tg_marcs_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.marcs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ccustos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_ccustos_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_ccustos_thor ON public.ccustos;

CREATE TRIGGER tg_ccustos_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.ccustos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: comislinhasrepres
-- Otimização: Adicionar cláusula WHEN ao trigger tg_comislinhasrepres_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_comislinhasrepres_thor ON public.comislinhasrepres;

CREATE TRIGGER tg_comislinhasrepres_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.comislinhasrepres
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: formssimilaresworks
-- Otimização: Adicionar cláusula WHEN ao trigger tg_formssimilaresworks_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_formssimilaresworks_thor ON public.formssimilaresworks;

CREATE TRIGGER tg_formssimilaresworks_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.formssimilaresworks
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: formssimilares
-- Otimização: Adicionar cláusula WHEN ao trigger tg_formssimilares_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_formssimilares_thor ON public.formssimilares;

CREATE TRIGGER tg_formssimilares_thor
  BEFORE UPDATE OF versaolocal, dhupdate
  ON public.formssimilares
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.versaolocal IS DISTINCT FROM NEW.versaolocal
  )
  EXECUTE FUNCTION public.ftg_thor_u();


-- ============================================================
-- 🔵 BAIXO — Aplicar quando conveniente
-- ============================================================

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofs
-- Otimização: Criar índice parcial em ofs.status
-- Impacto: Índice menor no disco (apenas registros ativos), cabe melhor no shared_buffers, seq scan cai
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna
-- Verificar valores dominantes primeiro:
SELECT status, COUNT(*) FROM public.ofs
GROUP BY status ORDER BY COUNT(*) DESC LIMIT 10;

-- Criar índice parcial apenas para registros não-finalizados:
CREATE INDEX CONCURRENTLY IF NOT EXISTS
  idx_ofs_status_ativo
  ON public.ofs (status)
  WHERE status NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');

-- Após criar, verificar uso:
SELECT idx_scan FROM pg_stat_user_indexes
WHERE indexrelname = 'idx_ofs_status_ativo';


-- ============================================================
-- APÊNDICE: Replicação para múltiplos tenants
-- Para aplicar o mesmo script em outros schemas, use:
-- SET search_path TO tenant_XX, public;
-- ... (bloco da otimização) ...
-- RESET search_path;
-- ============================================================

-- Fim do arquivo — Projeto Galatea 2026