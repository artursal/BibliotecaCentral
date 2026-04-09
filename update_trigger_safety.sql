CREATE OR REPLACE FUNCTION public.ftg_itpeds_d()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
declare
   xstatus char(2);
begin
-- de exclusao 
   -- MODIFICACAO ANTIGRAVITY (2026-04-09): 
   -- Permitir exclusao de pedidos auxiliares (cnped < 0) sem verificação de status.
   -- Isso possibilita a purga de historico de 360 dias.
   IF old.cnped < 0 THEN
      return old;
   END IF;

   -- TRAVA ORIGINAL PARA PEDIDOS DE CLIENTES (cnped >= 0)
   select status into xstatus from peds where cnped = old.cnped;
   if xstatus <> '00' then
      insert into logins(cdfuncao) values ('DEBUG - erro inadmissivel ');
      RAISE EXCEPTION 'ERRO inadmissivel avisar o Artur';
   end if;

   return old;
end;
$function$;
