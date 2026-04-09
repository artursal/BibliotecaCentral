-- ============================================================================
-- SCRIPT 2: DROP das tabelas ZDF (exceto zdftabelas)
-- 49 tabelas · 0.51 GB liberados após VACUUM FULL
--
-- PRÉ-REQUISITOS OBRIGATÓRIOS:
--   1. pg_dump das tabelas zdf (backup permanente):
--      pg_dump -h thor.aas.eti.br -p 5433 -U thor -d comfitasdb \
--              -t "zdf*" --no-owner --no-acl \
--              -f backup_permanente_zdf_$(date +%Y%m%d).sql
--
--   2. Confirmar backup antes de executar este script
-- ============================================================================

-- Maiores primeiro (libera espaço mais rápido em caso de interrupção)
DROP TABLE IF EXISTS public.zdfitnotam    CASCADE;  -- 85 MB   · 259.149 linhas
DROP TABLE IF EXISTS public.zdfnotam      CASCADE;  -- 64 MB   · 155.642 linhas
DROP TABLE IF EXISTS public.zdfatend      CASCADE;  -- 49 MB   · 103.616 linhas
DROP TABLE IF EXISTS public.zdfitatend    CASCADE;  -- 40 MB   · 158.559 linhas
DROP TABLE IF EXISTS public.zdfduplic     CASCADE;  -- 34 MB   · 117.833 linhas
DROP TABLE IF EXISTS public.zdfitem       CASCADE;  -- 33 MB   ·  93.160 linhas
DROP TABLE IF EXISTS public.zdfpedido     CASCADE;  -- 25 MB   ·  65.101 linhas
DROP TABLE IF EXISTS public.zdfrls        CASCADE;  -- 25 MB   ·  81.929 linhas
DROP TABLE IF EXISTS public.zdfls         CASCADE;  -- 22 MB   ·  81.934 linhas
DROP TABLE IF EXISTS public.zdfcptnotam   CASCADE;  -- 22 MB   · 123.914 linhas
DROP TABLE IF EXISTS public.zdfapnotam    CASCADE;  -- 18 MB   · 101.022 linhas
DROP TABLE IF EXISTS public.zdferrnotar   CASCADE;  -- 16 MB   ·  83.954 linhas
DROP TABLE IF EXISTS public.zdfitpec      CASCADE;  -- 15 MB   ·  52.794 linhas
DROP TABLE IF EXISTS public.zdfcptitnot   CASCADE;  -- 14 MB   ·  98.450 linhas
DROP TABLE IF EXISTS public.zdfobsvenda   CASCADE;  -- 11 MB   ·  62.420 linhas
DROP TABLE IF EXISTS public.zdforpag      CASCADE;  -- 10 MB   ·  28.963 linhas
DROP TABLE IF EXISTS public.zdfcliente    CASCADE;  -- 9,1 MB  ·  12.586 linhas
DROP TABLE IF EXISTS public.zdfcptitpec   CASCADE;  -- 6,3 MB  ·  51.966 linhas
DROP TABLE IF EXISTS public.zdfpedcom     CASCADE;  -- 5,6 MB  ·  20.570 linhas
DROP TABLE IF EXISTS public.zdfobsitem    CASCADE;  -- 4,1 MB  ·  24.518 linhas
DROP TABLE IF EXISTS public.zdfobsorp     CASCADE;  -- 3,4 MB  ·  26.243 linhas
DROP TABLE IF EXISTS public.zdfrlen       CASCADE;  -- 1,9 MB  ·   7.387 linhas
DROP TABLE IF EXISTS public.zdflen        CASCADE;  -- 1,9 MB  ·   7.376 linhas
DROP TABLE IF EXISTS public.zdfmaterial   CASCADE;  -- 1,3 MB  ·   1.790 linhas
DROP TABLE IF EXISTS public.zdfobsdupl    CASCADE;  -- 1,0 MB  ·   6.082 linhas
DROP TABLE IF EXISTS public.zdfobscom     CASCADE;  -- 832 kB  ·   4.236 linhas
DROP TABLE IF EXISTS public.zdftransp     CASCADE;  -- 608 kB  ·   1.547 linhas
DROP TABLE IF EXISTS public.zdfequivale   CASCADE;  -- 296 kB  ·   1.063 linhas
DROP TABLE IF EXISTS public.zdfndebito    CASCADE;  -- 232 kB  ·     798 linhas
DROP TABLE IF EXISTS public.zdfcptcli     CASCADE;  -- 152 kB  ·     601 linhas
DROP TABLE IF EXISTS public.zdfcntrl      CASCADE;  --  72 kB  ·       2 linhas
DROP TABLE IF EXISTS public.zdfsyslocal   CASCADE;  --  56 kB  ·       2 linhas
DROP TABLE IF EXISTS public.zdfcdpag      CASCADE;  --  56 kB  ·      79 linhas
DROP TABLE IF EXISTS public.zdfobscli     CASCADE;  --  56 kB  ·      26 linhas
-- zdftabelas                             PRESERVADA conforme solicitado
DROP TABLE IF EXISTS public.zdfprepec     CASCADE;  --  56 kB  ·       6 linhas
DROP TABLE IF EXISTS public.zdfitnotamxxx CASCADE;  --  48 kB  ·       0 linhas
DROP TABLE IF EXISTS public.zdfsysfile3   CASCADE;  --  48 kB  ·     133 linhas
DROP TABLE IF EXISTS public.zdfkardex     CASCADE;  --  48 kB  ·       0 linhas
DROP TABLE IF EXISTS public.zdfhistcb     CASCADE;  --  40 kB  ·     137 linhas
DROP TABLE IF EXISTS public.zdfnotar      CASCADE;  --  40 kB  ·       0 linhas
DROP TABLE IF EXISTS public.zdfvendedor   CASCADE;  --  40 kB  ·      28 linhas
DROP TABLE IF EXISTS public.zdficms       CASCADE;  --  40 kB  ·      47 linhas
DROP TABLE IF EXISTS public.zdfnotamxxx   CASCADE;  --  40 kB  ·       0 linhas
DROP TABLE IF EXISTS public.zdfsysfile    CASCADE;  --  32 kB  ·       1 linhas
DROP TABLE IF EXISTS public.zdfitnotar    CASCADE;  --  32 kB  ·       0 linhas
DROP TABLE IF EXISTS public.zdfzagf01     CASCADE;  --  24 kB  ·       0 linhas
DROP TABLE IF EXISTS public.zdfsysfilel   CASCADE;  --  24 kB  ·       1 linhas
DROP TABLE IF EXISTS public.zdflote       CASCADE;  --  16 kB  ·       0 linhas
DROP TABLE IF EXISTS public.zdfrastro     CASCADE;  --  16 kB  ·       0 linhas

-- ============================================================================
-- APÓS O DROP: recuperar espaço no disco
-- ============================================================================
VACUUM FULL ANALYZE;

-- Confirmar espaço recuperado:
SELECT pg_size_pretty(pg_database_size('comfitasdb')) AS tamanho_banco_atual;
