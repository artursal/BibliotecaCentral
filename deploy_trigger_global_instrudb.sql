-- 1. Criar a nova função global com a lógica unificada e segura
CREATE OR REPLACE FUNCTION public.ftg_global()
RETURNS trigger AS $$
DECLARE
    j jsonb;
BEGIN
    -- Converte o registro para JSON para checagem segura de colunas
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

    -- 3. VERSAOLOCAL: Incremento universal seguro
    IF j ? 'versaolocal' THEN
        IF NEW.versaolocal IS NULL THEN
            NEW.versaolocal := 1;
        ELSE
            NEW.versaolocal := NEW.versaolocal + 1;
        END IF;
    END IF;

    -- 4. LOGICA GALATEA-SYNC (GDSE)
    IF j ? 'sttransf' THEN
        -- Garante versão inicial
        IF j ? 'versao' AND NEW.versao IS NULL THEN
            NEW.versao := 1;
        END IF;

        -- Controle de Eco (Anti-Loop)
        -- Se vier 'X' (do GDSE), vira 'N'
        -- Se vier qualquer outra coisa, vira 'S'
        IF NEW.sttransf = 'X' THEN
            NEW.sttransf := 'N';
        ELSE
            NEW.sttransf := 'S';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Migrar a tabela 'produtos' no instrudb como teste inicial
DROP TRIGGER IF EXISTS tg_produtos_thor ON public.produtos;
DROP TRIGGER IF EXISTS tg_produtos_iut ON public.produtos;

CREATE TRIGGER tg_produtos_global
    BEFORE INSERT OR UPDATE ON public.produtos
    FOR EACH ROW EXECUTE FUNCTION public.ftg_global();
