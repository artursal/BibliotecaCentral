-- Vamos criar um produto de teste real no Armazém piloto
INSERT INTO public.produtos (cdproduto, dsproduto, sttransf) 
VALUES ('PILOTO_TEST_01', 'TESTE DE TRIGGER GLOBAL ARMAZ', 'X')
RETURNING dsproduto, sttransf, versaolocal, dhcriacao, dhupdate;

-- Deletar para nao sujar a base do cliente
DELETE FROM public.produtos WHERE cdproduto = 'PILOTO_TEST_01';
