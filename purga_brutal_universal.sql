DO $$
DECLARE
    -- Parametros de Controle
    v_batch_size int := 5000;
    v_dias_corte int := 360;
    v_total_peds int;
    v_processed_peds int := 0;
    v_start_time timestamp := clock_timestamp();
    v_batch_start timestamp;
    
    -- IDs de Controle
    v_cnpeds bigint[];
    v_cnitpeds bigint[];
BEGIN
    RAISE NOTICE '>>> [PURGA] Iniciando Limpeza de Pedidos (cnped < 0, idade > % dias)', v_dias_corte;

    -- 1. Criar tabela temporaria com os IDs candidatos (Isolamento)
    DROP TABLE IF EXISTS tmp_peds_del;
    CREATE TEMP TABLE tmp_peds_del AS 
    SELECT cnped FROM public.peds 
    WHERE cnped < 0 
      AND dtpedido < (CURRENT_DATE - v_dias_corte * INTERVAL '1 day');
    
    CREATE INDEX idx_tmp_peds_del_cnped ON tmp_peds_del(cnped);
    
    SELECT COUNT(*) INTO v_total_peds FROM tmp_peds_del;
    RAISE NOTICE '>>> [PURGA] Total de Pedidos Detectados: %', v_total_peds;

    IF v_total_peds = 0 THEN
        RETURN;
    END IF;

    -- 2. Loop de Processamento em Blocos
    WHILE v_processed_peds < v_total_peds LOOP
        v_batch_start := clock_timestamp();
        
        -- Pegar o proximo lote de Pedidos
        v_cnpeds := ARRAY(SELECT cnped FROM tmp_peds_del LIMIT v_batch_size OFFSET v_processed_peds);
        
        -- Pegar os itens vinculados a estes pedidos
        v_cnitpeds := ARRAY(SELECT cnitped FROM public.itpeds WHERE cnped = ANY(v_cnpeds));

        -- A. Limpeza de "Netos" (Vinculados ao ITEM)
        IF cardinality(v_cnitpeds) > 0 THEN
            IF EXISTS (SELECT 1 FROM pg_tables WHERE tablename = 'caracitpeds' AND schemaname = 'public') THEN
                DELETE FROM public.caracitpeds WHERE cnitped = ANY(v_cnitpeds);
            END IF;
            
            IF EXISTS (SELECT 1 FROM pg_tables WHERE tablename = 'comsxvens' AND schemaname = 'public') THEN
                DELETE FROM public.comsxvens WHERE cnitpedven = ANY(v_cnitpeds);
            END IF;
            
            IF EXISTS (SELECT 1 FROM pg_tables WHERE tablename = 'coringaforms' AND schemaname = 'public') THEN
                EXECUTE 'DELETE FROM public.coringaforms WHERE cnitped = ANY($1)' USING v_cnitpeds;
            END IF;
            
            IF EXISTS (SELECT 1 FROM pg_tables WHERE tablename = 'coringaprocess' AND schemaname = 'public') THEN
                EXECUTE 'DELETE FROM public.coringaprocess WHERE cnitped = ANY($1)' USING v_cnitpeds;
            END IF;
            
            IF EXISTS (SELECT 1 FROM pg_tables WHERE tablename = 'scitpeds' AND schemaname = 'public') THEN
                DELETE FROM public.scitpeds WHERE cnitped = ANY(v_cnitpeds);
            END IF;
        END IF;

        -- B. Limpeza de "Filhos" (Vinculados ao PEDIDO)
        IF EXISTS (SELECT 1 FROM pg_tables WHERE tablename = 'itpeds' AND schemaname = 'public') THEN
            DELETE FROM public.itpeds WHERE cnped = ANY(v_cnpeds);
        END IF;
        
        IF EXISTS (SELECT 1 FROM pg_tables WHERE tablename = 'pedsvens' AND schemaname = 'public') THEN
            DELETE FROM public.pedsvens WHERE cnped = ANY(v_cnpeds);
        END IF;

        -- C. Limpeza de Logs e Auditoria
        IF EXISTS (SELECT 1 FROM pg_tables WHERE tablename = 'pedslogs' AND schemaname = 'public') THEN
            DELETE FROM public.pedslogs WHERE cnped = ANY(v_cnpeds);
        END IF;
        
        IF EXISTS (SELECT 1 FROM pg_tables WHERE tablename = 'worklogs' AND schemaname = 'public') THEN
            DELETE FROM public.worklogs WHERE cnped = ANY(v_cnpeds);
        END IF;
        
        IF EXISTS (SELECT 1 FROM pg_tables WHERE tablename = 'itpedslogs' AND schemaname = 'public') THEN
            EXECUTE 'DELETE FROM public.itpedslogs WHERE cnped = ANY($1)' USING v_cnpeds;
        ELSIF EXISTS (SELECT 1 FROM pg_tables WHERE tablename = 'itpedslog' AND schemaname = 'public') THEN
            EXECUTE 'DELETE FROM public.itpedslog WHERE cnped = ANY($1)' USING v_cnpeds;
        END IF;

        -- D. Limpeza Raiz (O Pedido)
        IF EXISTS (SELECT 1 FROM pg_tables WHERE tablename = 'peds' AND schemaname = 'public') THEN
            DELETE FROM public.peds WHERE cnped = ANY(v_cnpeds);
        END IF;

        -- E. Controle de Progresso
        v_processed_peds := v_processed_peds + cardinality(v_cnpeds);
        
        RAISE NOTICE '    [LOTE] Processados: % / % (Tempo Lote: %)', 
                     v_processed_peds, v_total_peds, (clock_timestamp() - v_batch_start);
        
        -- Throttling leve para nao saturar o IOPS
        PERFORM pg_sleep(0.05); 
    END LOOP;

    RAISE NOTICE '>>> [PURGA] Finalizado com SUCESSO. Tempo Total: %', (clock_timestamp() - v_start_time);
END $$;
