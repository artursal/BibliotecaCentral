#!/bin/sh
# =============================================================================
# fix_funcoes_todos.sh
# Aplica ALTER FUNCTION STABLE em todos os 32 bancos ativos
# =============================================================================

PORTA=5433
export PGUSER=thor
export PGPASSWORD=260918
LOG="/srv/sdb/backup/fix_funcoes.log"

BANCOS="agondb aragondb arbeitdb asapdb bluemgcadb bluespspdb brlight
brlightexexdb brlightmgexdb brlightpbaldb brlightspspdb comfitasdb
dogessodb dragondb ecotechdb eletrocampdb eragondb juncaodb mercadaodb
multinstdb palomadb rbcomerciodb rbmaisdb rmbikeshopdb rogeriodb
solutionce solutionsp sulcompdb tavaresdb tecfluxdb tecfluxtestedb tiffanydb"

echo "INÍCIO: $(date)" >> $LOG

for DB in $BANCOS; do
    psql -h 127.0.0.1 -p $PORTA -d "$DB" -c "SELECT 1" > /dev/null 2>&1
    if [ $? -ne 0 ]; then
        echo "[$DB] PULADO" >> $LOG
        continue
    fi

    psql -h 127.0.0.1 -p $PORTA -d "$DB" << 'SQL' >> $LOG 2>&1
-- Só altera se a função existe E está VOLATILE
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN
        SELECT p.oid, p.proname, pg_get_function_identity_arguments(p.oid) AS args
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.proname IN ('thor_getqtsaldoinicial', 'thor_getqtsaldofinal')
          AND p.provolatile = 'v'   -- só altera se ainda VOLATILE
    LOOP
        EXECUTE format(
            'ALTER FUNCTION public.%I(%s) STABLE PARALLEL SAFE',
            r.proname, r.args
        );
        RAISE NOTICE 'Alterado: %.%(%)', 'public', r.proname, r.args;
    END LOOP;
END$$;
SQL

    echo "[$DB] OK" >> $LOG
done

echo "FIM: $(date)" >> $LOG
echo "✅ Concluído. Log: $LOG"
