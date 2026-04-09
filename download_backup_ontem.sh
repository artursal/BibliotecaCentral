#!/bin/sh
# =============================================================================
# download_backup_ontem.sh
# Baixa o backup de ontem do S3 para o diretório local
#
# Uso: ./download_backup_ontem.sh comfitasdb
# =============================================================================

DB=${1:-comfitasdb}

AWS="/usr/local/aws-cli/v2/current/bin/aws"
S3_BUCKET="s3://astecbackup"
BACKUP_DIR="/srv/sdb/backup"
DESTINO="$BACKUP_DIR/restore"

mkdir -p "$DESTINO"

# Mapa dia da semana → sufixo usado no backup
case $(date -d "yesterday" +%u) in
    1) DIA="seg" ;;
    2) DIA="ter" ;;
    3) DIA="qua" ;;
    4) DIA="qui" ;;
    5) DIA="sex" ;;
    6) DIA="sab" ;;
    7) DIA="dom" ;;
esac

ARQUIVO_S3="${DB}_${DIA}.backup.gz"
DESTINO_LOCAL="$DESTINO/$ARQUIVO_S3"

echo "================================================"
echo "  Download backup de ontem do S3"
echo "  Banco   : $DB"
echo "  Dia     : $(date -d 'yesterday' '+%d/%m/%Y') ($DIA)"
echo "  Arquivo : $ARQUIVO_S3"
echo "  Destino : $DESTINO_LOCAL"
echo "================================================"

# Verificar se o arquivo existe no S3 antes de baixar
$AWS s3 ls "${S3_BUCKET}/${ARQUIVO_S3}" > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "❌ Arquivo não encontrado no S3: ${S3_BUCKET}/${ARQUIVO_S3}"
    echo ""
    echo "Arquivos disponíveis no bucket:"
    $AWS s3 ls "${S3_BUCKET}/" | grep "$DB" | tail -10
    exit 1
fi

echo "Baixando..."
$AWS s3 cp "${S3_BUCKET}/${ARQUIVO_S3}" "$DESTINO_LOCAL"

if [ $? -eq 0 ]; then
    TAMANHO=$(du -sh "$DESTINO_LOCAL" | cut -f1)
    echo "✅ Download concluído: $DESTINO_LOCAL ($TAMANHO)"
    echo ""
    echo "Para restaurar (se necessário):"
    echo "  pigz -d $DESTINO_LOCAL"
    echo "  pg_restore -h 127.0.0.1 -p 5433 -U thor -d $DB ${DESTINO_LOCAL%.gz}"
else
    echo "❌ Erro no download."
    exit 1
fi
