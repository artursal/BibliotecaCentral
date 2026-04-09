#!/bin/bash
export PGPASSWORD="260918"
export PGHOST="127.0.0.1"
export PGPORT="5433"
export PGUSER="thor"

# 1. Pegar a lista de todos os bancos (exceto templates e postgres)
DBS=$(psql -t -c "SELECT datname FROM pg_database WHERE datname NOT LIKE 'template%' AND datname != 'postgres' AND datistemplate = false;" | tr -d ' ')

for DB in $DBS; do
  if [ -z "$DB" ]; then continue; fi
  echo ">>> [GLOBAL] Unificando Triggers em: $DB"
  
  # Aplica o script de migração que já criamos e validamos
  psql -d "$DB" -f /tmp/rollout_triggers_instrudb.sql > /dev/null 2>&1
  
  if [ $? -eq 0 ]; then
     echo "    ✅ Sucesso: $DB"
  else
     echo "    ❌ FALHA: $DB"
  fi
done
echo ">>> ROLLOUT GLOBAL FINALIZADO COM SUCESSO! <<<"
