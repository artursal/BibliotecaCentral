#!/bin/bash
# =============================================================================
# rollout_triggers_purga.sh
# Aplica a alteração defensiva no gatilho ftg_itpeds_d em todos os bancos.
# Isso desbloqueia a deleção de cnped < 0 para a rotina semanal.
# =============================================================================

export PGPASSWORD="260918"
export PGHOST="127.0.0.1"
export PGPORT="5433"
export PGUSER="thor"

# Local do script SQL no servidor Thor
SQL_FILE="/srv/sdb/diversos/update_trigger_safety.sql"

# Obter lista de bancos (ignorando templates e admin)
DBS=$(psql -t -c "SELECT datname FROM pg_database WHERE datistemplate = false AND datname NOT IN ('postgres', 'admin', 'thor', 'testing')")

echo ">>> Iniciando Rollout Global de Gatilhos (Segurança Purga) <<<"

for DB in $DBS; do
  # Remover espaços em branco
  DB=$(echo $DB | xargs)
  
  if [ -z "$DB" ]; then continue; fi

  echo -n "[$DB] Aplicando... "
  
  psql -d "$DB" -f "$SQL_FILE" > /dev/null 2>&1
  
  if [ $? -eq 0 ]; then
    echo "✅ OK"
  else
    echo "❌ ERRO"
  fi
done

echo ">>> Rollout concluído. <<<"
