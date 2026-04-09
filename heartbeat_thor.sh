#!/bin/bash
# =============================================================================
# heartbeat_thor.sh
# Monitoramento de Backups via Telegram (Versão Bash/Curl)
# =============================================================================

TOKEN="8543771695:AAGyVg44E7rQIORst9wcSpFom9AHJqMqJ5M"
CHAT_ID="7564952411"
LOG_FILE="/srv/sdb/backup/backup_history.log"
DATE_NOW=$(date "+%d/%m/%Y %H:%M")
TODAY=$(date "+%d/%m/%Y")

# 1. Analisar logs das últimas 24h
OK_COUNT=$(grep "$TODAY" "$LOG_FILE" -A 10 | grep "Upload S3" | grep "SUCESSO" | wc -l)
ERR_COUNT=$(grep "$TODAY" "$LOG_FILE" -A 10 | grep -E "ERRO|FALHA|!!! ERRO NO UPLOAD !!!" | wc -l)
FAILED_DBS=$(grep "$TODAY" "$LOG_FILE" -B 5 | grep "BANCO:" | sort | uniq | while read line; do
    # Verifica se esse banco específico teve erro no bloco recente
    DB=$(echo $line | awk '{print $2}')
    if grep "$TODAY" "$LOG_FILE" -A 10 | grep "$DB" -A 10 | grep -qE "ERRO|FALHA"; then
        echo "$DB"
    fi
done)

# 2. Definir Status e Mensagem
if [ "$ERR_COUNT" -eq 0 ] && [ "$OK_COUNT" -gt 0 ]; then
    EMOJI="✅"
    RESUMO="Todos os $OK_COUNT backups foram concluídos com sucesso."
elif [ "$OK_COUNT" -eq 0 ] && [ "$ERR_COUNT" -eq 0 ]; then
    EMOJI="⚪"
    RESUMO="Nenhum backup processado hoje ($TODAY)."
else
    EMOJI="⚠️"
    RESUMO="Problemas detectados! $OK_COUNT OK, $ERR_COUNT Falhas."
fi

MESSAGE="$EMOJI *Heartbeat Thor: Relatório de Backup*
📅 Data: $DATE_NOW
📊 Resumo: $RESUMO"

if [ ! -z "$FAILED_DBS" ]; then
    MESSAGE="$MESSAGE

❌ *Falhas ou Atenção em:*
$FAILED_DBS"
fi

# 3. Enviar via Telegram
URL="https://api.telegram.org/bot$TOKEN/sendMessage"
curl -s -X POST "$URL" \
     -d chat_id="$CHAT_ID" \
     -d text="$MESSAGE" \
     -d parse_mode="Markdown" > /dev/null

echo "Heartbeat enviado: $RESUMO"
