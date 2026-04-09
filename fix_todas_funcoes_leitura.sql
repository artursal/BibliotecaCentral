DO $$ 
DECLARE
    r RECORD;
    cnt INT := 0;
BEGIN
    FOR r IN (
        SELECT p.proname, pg_get_function_identity_arguments(p.oid) as args
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace 
        WHERE n.nspname = 'public' 
          AND p.provolatile = 'v'
          AND p.prokind = 'f'
          AND p.prosrc NOT ILIKE '%UPDATE%' 
          AND p.prosrc NOT ILIKE '%INSERT%' 
          AND p.prosrc NOT ILIKE '%DELETE%'
          AND p.prosrc NOT ILIKE '%TRUNCATE%'
          AND p.prosrc NOT ILIKE '%nextval%'
          AND p.proname NOT ILIKE '%nextval%'
          AND p.proname NOT IN (
              'getaaaammddhhmmss', 'getaaaammdd', 'thor_calc_ultimo_data_util', 
              'calc_prox_data_util', 'thor_prox_data_util', 'thor_calc_prox_data_util',
              'pg_stat_statements_reset', 'pg_stat_statements_info', 'pg_stat_statements'
          )
    ) LOOP
        BEGIN
            EXECUTE format('ALTER FUNCTION public.%I(%s) STABLE PARALLEL SAFE;', r.proname, r.args);
            cnt := cnt + 1;
        EXCEPTION WHEN others THEN
            RAISE NOTICE 'Erro ao alterar a função %: %', r.proname, SQLERRM;
        END;
    END LOOP;
    RAISE NOTICE '==== SUCESSO: % assinaturas convertidas para STABLE PARALLEL SAFE ====', cnt;
END $$;
