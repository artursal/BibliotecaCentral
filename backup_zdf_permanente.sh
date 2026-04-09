#!/bin/sh
# =============================================================================
# backup_zdf_permanente.sh
# Faz backup permanente das tabelas ZDF antes do DROP
# Arquivo datado — nunca será sobrescrito pela rotação semanal
#
# Uso: ./backup_zdf_permanente.sh comfitasdb
# =============================================================================

DB=${1:-comfitasdb}

export PGUSER=thor
export PGPASSWORD=260918
PORTA=5433
BACKUP_DIR="/srv/sdb/backup"
AWS="/usr/local/aws-cli/v2/current/bin/aws"
S3_BUCKET="s3://astecbackup"
LOG_FILE="$BACKUP_DIR/backup_history.log"

DATESTAMP=$(date +%Y%m%d_%H%M)
ARQUIVO="$BACKUP_DIR/${DB}_ZDF_permanente_${DATESTAMP}.backup"

START_TIME=$(date +%s)

echo "====================================================" >> $LOG_FILE
echo "DATA: $(date '+%d/%m/%Y %H:%M:%S')" >> $LOG_FILE
echo "BANCO: $DB | TIPO: BACKUP PERMANENTE ZDF (pré-DROP)" >> $LOG_FILE

echo "Gerando dump das 49 tabelas ZDF (exceto zdftabelas)..."

pg_dump -h 127.0.0.1 -p $PORTA \
    -F c -Z 0 \
    -t zdfitnotam    \
    -t zdfnotam      \
    -t zdfatend      \
    -t zdfitatend    \
    -t zdfduplic     \
    -t zdfitem       \
    -t zdfpedido     \
    -t zdfrls        \
    -t zdfls         \
    -t zdfcptnotam   \
    -t zdfapnotam    \
    -t zdferrnotar   \
    -t zdfitpec      \
    -t zdfcptitnot   \
    -t zdfobsvenda   \
    -t zdforpag      \
    -t zdfcliente    \
    -t zdfcptitpec   \
    -t zdfpedcom     \
    -t zdfobsitem    \
    -t zdfobsorp     \
    -t zdfrlen       \
    -t zdflen        \
    -t zdfmaterial   \
    -t zdfobsdupl    \
    -t zdfobscom     \
    -t zdftransp     \
    -t zdfequivale   \
    -t zdfndebito    \
    -t zdfcptcli     \
    -t zdfcntrl      \
    -t zdfsyslocal   \
    -t zdfcdpag      \
    -t zdfobscli     \
    -t zdfprepec     \
    -t zdfitnotamxxx \
    -t zdfsysfile3   \
    -t zdfkardex     \
    -t zdfhistcb     \
    -t zdfnotar      \
    -t zdfvendedor   \
    -t zdficms       \
    -t zdfnotamxxx   \
    -t zdfsysfile    \
    -t zdfitnotar    \
    -t zdfzagf01     \
    -t zdfsysfilel   \
    -t zdflote       \
    -t zdfrastro     \
    -f "$ARQUIVO" $DB

if [ $? -ne 0 ]; then
    echo "ERRO: pg_dump falhou" >> $LOG_FILE
    exit 1
fi

echo "Comprimindo com pigz (8 cores)..."
pigz -p 8 "$ARQUIVO"

TAMANHO=$(du -sh "${ARQUIVO}.gz" | cut -f1)
echo "Arquivo: ${ARQUIVO}.gz ($TAMANHO)" >> $LOG_FILE

echo "Enviando para S3 (pasta /zdf-permanente/)..."
$AWS s3 cp "${ARQUIVO}.gz" "${S3_BUCKET}/zdf-permanente/"

if [ $? -eq 0 ]; then
    echo "Upload S3: SUCESSO — ${S3_BUCKET}/zdf-permanente/$(basename ${ARQUIVO}.gz)" >> $LOG_FILE
    rm -f "${ARQUIVO}.gz"
    echo ""
    echo "✅ Backup ZDF enviado para S3 com sucesso."
    echo "   Agora você pode executar: psql -h 127.0.0.1 -p $PORTA -d $DB -f drop_tabelas_zdf.sql"
else
    echo "Upload S3: !!! ERRO NO UPLOAD !!!" >> $LOG_FILE
    echo "❌ Erro no upload. Arquivo local preservado: ${ARQUIVO}.gz"
    exit 1
fi

END_TIME=$(date +%s)
ELAPSED=$((END_TIME - START_TIME))
echo "Duração: $((ELAPSED / 60))m $((ELAPSED % 60))s" >> $LOG_FILE
echo "====================================================" >> $LOG_FILE
