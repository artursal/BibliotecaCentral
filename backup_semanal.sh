#!/bin/sh
# =============================================================================
# backup_semanal.sh
# Manutenção + Backup semanal de um banco PostgreSQL
#
# Uso: ./backup_semanal.sh <banco> <dia>
#   $1 = Nome do banco       (ex: comfitasdb)
#   $2 = Dia da semana       (ex: seg, ter, qua, qui, sex)
#
# Fluxo:
#   1. Limpeza SQL: manutencao_diaria_otimizada.sql  (logins/worklogs/nfiscaiserrors)
#   2. Limpeza SQL: acertodiaprods.sql               (saldos/diaprods — lógica separada)
#   3. Limpeza SQL: purga_brutal_universal.sql       (pedidos auxiliares antigos)
#   4. VACUUM FULL cirúrgico: apenas 3 tabelas com DELETE massivo
#   5. vacuumdb -z -j 4: vacuum concorrente nas demais (sem lock global)
#   6. pg_dump + pigz + upload S3
# =============================================================================

# ── Parâmetros ────────────────────────────────────────────────────────────────
DB="$1"
DIA="$2"

if [ -z "$DB" ] || [ -z "$DIA" ]; then
    echo "Uso: $0 <banco> <dia>"
    echo "     Ex: $0 comfitasdb seg"
    exit 1
fi

# ── Configurações ─────────────────────────────────────────────────────────────
export PGUSER=thor
export PGPASSWORD=260918
PORTA=5433
BACKUP_DIR="/srv/sdb/backup"
DIVERSOS="/srv/sdb/diversos"
LOG_FILE="$BACKUP_DIR/backup_history.log"
ARQUIVO_BASE="$BACKUP_DIR/${DB}_${DIA}.backup"
AWS="/usr/local/aws-cli/v2/current/bin/aws"
S3_BUCKET="s3://astecbackup"

START_TIME=$(date +%s)

# ── Início do log ─────────────────────────────────────────────────────────────
echo "====================================================" >> "$LOG_FILE"
echo "DATA: $(date '+%d/%m/%Y %H:%M:%S')  DIA: $DIA" >> "$LOG_FILE"
echo "BANCO: $DB" >> "$LOG_FILE"

# ── 1. Tamanho inicial ────────────────────────────────────────────────────────
DB_SIZE_BEFORE=$(psql -h 127.0.0.1 -p "$PORTA" -t \
    -c "SELECT pg_size_pretty(pg_database_size('$DB'))" | xargs)
echo "Tamanho inicial: $DB_SIZE_BEFORE" >> "$LOG_FILE"

# ── 2. Limpeza SQL — logins / worklogs / nfiscaiserrors ──────────────────────
echo "Rodando manutencao_diaria_otimizada.sql..."
psql -h 127.0.0.1 -p "$PORTA" "$DB" \
    < "$DIVERSOS/manutencao_diaria_otimizada.sql" >> "$LOG_FILE" 2>&1

# ── 3. Limpeza SQL — acertodiaprods (saldos, lógica independente) ─────────────
echo "Rodando acertodiaprods.sql..."
psql -h 127.0.0.1 -p "$PORTA" "$DB" \
    < "$DIVERSOS/acertodiaprods.sql" >> "$LOG_FILE" 2>&1

# ── 4. Limpeza SQL — Purga de Pedidos Negativos (> 360 dias) ──────────────────
echo "Rodando purga_brutal_universal.sql..."
psql -h 127.0.0.1 -p "$PORTA" "$DB" \
    < "$DIVERSOS/purga_brutal_universal.sql" >> "$LOG_FILE" 2>&1

# ── 5. VACUUM FULL cirúrgico — apenas as 3 tabelas com DELETE massivo ─────────
#    Trava SOMENTE essas 3 tabelas, não o banco inteiro
echo "Rodando VACUUM FULL (cirúrgico: logins, worklogs, nfiscaiserrors)..."
psql -h 127.0.0.1 -p "$PORTA" "$DB" -c \
    "VACUUM (FULL, ANALYZE, VERBOSE) logins;
     VACUUM (FULL, ANALYZE, VERBOSE) worklogs;
     VACUUM (FULL, ANALYZE, VERBOSE) nfiscaiserrors;" >> "$LOG_FILE" 2>&1

# ── 6. VACUUM concorrente nas demais tabelas (sem lock global) ────────────────
#    -z = ANALYZE junto | -j 4 = 4 workers paralelos | SEM -F (não é FULL)
echo "Rodando vacuumdb concorrente (demais tabelas)..."
vacuumdb -h 127.0.0.1 -p "$PORTA" -z -j 4 -d "$DB" >> "$LOG_FILE" 2>&1

# ── 7. Tamanho pós-vacuum ─────────────────────────────────────────────────────
DB_SIZE_AFTER=$(psql -h 127.0.0.1 -p "$PORTA" -t \
    -c "SELECT pg_size_pretty(pg_database_size('$DB'))" | xargs)
echo "Tamanho pós-vacuum: $DB_SIZE_AFTER" >> "$LOG_FILE"

# ── 8. Backup + compressão ────────────────────────────────────────────────────
# Remove arquivo residual do mesmo dia da semana anterior
rm -f "$ARQUIVO_BASE" "$ARQUIVO_BASE.gz"

echo "Gerando dump..."
pg_dump -h 127.0.0.1 -p "$PORTA" -F c -Z 0 -f "$ARQUIVO_BASE" "$DB"

if [ $? -ne 0 ]; then
    echo "ERRO: pg_dump falhou" >> "$LOG_FILE"
    echo "====================================================" >> "$LOG_FILE"
    exit 1
fi

echo "Comprimindo (8 cores)..."
pigz -p 8 "$ARQUIVO_BASE"

# ── 9. Upload S3 ──────────────────────────────────────────────────────────────
if [ -f "$ARQUIVO_BASE.gz" ]; then
    TAMANHO_GZ=$(du -sh "$ARQUIVO_BASE.gz" | cut -f1)

    $AWS s3 cp "$ARQUIVO_BASE.gz" "$S3_BUCKET/"

    if [ $? -eq 0 ]; then
        echo "Upload S3 ($TAMANHO_GZ): SUCESSO" >> "$LOG_FILE"
        rm -f "$ARQUIVO_BASE.gz"
    else
        echo "Status S3: !!! ERRO NO UPLOAD !!!" >> "$LOG_FILE"
    fi
else
    echo "Status: ERRO - Arquivo .gz não gerado" >> "$LOG_FILE"
fi

# ── 10. Duração total ──────────────────────────────────────────────────────────
END_TIME=$(date +%s)
ELAPSED=$((END_TIME - START_TIME))
echo "Duração: $((ELAPSED / 60))m $((ELAPSED % 60))s" >> "$LOG_FILE"
echo "====================================================" >> "$LOG_FILE"

# ── Notificação Heartbeat (Telegram) ──────────────────────────────────────────
$DIVERSOS/heartbeat_thor.sh
