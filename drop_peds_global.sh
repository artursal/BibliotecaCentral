#!/bin/bash
export PGPASSWORD="260918"
export PGHOST="127.0.0.1"
export PGPORT="5433"
export PGUSER="thor"

DBS=$(psql -t -c "SELECT datname FROM pg_database WHERE datname NOT LIKE 'template%' AND datname != 'postgres' AND datistemplate = false;")

echo "DROP INDEX CONCURRENTLY IF EXISTS peds_idx3;" > /tmp/drop_peds_idx3.sql

for DB in $DBS; do
  echo "Limpando peds_idx3 em: $DB"
  psql -d "$DB" -a -f /tmp/drop_peds_idx3.sql > /dev/null 2>&1
done
echo "Limpeza global concluida!"
