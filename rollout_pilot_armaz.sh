#!/bin/bash
export PGPASSWORD="260918"
export PGHOST="127.0.0.1"
export PGPORT="5433"
export PGUSER="thor"

# Bancos Piloto
DBS=("armazbragspdb" "armazitatspdb" "armazcambmgdb")

for DB in "${DBS[@]}"; do
  echo ">>> [PILOTO] Migrando Triggers em: $DB"
  # 1. Carregar a nova funcao (se ainda nao existir ou estiver desatualizada)
  psql -d "$DB" -f /tmp/rollout_triggers_instrudb.sql > /dev/null 2>&1
  echo "    ✅ Concluido para $DB"
done
echo ">>> Rollout Piloto Finalizado."
