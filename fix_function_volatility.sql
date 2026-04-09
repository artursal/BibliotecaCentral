-- ============================================================================
-- SCRIPT 1: ALTER FUNCTION — Corrigir volatilidade das funções de saldo
-- Seguro: ambas só fazem SELECT em diaprods/dwdiaprods (sem DML)
-- Aplicar APÓS backup e em horário de baixo movimento
-- ============================================================================

-- thor_getqtsaldofinal — 2 sobrecargas (com e sem parâmetro dwid)
ALTER FUNCTION public.thor_getqtsaldofinal(character varying, date, character) STABLE PARALLEL SAFE;
ALTER FUNCTION public.thor_getqtsaldofinal(character varying, date, character, smallint) STABLE PARALLEL SAFE;

-- thor_getqtsaldoinicial — 2 sobrecargas
ALTER FUNCTION public.thor_getqtsaldoinicial(character varying, date, character) STABLE PARALLEL SAFE;
ALTER FUNCTION public.thor_getqtsaldoinicial(character varying, date, character, smallint) STABLE PARALLEL SAFE;

-- Verificação após aplicar:
SELECT proname,
       CASE provolatile WHEN 's' THEN '✅ STABLE' WHEN 'v' THEN '🔴 VOLATILE' END AS vol,
       CASE proparallel WHEN 's' THEN '✅ SAFE'   WHEN 'u' THEN '⚠ UNSAFE'   END AS par
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND p.proname IN ('thor_getqtsaldoinicial', 'thor_getqtsaldofinal')
ORDER BY proname;
