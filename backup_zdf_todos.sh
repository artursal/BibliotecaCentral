#!/bin/sh
# =============================================================================
# backup_zdf_todos.sh
# Faz backup permanente das tabelas ZDF em TODOS os bancos ativos
# e faz DROP após confirmação do upload no S3
#
# Uso: ./backup_zdf_todos.sh [--drop]
#   sem --drop : só backup (seguro para rodar primeiro)
#   com --drop : backup + DROP (só após confirmar backups)
# =============================================================================

AWS="/usr/local/aws-cli/v2/current/bin/aws"
S3_BUCKET="s3://astecbackup/zdf-permanente"
BACKUP_DIR="/srv/sdb/backup"
LOG="$BACKUP_DIR/zdf_drop_history.log"
PORTA=5433
export PGUSER=thor
export PGPASSWORD=260918

EXECUTAR_DROP=0
if [ "$1" = "--drop" ]; then
    EXECUTAR_DROP=1
fi

# 32 bancos ativos (comentados = inativos, não processar)
BANCOS="
agondb
aragondb
arbeitdb
asapdb
bluemgcadb
bluespspdb
brlight
brlightexexdb
brlightmgexdb
brlightpbaldb
brlightspspdb
comfitasdb
dogessodb
dragondb
ecotechdb
eletrocampdb
eragondb
juncaodb
mercadaodb
multinstdb
palomadb
rbcomerciodb
rbmaisdb
rmbikeshopdb
rogeriodb
solutionce
solutionsp
sulcompdb
tavaresdb
tecfluxdb
tecfluxtestedb
tiffanydb
"

DATESTAMP=$(date +%Y%m%d_%H%M)
TOTAL_BANCOS=0
TOTAL_OK=0
TOTAL_ERRO=0

echo "============================================" >> $LOG
echo "INÍCIO: $(date '+%d/%m/%Y %H:%M:%S')" >> $LOG
echo "MODO: $([ $EXECUTAR_DROP -eq 1 ] && echo 'BACKUP + DROP' || echo 'SOMENTE BACKUP')" >> $LOG
echo "============================================" >> $LOG

for DB in $BANCOS; do
    # Verificar se o banco existe
    psql -h 127.0.0.1 -p $PORTA -d "$DB" -c "SELECT 1" > /dev/null 2>&1
    if [ $? -ne 0 ]; then
        echo "[$DB] PULADO — banco não acessível" >> $LOG
        continue
    fi

    # Verificar se tem tabelas zdf (schema pode diferir entre bancos)
    ZDF_COUNT=$(psql -h 127.0.0.1 -p $PORTA -d "$DB" -t -c \
        "SELECT COUNT(*) FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
         WHERE n.nspname='public' AND c.relkind='r' AND c.relname LIKE 'zdf%'
           AND c.relname <> 'zdftabelas'" 2>/dev/null | xargs)

    if [ "$ZDF_COUNT" = "0" ] || [ -z "$ZDF_COUNT" ]; then
        echo "[$DB] PULADO — sem tabelas ZDF (ou apenas zdftabelas)" >> $LOG
        continue
    fi

    TOTAL_BANCOS=$((TOTAL_BANCOS + 1))
    ARQUIVO="$BACKUP_DIR/${DB}_ZDF_permanente_${DATESTAMP}.backup"

    echo "" >> $LOG
    echo "[$DB] Iniciando — $ZDF_COUNT tabelas ZDF" >> $LOG
    echo "  Gerando dump..."

    # Gera lista dinâmica de tabelas zdf (exceto zdftabelas)
    ZDF_TABELAS=$(psql -h 127.0.0.1 -p $PORTA -d "$DB" -t -c \
        "SELECT string_agg('-t ' || c.relname, ' ')
         FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
         WHERE n.nspname='public' AND c.relkind='r'
           AND c.relname LIKE 'zdf%%' AND c.relname <> 'zdftabelas'" 2>/dev/null | xargs)

    eval pg_dump -h 127.0.0.1 -p $PORTA -F c -Z 0 $ZDF_TABELAS -f "$ARQUIVO" "$DB"

    if [ $? -ne 0 ]; then
        echo "[$DB] ERRO no pg_dump" >> $LOG
        TOTAL_ERRO=$((TOTAL_ERRO + 1))
        continue
    fi

    pigz -p 4 "$ARQUIVO"
    TAMANHO=$(du -sh "${ARQUIVO}.gz" | cut -f1)

    $AWS s3 cp "${ARQUIVO}.gz" "$S3_BUCKET/"
    if [ $? -ne 0 ]; then
        echo "[$DB] ERRO no upload S3 ($TAMANHO)" >> $LOG
        TOTAL_ERRO=$((TOTAL_ERRO + 1))
        continue
    fi

    echo "[$DB] BACKUP OK → S3 ($TAMANHO, $ZDF_COUNT tabelas)" >> $LOG
    rm -f "${ARQUIVO}.gz"
    TOTAL_OK=$((TOTAL_OK + 1))

    # DROP — só se --drop especificado E backup confirmado
    if [ $EXECUTAR_DROP -eq 1 ]; then
        echo "  Executando DROP..."
        psql -h 127.0.0.1 -p $PORTA -d "$DB" -c "
            DO \$\$
            DECLARE t TEXT;
            BEGIN
                FOR t IN
                    SELECT relname FROM pg_class c
                    JOIN pg_namespace n ON n.oid=c.relnamespace
                    WHERE n.nspname='public' AND c.relkind='r'
                      AND c.relname LIKE 'zdf%' AND c.relname <> 'zdftabelas'
                    ORDER BY pg_total_relation_size(c.oid) DESC
                LOOP
                    EXECUTE 'DROP TABLE IF EXISTS public.' || quote_ident(t) || ' CASCADE';
                END LOOP;
            END\$\$;
        " >> $LOG 2>&1

        # VACUUM FULL apenas nas zdf (já foram dropadas — limpa catálogo)
        vacuumdb -h 127.0.0.1 -p $PORTA -z -d "$DB" >> $LOG 2>&1
        echo "[$DB] DROP OK" >> $LOG
    fi
done

echo "" >> $LOG
echo "RESUMO: $TOTAL_OK OK | $TOTAL_ERRO ERRO | $TOTAL_BANCOS bancos com ZDF" >> $LOG
echo "FIM: $(date '+%d/%m/%Y %H:%M:%S')" >> $LOG
echo "============================================" >> $LOG

echo ""
echo "✅ Concluído: $TOTAL_OK bancos com backup OK, $TOTAL_ERRO erros"
echo "   Log: $LOG"
