SELECT pg_get_functiondef(p.oid) 
FROM pg_proc p 
WHERE p.proname = 'ftg_itpeds_d';
