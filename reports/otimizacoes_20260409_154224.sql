-- ============================================================
--  PROJETO GALATEA 2026 — Script de Otimizações
--  Gerado em: 09/04/2026 15:42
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
-- Schema: public  |  Objeto: nfiscais
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.nfiscais;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.nfiscais WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Revisar e remover índices desnecessários para aumentar HOT updates
-- Impacto: Reduz WAL e I/O por UPDATE; melhora throughput de escrita
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Ver índices desta tabela com idx_scan = 0:
SELECT indexrelname, idx_scan, pg_size_pretty(pg_relation_size(indexrelid))
FROM pg_stat_user_indexes
WHERE relname = 'nfiscais'
  AND schemaname = 'public'
ORDER BY idx_scan ASC;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Avaliar verticalização (split de tabela)
-- Impacto: Reduz tamanho de página, melhora cache hit rate e seq scan cost
-- -- [REVISAR POR TENANT — ajustar schema conforme necessário]
--
-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):
-- Exemplo conceitual — requer análise dos campos de negócio:
-- CREATE TABLE public.nfiscais_ext AS
--   SELECT id, col_rara1, col_rara2 FROM public.nfiscais;
-- (Não aplicar sem validação com o código Java)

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
-- Schema: public  |  Objeto: icmstipislog
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.icmstipislog;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.icmstipislog WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: matsaldo
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.matsaldo;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.matsaldo WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: tipislog
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.tipislog;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.tipislog WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: nfiscaisctes
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.nfiscaisctes;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.nfiscaisctes WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: equivaleclientes
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.equivaleclientes;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.equivaleclientes WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: similares
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.similares;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.similares WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: icms
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.icms;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.icms WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: ofsforms
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.ofsforms;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.ofsforms WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: tela_permissions
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.tela_permissions;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.tela_permissions WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: tela_campos
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.tela_campos;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.tela_campos WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: coringaforms
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.coringaforms;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.coringaforms WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: zdftabelas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.zdftabelas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.zdftabelas WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: cdpagsvens
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cdpagsvens;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cdpagsvens WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: motivoprods
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.motivoprods;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.motivoprods WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: locais
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.locais;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.locais WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: ctas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.ctas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.ctas WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: paises
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.paises;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.paises WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: dwpsimplesfaturamento
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.dwpsimplesfaturamento;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.dwpsimplesfaturamento WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: maqs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.maqs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.maqs WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: opers
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.opers;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.opers WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: maquinas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.maquinas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.maquinas WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: cxcaixas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cxcaixas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cxcaixas WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: bancosdados
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.bancosdados;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.bancosdados WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: sysfile
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.sysfile;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.sysfile WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: alembic_version
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.alembic_version;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.alembic_version WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: pessoas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.pessoas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.pessoas WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: nfiscaisvols
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.nfiscaisvols;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.nfiscaisvols WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: tipoprodutos
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.tipoprodutos;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.tipoprodutos WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: cidadesnicks
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cidadesnicks;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cidadesnicks WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: funcoes
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.funcoes;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.funcoes WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: dis
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.dis;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.dis WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: scitpeds
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.scitpeds;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.scitpeds WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: obras
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.obras;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.obras WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: pess
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.pess;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.pess WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: docs
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.docs;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.docs WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: itreps
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.itreps;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.itreps WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: processhists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.processhists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.processhists WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: comsxvens
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.comsxvens;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.comsxvens WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: columnsorder
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.columnsorder;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.columnsorder WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: scits
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.scits;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.scits WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: users
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.users;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.users WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: junf10
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.junf10;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.junf10 WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: calendariossetors
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.calendariossetors;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.calendariossetors WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: cardsvens
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cardsvens;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cardsvens WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: formssimilares
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.formssimilares;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.formssimilares WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: xcnlote
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.xcnlote;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.xcnlote WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: ofsformshists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.ofsformshists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.ofsformshists WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: pedsvens
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.pedsvens;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.pedsvens WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: nfiscaisregs5x
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.nfiscaisregs5x;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.nfiscaisregs5x WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: caracprodshists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.caracprodshists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.caracprodshists WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: cnae
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cnae;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cnae WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: ccustos
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.ccustos;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.ccustos WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: nmces
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.nmces;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.nmces WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: uspers
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.uspers;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.uspers WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: msysconf
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.msysconf;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.msysconf WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: funpers
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.funpers;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.funpers WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: caracofsprocesshists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.caracofsprocesshists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.caracofsprocesshists WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: cofins
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.cofins;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.cofins WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: uclog
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.uclog;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.uclog WHERE <coluna_filtro> = <valor>;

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
-- Schema: public  |  Objeto: calendariosmaquinas
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.calendariosmaquinas;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.calendariosmaquinas WHERE <coluna_filtro> = <valor>;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracmodelhists
-- Otimização: ANALYZE imediato para atualizar estatísticas do planner
-- Impacto: O planner passa a usar índices em vez de seq scan
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
ANALYZE public.caracmodelhists;

-- Verificar se o planner agora usa índice:
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM public.caracmodelhists WHERE <coluna_filtro> = <valor>;


-- ============================================================
-- 🟠 ALTO — Aplicar no próximo ciclo de manutenção
-- ============================================================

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
-- Impacto: Economiza 2208 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('fins'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fins_k_cncxtrans_saida;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fins
-- Otimização: Remover índice inútil: fins_dtemi
-- Impacto: Economiza 1800 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('fins'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.fins_dtemi;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fins
-- Otimização: Remover índice inútil: fins_k_nrcorp
-- Impacto: Economiza 1696 kB em disco e reduz WAL por INSERT/UPDATE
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
-- Impacto: Economiza 3096 kB em disco e reduz WAL por INSERT/UPDATE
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
-- Impacto: Economiza 2224 kB em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('nfiscais'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.nfiscais_k1;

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
-- Schema: public  |  Objeto: lotes
-- Otimização: Remover índice inútil: lotes_k2h
-- Impacto: Economiza 5712 kB em disco e reduz WAL por INSERT/UPDATE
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
-- Impacto: Economiza 224 kB em disco e reduz WAL por INSERT/UPDATE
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
-- Otimização: Remover índice redundante: dialocalmovs_cdlocal
-- Impacto: Economiza 8192 bytes e reduz IO em escritas
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- `dialocalmovs_k_cdlocal_produto_lote` já cobre as colunas de `dialocalmovs_cdlocal`
DROP INDEX CONCURRENTLY IF EXISTS public.dialocalmovs_cdlocal;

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
-- Schema: public  |  Objeto: kardexs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_kardexs_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_kardexs_global ON public.kardexs;

CREATE TRIGGER tg_kardexs_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.kardexs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
-- Schema: public  |  Objeto: nfiscais
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfiscais_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfiscais_global ON public.nfiscais;

CREATE TRIGGER tg_nfiscais_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.nfiscais
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
  BEFORE UPDATE OF innotapropria, dtnota, dtref, status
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
  BEFORE UPDATE OF natureza, cdconta, cdsinal, codigodc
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
-- Otimização: Adicionar cláusula WHEN ao trigger tg_itroms_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_itroms_global ON public.itroms;

CREATE TRIGGER tg_itroms_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.itroms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
-- Otimização: Adicionar cláusula WHEN ao trigger tg_itroms_u
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_itroms_u ON public.itroms;

CREATE TRIGGER tg_itroms_u
  BEFORE UPDATE OF cdproduto, cnrom, cnnota, tpestoque, qtde, cnlote, cnitrom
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
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfiscaisvens_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfiscaisvens_global ON public.nfiscaisvens;

CREATE TRIGGER tg_nfiscaisvens_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.nfiscaisvens
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cntrl_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cntrl_global ON public.cntrl;

CREATE TRIGGER tg_cntrl_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.cntrl
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
  BEFORE UPDATE OF dtpagto, cdoperador, dttrans, cdtptrans, status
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
-- Otimização: Adicionar cláusula WHEN ao trigger tg_ofsforms_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_ofsforms_global ON public.ofsforms;

CREATE TRIGGER tg_ofsforms_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.ofsforms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
  BEFORE UPDATE OF cdprodutoc, qtrequisitado, qttotform, cnlote, inreservadolote, qtencerrado, qtsaldo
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
-- Otimização: Remover índice inútil: itpeds_cnitpedorigem
-- Impacto: Economiza 3312 kB em disco e reduz WAL por INSERT/UPDATE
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
-- Impacto: Economiza 9224 kB em disco e reduz WAL por INSERT/UPDATE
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
-- Otimização: Remover índice redundante: ofsforms_kcnos
-- Impacto: Economiza 8192 bytes e reduz IO em escritas
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- `ofsforms_k2h` já cobre as colunas de `ofsforms_kcnos`
DROP INDEX CONCURRENTLY IF EXISTS public.ofsforms_kcnos;

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsforms
-- Otimização: Remover índice redundante: ofsforms_kcnos
-- Impacto: Economiza 8192 bytes e reduz IO em escritas
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- `ofsforms_k1h` já cobre as colunas de `ofsforms_kcnos`
DROP INDEX CONCURRENTLY IF EXISTS public.ofsforms_kcnos;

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
-- Schema: public  |  Objeto: lprecostemps
-- Otimização: Remover índice inútil: lprecostemps_k2
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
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
-- Impacto: Economiza 8192 bytes em disco e reduz WAL por INSERT/UPDATE
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- Verificar antes: idx_scan pode ser 0 por reset recente de stats
-- Confirmar com: SELECT pg_stat_reset_single_table_counters('lprecostemps'::regclass);
-- Aguardar pelo menos 1 semana de carga normal antes de dropar.

-- CONCURRENTLY evita lock exclusivo na tabela:
DROP INDEX CONCURRENTLY IF EXISTS public.lprecostemps_k1;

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
-- Schema: public  |  Objeto: logins
-- Otimização: Adicionar cláusula WHEN ao trigger tg_logins_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_logins_global ON public.logins;

CREATE TRIGGER tg_logins_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.logins
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: worklogs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_worklogs_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_worklogs_global ON public.worklogs;

CREATE TRIGGER tg_worklogs_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.worklogs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfes
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfes_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfes_global ON public.nfes;

CREATE TRIGGER tg_nfes_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.nfes
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: outrosxmls
-- Otimização: Adicionar cláusula WHEN ao trigger tg_outrosxmls_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_outrosxmls_global ON public.outrosxmls;

CREATE TRIGGER tg_outrosxmls_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.outrosxmls
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itpeds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_itpeds_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_itpeds_global ON public.itpeds;

CREATE TRIGGER tg_itpeds_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.itpeds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
  BEFORE UPDATE OF qtdesep, qtde, dhupdate, qtencerrado, qtsaldo, qtdefat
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
-- Otimização: Adicionar cláusula WHEN ao trigger tg_fins_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_fins_global ON public.fins;

CREATE TRIGGER tg_fins_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.fins
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
  BEFORE UPDATE OF dtpagto, cdcartoriginal, status, dhupdate, cdcontaoriginal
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
-- Otimização: Adicionar cláusula WHEN ao trigger tg_itnfiscais_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_itnfiscais_global ON public.itnfiscais;

CREATE TRIGGER tg_itnfiscais_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.itnfiscais
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: peds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_peds_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_peds_global ON public.peds;

CREATE TRIGGER tg_peds_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.peds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
  BEFORE UPDATE OF qtsaldopedido, status2, cnped, vrmaterial, vrmaterialf, incancel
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
-- Otimização: Adicionar cláusula WHEN ao trigger tg_conts_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_conts_global ON public.conts;

CREATE TRIGGER tg_conts_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.conts
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: diaprods
-- Otimização: Adicionar cláusula WHEN ao trigger tg_diaprods_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_diaprods_global ON public.diaprods;

CREATE TRIGGER tg_diaprods_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.diaprods
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: docums
-- Otimização: Adicionar cláusula WHEN ao trigger tg_docums_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_docums_global ON public.docums;

CREATE TRIGGER tg_docums_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.docums
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: icmstipis
-- Otimização: Adicionar cláusula WHEN ao trigger tg_icmstipis_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_icmstipis_global ON public.icmstipis;

CREATE TRIGGER tg_icmstipis_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.icmstipis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caraclotes
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caraclotes_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caraclotes_global ON public.caraclotes;

CREATE TRIGGER tg_caraclotes_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.caraclotes
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lotes
-- Otimização: Adicionar cláusula WHEN ao trigger tg_lotes_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_lotes_global ON public.lotes;

CREATE TRIGGER tg_lotes_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.lotes
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
  BEFORE UPDATE OF qtsaldo, qtliberado, qtreserva, status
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
-- Otimização: Adicionar cláusula WHEN ao trigger tg_clis_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_clis_global ON public.clis;

CREATE TRIGGER tg_clis_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.clis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
-- Schema: public  |  Objeto: roms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_roms_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_roms_global ON public.roms;

CREATE TRIGGER tg_roms_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.roms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: permetodos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_permetodos_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_permetodos_global ON public.permetodos;

CREATE TRIGGER tg_permetodos_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.permetodos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: produtos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_produtos_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_produtos_global ON public.produtos;

CREATE TRIGGER tg_produtos_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.produtos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
  BEFORE UPDATE OF vrcustobase, qtestoqueminimo, qtpontopedido, qtderepmin, vrcustohistorico, vrprecovenda, qtreposicao, dtcustohistorico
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
-- Otimização: Adicionar cláusula WHEN ao trigger tg_produtos_log
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_produtos_log ON public.produtos;

CREATE TRIGGER tg_produtos_log
  BEFORE UPDATE OF cdfabricante, cdbarra, cdproduto, cdprodutobaixa, dsproduto, status, cdcficms, cdcomercial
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
-- Otimização: Adicionar cláusula WHEN ao trigger tg_ofs_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_ofs_global ON public.ofs;

CREATE TRIGGER tg_ofs_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.ofs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracprods
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caracprods_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caracprods_global ON public.caracprods;

CREATE TRIGGER tg_caracprods_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.caracprods
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: romsvens
-- Otimização: Adicionar cláusula WHEN ao trigger tg_romsvens_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_romsvens_global ON public.romsvens;

CREATE TRIGGER tg_romsvens_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.romsvens
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cidades
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cidades_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cidades_global ON public.cidades;

CREATE TRIGGER tg_cidades_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.cidades
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: produtoxfornecs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_produtoxfornecs_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_produtoxfornecs_global ON public.produtoxfornecs;

CREATE TRIGGER tg_produtoxfornecs_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.produtoxfornecs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: finalidadescfos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_finalidadescfos_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_finalidadescfos_global ON public.finalidadescfos;

CREATE TRIGGER tg_finalidadescfos_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.finalidadescfos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
  BEFORE UPDATE OF sttransf, cdsticms, cdcfo, cdfinalidade
  ON public.finalidadescfos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.sttransf IS DISTINCT FROM NEW.sttransf
    OR OLD.sttransf IS DISTINCT FROM NEW.sttransf
  )
  EXECUTE FUNCTION public.ftg_thor_finalidadescfos_iu();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tabcd
-- Otimização: Adicionar cláusula WHEN ao trigger tg_tabcd_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_tabcd_global ON public.tabcd;

CREATE TRIGGER tg_tabcd_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.tabcd
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: moedas
-- Otimização: Adicionar cláusula WHEN ao trigger tg_moedas_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_moedas_global ON public.moedas;

CREATE TRIGGER tg_moedas_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.moedas
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cfos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cfos_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cfos_global ON public.cfos;

CREATE TRIGGER tg_cfos_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.cfos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tipis
-- Otimização: Adicionar cláusula WHEN ao trigger tg_tipis_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_tipis_global ON public.tipis;

CREATE TRIGGER tg_tipis_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.tipis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caractabs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caractabs_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caractabs_global ON public.caractabs;

CREATE TRIGGER tg_caractabs_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.caractabs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: finalidades
-- Otimização: Adicionar cláusula WHEN ao trigger tg_finalidades_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_finalidades_global ON public.finalidades;

CREATE TRIGGER tg_finalidades_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.finalidades
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: similares
-- Otimização: Adicionar cláusula WHEN ao trigger tg_similares_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_similares_global ON public.similares;

CREATE TRIGGER tg_similares_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.similares
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tabservs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_tabservs_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_tabservs_global ON public.tabservs;

CREATE TRIGGER tg_tabservs_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.tabservs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: icms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_icms_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_icms_global ON public.icms;

CREATE TRIGGER tg_icms_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.icms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: statuscores
-- Otimização: Adicionar cláusula WHEN ao trigger tg_statuscores_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_statuscores_global ON public.statuscores;

CREATE TRIGGER tg_statuscores_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.statuscores
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: clicon
-- Otimização: Adicionar cláusula WHEN ao trigger tg_clicon_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_clicon_global ON public.clicon;

CREATE TRIGGER tg_clicon_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.clicon
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: forms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_forms_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_forms_global ON public.forms;

CREATE TRIGGER tg_forms_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.forms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
-- Schema: public  |  Objeto: sysmenu
-- Otimização: Adicionar cláusula WHEN ao trigger tg_sysmenu_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_sysmenu_global ON public.sysmenu;

CREATE TRIGGER tg_sysmenu_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.sysmenu
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dialocalmovs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_dialocalmovs_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_dialocalmovs_global ON public.dialocalmovs;

CREATE TRIGGER tg_dialocalmovs_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.dialocalmovs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
-- Schema: public  |  Objeto: process
-- Otimização: Adicionar cláusula WHEN ao trigger tg_process_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_process_global ON public.process;

CREATE TRIGGER tg_process_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.process
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
-- Schema: public  |  Objeto: coringaforms
-- Otimização: Adicionar cláusula WHEN ao trigger tg_coringaforms_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_coringaforms_global ON public.coringaforms;

CREATE TRIGGER tg_coringaforms_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.coringaforms
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
-- Schema: public  |  Objeto: maquinasfinstx
-- Otimização: Adicionar cláusula WHEN ao trigger tg_maquinasfinstx_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_maquinasfinstx_global ON public.maquinasfinstx;

CREATE TRIGGER tg_maquinasfinstx_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.maquinasfinstx
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cdpagsvens
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cdpagsvens_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cdpagsvens_global ON public.cdpagsvens;

CREATE TRIGGER tg_cdpagsvens_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.cdpagsvens
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ofsprocess
-- Otimização: Adicionar cláusula WHEN ao trigger tg_ofsprocess_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_ofsprocess_global ON public.ofsprocess;

CREATE TRIGGER tg_ofsprocess_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.ofsprocess
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
-- Schema: public  |  Objeto: motivoprods
-- Otimização: Adicionar cláusula WHEN ao trigger tg_motivoprods_thor
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_motivoprods_thor ON public.motivoprods;

CREATE TRIGGER tg_motivoprods_thor
  BEFORE UPDATE OF dhupdate, versaolocal, cdmotivoprodreduz
  ON public.motivoprods
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.cdmotivoprodreduz IS DISTINCT FROM NEW.cdmotivoprodreduz
    OR OLD.cdmotivoprodreduz IS DISTINCT FROM NEW.cdmotivoprodreduz
  )
  EXECUTE FUNCTION public.ftg_motivoprods_i();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: tbcddocums
-- Otimização: Adicionar cláusula WHEN ao trigger tg_tbcddocums_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_tbcddocums_global ON public.tbcddocums;

CREATE TRIGGER tg_tbcddocums_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.tbcddocums
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: uccaduser
-- Otimização: Adicionar cláusula WHEN ao trigger tg_uccaduser_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_uccaduser_global ON public.uccaduser;

CREATE TRIGGER tg_uccaduser_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.uccaduser
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: nfiscais2
-- Otimização: Adicionar cláusula WHEN ao trigger tg_nfiscais2_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_nfiscais2_global ON public.nfiscais2;

CREATE TRIGGER tg_nfiscais2_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.nfiscais2
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ctas
-- Otimização: Adicionar cláusula WHEN ao trigger tg_ctas_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_ctas_global ON public.ctas;

CREATE TRIGGER tg_ctas_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.ctas
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: paises
-- Otimização: Adicionar cláusula WHEN ao trigger tg_paises_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_paises_global ON public.paises;

CREATE TRIGGER tg_paises_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.paises
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: scs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_scs_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_scs_global ON public.scs;

CREATE TRIGGER tg_scs_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.scs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: carts
-- Otimização: Adicionar cláusula WHEN ao trigger tg_carts_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_carts_global ON public.carts;

CREATE TRIGGER tg_carts_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.carts
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maqs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_maqs_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_maqs_global ON public.maqs;

CREATE TRIGGER tg_maqs_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.maqs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cdpags
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cdpags_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cdpags_global ON public.cdpags;

CREATE TRIGGER tg_cdpags_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.cdpags
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: lins
-- Otimização: Adicionar cláusula WHEN ao trigger tg_lins_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_lins_global ON public.lins;

CREATE TRIGGER tg_lins_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.lins
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: elecustos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_elecustos_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_elecustos_global ON public.elecustos;

CREATE TRIGGER tg_elecustos_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.elecustos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: opers
-- Otimização: Adicionar cláusula WHEN ao trigger tg_opers_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_opers_global ON public.opers;

CREATE TRIGGER tg_opers_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.opers
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: setors
-- Otimização: Adicionar cláusula WHEN ao trigger tg_setors_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_setors_global ON public.setors;

CREATE TRIGGER tg_setors_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.setors
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maquinas
-- Otimização: Adicionar cláusula WHEN ao trigger tg_maquinas_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_maquinas_global ON public.maquinas;

CREATE TRIGGER tg_maquinas_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.maquinas
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: coringaprocess
-- Otimização: Adicionar cláusula WHEN ao trigger tg_coringaprocess_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_coringaprocess_global ON public.coringaprocess;

CREATE TRIGGER tg_coringaprocess_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.coringaprocess
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
-- Schema: public  |  Objeto: sysfile
-- Otimização: Adicionar cláusula WHEN ao trigger tg_sysfile_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_sysfile_global ON public.sysfile;

CREATE TRIGGER tg_sysfile_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.sysfile
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: fams
-- Otimização: Adicionar cláusula WHEN ao trigger tg_fams_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_fams_global ON public.fams;

CREATE TRIGGER tg_fams_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.fams
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: pessoas
-- Otimização: Adicionar cláusula WHEN ao trigger tg_pessoas_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_pessoas_global ON public.pessoas;

CREATE TRIGGER tg_pessoas_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.pessoas
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cxdocs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cxdocs_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cxdocs_global ON public.cxdocs;

CREATE TRIGGER tg_cxdocs_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.cxdocs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracts
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caracts_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caracts_global ON public.caracts;

CREATE TRIGGER tg_caracts_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.caracts
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: maquinasfins
-- Otimização: Adicionar cláusula WHEN ao trigger tg_maquinasfins_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_maquinasfins_global ON public.maquinasfins;

CREATE TRIGGER tg_maquinasfins_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.maquinasfins
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: unids
-- Otimização: Adicionar cláusula WHEN ao trigger tg_unids_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_unids_global ON public.unids;

CREATE TRIGGER tg_unids_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.unids
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: metas
-- Otimização: Adicionar cláusula WHEN ao trigger tg_metas_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_metas_global ON public.metas;

CREATE TRIGGER tg_metas_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.metas
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracofsprocess
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caracofsprocess_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caracofsprocess_global ON public.caracofsprocess;

CREATE TRIGGER tg_caracofsprocess_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.caracofsprocess
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracitpeds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caracitpeds_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caracitpeds_global ON public.caracitpeds;

CREATE TRIGGER tg_caracitpeds_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.caracitpeds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: caracmodel
-- Otimização: Adicionar cláusula WHEN ao trigger tg_caracmodel_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_caracmodel_global ON public.caracmodel;

CREATE TRIGGER tg_caracmodel_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.caracmodel
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: mercs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_mercs_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_mercs_global ON public.mercs;

CREATE TRIGGER tg_mercs_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.mercs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cidadesnicks
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cidadesnicks_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cidadesnicks_global ON public.cidadesnicks;

CREATE TRIGGER tg_cidadesnicks_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.cidadesnicks
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: productchannelsimages
-- Otimização: Adicionar cláusula WHEN ao trigger tg_productchannelsimages_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_productchannelsimages_global ON public.productchannelsimages;

CREATE TRIGGER tg_productchannelsimages_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.productchannelsimages
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: dis
-- Otimização: Adicionar cláusula WHEN ao trigger tg_dis_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_dis_global ON public.dis;

CREATE TRIGGER tg_dis_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.dis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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
-- Otimização: Adicionar cláusula WHEN ao trigger tg_aponts_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_aponts_global ON public.aponts;

CREATE TRIGGER tg_aponts_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.aponts
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: scitpeds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_scitpeds_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_scitpeds_global ON public.scitpeds;

CREATE TRIGGER tg_scitpeds_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.scitpeds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: pess
-- Otimização: Adicionar cláusula WHEN ao trigger tg_pess_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_pess_global ON public.pess;

CREATE TRIGGER tg_pess_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.pess
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: itreps
-- Otimização: Adicionar cláusula WHEN ao trigger tg_itreps_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_itreps_global ON public.itreps;

CREATE TRIGGER tg_itreps_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.itreps
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: conscreds
-- Otimização: Adicionar cláusula WHEN ao trigger tg_conscreds_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_conscreds_global ON public.conscreds;

CREATE TRIGGER tg_conscreds_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.conscreds
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: formssimilaresclis
-- Otimização: Adicionar cláusula WHEN ao trigger tg_formssimilaresclis_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_formssimilaresclis_global ON public.formssimilaresclis;

CREATE TRIGGER tg_formssimilaresclis_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.formssimilaresclis
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: scits
-- Otimização: Adicionar cláusula WHEN ao trigger tg_scits_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_scits_global ON public.scits;

CREATE TRIGGER tg_scits_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.scits
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: formssimilaresworks
-- Otimização: Adicionar cláusula WHEN ao trigger tg_formssimilaresworks_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_formssimilaresworks_global ON public.formssimilaresworks;

CREATE TRIGGER tg_formssimilaresworks_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.formssimilaresworks
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: comislinhasrepres
-- Otimização: Adicionar cláusula WHEN ao trigger tg_comislinhasrepres_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_comislinhasrepres_global ON public.comislinhasrepres;

CREATE TRIGGER tg_comislinhasrepres_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.comislinhasrepres
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: cardsvens
-- Otimização: Adicionar cláusula WHEN ao trigger tg_cardsvens_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_cardsvens_global ON public.cardsvens;

CREATE TRIGGER tg_cardsvens_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.cardsvens
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: formssimilares
-- Otimização: Adicionar cláusula WHEN ao trigger tg_formssimilares_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_formssimilares_global ON public.formssimilares;

CREATE TRIGGER tg_formssimilares_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.formssimilares
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: ccustos
-- Otimização: Adicionar cláusula WHEN ao trigger tg_ccustos_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_ccustos_global ON public.ccustos;

CREATE TRIGGER tg_ccustos_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.ccustos
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

-- ──────────────────────────────────────────────────────
-- Schema: public  |  Objeto: marcs
-- Otimização: Adicionar cláusula WHEN ao trigger tg_marcs_global
-- Impacto: Elimina execuções desnecessárias da função quando colunas irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.
-- -- [SEGURO PARA TODOS OS TENANTS — aplicar identicamente nos 35 schemas]
--
-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.
-- Ajustar a lista de colunas conforme o que a função realmente processa:

DROP TRIGGER IF EXISTS tg_marcs_global ON public.marcs;

CREATE TRIGGER tg_marcs_global
  BEFORE UPDATE OF dhupdate, versaolocal, dhcriacao
  ON public.marcs
  FOR EACH ROW
  WHEN (
    -- Listar apenas as colunas que a função realmente usa:
    OLD.dhupdate IS DISTINCT FROM NEW.dhupdate
    OR OLD.dhcriacao IS DISTINCT FROM NEW.dhcriacao
  )
  EXECUTE FUNCTION public.ftg_global();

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