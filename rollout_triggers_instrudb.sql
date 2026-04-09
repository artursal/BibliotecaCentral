-- 1. Refinar a Função Global (Ajuste de inicialização de versão 0 -> 1)
CREATE OR REPLACE FUNCTION public.ftg_global()
RETURNS trigger AS $$
DECLARE
    j jsonb;
BEGIN
    j := to_jsonb(NEW);

    -- 1. DHUPDATE: Sempre atualiza se a coluna existir
    IF j ? 'dhupdate' THEN
        NEW.dhupdate := now();
    END IF;

    -- 2. DHCRIACAO: Preenche no INSERT se estiver vazio
    IF TG_OP = 'INSERT' AND j ? 'dhcriacao' THEN
        IF NEW.dhcriacao IS NULL THEN
            NEW.dhcriacao := now();
        END IF;
    END IF;

    -- 3. VERSAOLOCAL: Incremento universal seguro (Zera se for nulo ou zero)
    IF j ? 'versaolocal' THEN
        IF NEW.versaolocal IS NULL OR NEW.versaolocal = 0 THEN
            NEW.versaolocal := 1;
        ELSE
            NEW.versaolocal := NEW.versaolocal + 1;
        END IF;
    END IF;

    -- 4. LOGICA GALATEA-SYNC (GDSE)
    IF j ? 'sttransf' THEN
        -- Inicialização da Versão (Corrigido: se for 0 ou NULL, começa em 1)
        IF j ? 'versao' THEN
            IF NEW.versao IS NULL OR NEW.versao = 0 THEN
                NEW.versao := 1;
            END IF;
        END IF;

        -- Controle de Eco (Anti-Loop) do Galatea-Sync
        IF NEW.sttransf = 'X' THEN
            NEW.sttransf := 'N';
        ELSE
            NEW.sttransf := 'S';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Bloco de Migração Massiva (instrudb)
-- Este script localiza todos os gatilhos antigos e substitui pelo Global
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN (
        SELECT DISTINCT event_object_table as tabela, trigger_name as gatilho
        FROM information_schema.triggers
        WHERE event_object_schema = 'public'
        AND (action_statement LIKE '%ftg_thor_u%' OR action_statement LIKE '%ftg_iut%')
    )
    LOOP
        -- Remove o gatilho antigo de forma segura
        EXECUTE 'DROP TRIGGER IF EXISTS ' || quote_ident(r.gatilho) || ' ON public.' || quote_ident(r.tabela);
        
        -- Cria o novo gatilho global consolidado se ainda não existir
        IF NOT EXISTS (
            SELECT 1 FROM pg_trigger 
            WHERE tgname = 'tg_' || r.tabela || '_global'
            AND tgrelid = ('public.' || quote_ident(r.tabela))::regclass
        ) THEN
            EXECUTE 'CREATE TRIGGER ' || quote_ident('tg_' || r.tabela || '_global') || 
                    ' BEFORE INSERT OR UPDATE ON public.' || quote_ident(r.tabela) || 
                    ' FOR EACH ROW EXECUTE FUNCTION public.ftg_global();';
        END IF;
    END LOOP;
END $$;
