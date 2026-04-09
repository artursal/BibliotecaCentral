SELECT pg_get_functiondef(oid) 
FROM pg_proc 
WHERE proname IN ('ftg_thor_u', 'ftg_iut');
