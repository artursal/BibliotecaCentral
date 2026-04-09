DO $$
DECLARE
    -- Parametros de Controle
    v_batch_size int := 5000;
    v_total_peds int;
    v_processed_peds int := 0;
    v_start_time timestamp := clock_timestamp();
    v_batch_start timestamp;
    
    -- IDs de Controle
    v_cnpeds bigint[];
BEGIN
    RAISE NOTICE '>>> [PURGA TAVARES] Iniciando Limpeza Minimalista (dhcriacao < 365 dias, status2 < 200)';

    -- 1. Criar tabela temporaria com os IDs candidatos
    DROP TABLE IF EXISTS tmp_peds_tavares;
    CREATE TEMP TABLE tmp_peds_tavares AS 
    SELECT cnped FROM public.peds 
    WHERE dhcriacao < (CURRENT_TIMESTAMP - INTERVAL '365 days')
      AND status2 = '200';
    
    CREATE INDEX idx_tmp_peds_tav_cnped ON tmp_peds_tavares(cnped);
    
    SELECT COUNT(*) INTO v_total_peds FROM tmp_peds_tavares;
    RAISE NOTICE '>>> [PURGA TAVARES] Total de Pedidos Detectados: %', v_total_peds;

    IF v_total_peds = 0 THEN
        RETURN;
    END IF;

    -- 2. DESATIVAR Gatilhos para permitir exclusão massiva
    RAISE NOTICE '    [SEGURANÇA] Desativando gatilhos temporariamente...';
    ALTER TABLE public.itpeds DISABLE TRIGGER ALL;
    ALTER TABLE public.worklogs DISABLE TRIGGER ALL;
    ALTER TABLE public.peds DISABLE TRIGGER ALL;

    -- 3. Loop de Processamento em Lotes (5.000)
    BEGIN
        WHILE v_processed_peds < v_total_peds LOOP
            v_batch_start := clock_timestamp();
            
            -- Pegar o proximo lote de Pedidos
            v_cnpeds := ARRAY(SELECT cnped FROM tmp_peds_tavares LIMIT v_batch_size OFFSET v_processed_peds);
            
            -- A. Limpeza de "Filhos" (itpeds e worklogs)
            DELETE FROM public.itpeds WHERE cnped = ANY(v_cnpeds);
            DELETE FROM public.worklogs WHERE cnped = ANY(v_cnpeds);

            -- B. Limpeza "Pai" (peds)
            DELETE FROM public.peds WHERE cnped = ANY(v_cnpeds);

            -- C. Controle de Progresso
            v_processed_peds := v_processed_peds + cardinality(v_cnpeds);
            
            RAISE NOTICE '    [LOTE] Processados: % / % (Tempo Lote: %)', 
                         v_processed_peds, v_total_peds, (clock_timestamp() - v_batch_start);
            
            -- Throttling (0.05s) para nao saturar o IOPS
            PERFORM pg_sleep(0.05); 
        END LOOP;
        
    EXCEPTION WHEN OTHERS THEN
        -- 4. REATIVAR Gatilhos em caso de erro interno
        ALTER TABLE public.peds ENABLE TRIGGER ALL;
        ALTER TABLE public.itpeds ENABLE TRIGGER ALL;
        ALTER TABLE public.worklogs ENABLE TRIGGER ALL;
        RAISE EXCEPTION 'Erro durante a purga: %', SQLERRM;
    END;

    -- 5. REATIVAR Gatilhos
    RAISE NOTICE '    [SEGURANÇA] Reativando gatilhos...';
    ALTER TABLE public.peds ENABLE TRIGGER ALL;
    ALTER TABLE public.itpeds ENABLE TRIGGER ALL;
    ALTER TABLE public.worklogs ENABLE TRIGGER ALL;

    RAISE NOTICE '>>> [PURGA TAVARES] Operação Concluída com Sucesso. Tempo Total: %', (clock_timestamp() - v_start_time);
END $$;
