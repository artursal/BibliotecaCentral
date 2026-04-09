#!/bin/bash
export PGPASSWORD="260918"
export PGHOST="127.0.0.1"
export PGPORT="5433"
export PGUSER="thor"

DBS=$(psql -t -c "SELECT datname FROM pg_database WHERE datname NOT LIKE 'template%' AND datname != 'postgres' AND datistemplate = false;")

for DB in $DBS; do
  echo "==============="
  echo "Aplicando em $DB"
  psql -d "$DB" -f /tmp/drop_indexes.sql > /dev/null 2>&1
  psql -d "$DB" -f /tmp/fix_todas_funcoes_leitura.sql > /dev/null 2>&1
done
echo "Concluido com sucesso em todas as bases!"
