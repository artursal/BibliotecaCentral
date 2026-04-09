-- TESTE 1: Inserção com dhcriacao nulo
INSERT INTO public.produtos (cdproduto, dsproduto, sttransf) 
VALUES ('TESTE_01', 'PRODUTO TESTE TRIGGER GLOBAL', NULL)
RETURNING dhcriacao, dhupdate, versaolocal, versao, sttransf;

-- TESTE 2: Update comum
UPDATE public.produtos 
SET dsproduto = 'PRODUTO TESTE ALTERADO' 
WHERE cdproduto = 'TESTE_01'
RETURNING dhupdate, versaolocal, versao, sttransf;

-- TESTE 3: Update simulando GDSE (envio de 'X')
UPDATE public.produtos 
SET sttransf = 'X' 
WHERE cdproduto = 'TESTE_01'
RETURNING dhupdate, versaolocal, versao, sttransf;

-- Limpeza
DELETE FROM public.produtos WHERE cdproduto = 'TESTE_01';
