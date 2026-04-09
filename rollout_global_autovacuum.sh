#!/bin/bash
export PGPASSWORD="260918"
export PGHOST="127.0.0.1"
export PGPORT="5433"
export PGUSER="thor"

# Script SQL Seguro (Check de tabelas)
SQL_TUNE="DO \$\$
DECLARE
    t_name text;
    tables_to_tune text[] := ARRAY['logins', 'worklogs', 'clislog', 'nfes', 'outrosxmls', 'itpeds', 'fins', 'itnfiscais', 'nfiscais', 'peds', 'kardexs', 'diaprods', 'nfiscaiserrors', 'ceps'];
BEGIN
    FOREACH t_name IN ARRAY tables_to_tune
    LOOP
        IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = t_name AND table_schema = 'public') THEN
            EXECUTE format('ALTER TABLE public.%I SET (autovacuum_vacuum_scale_factor = 0.01, autovacuum_analyze_scale_factor = 0.005, autovacuum_vacuum_cost_limit = 1000)', t_name);
        END IF;
    END LOOP;
END \$\$;"

# 1. Pegar a lista de todos os bancos (Excluindo templates, postgres e tavares)
DBS=$(psql -t -c "SELECT datname FROM pg_database WHERE datname NOT LIKE 'template%' AND datname != 'postgres' AND datname NOT LIKE 'tavares%' AND datistemplate = false;" | tr -d ' ')

for DB in $DBS; do
  if [ -z "$DB" ]; then continue; fi
  echo ">>> [AUTOVACUUM] Sintonizando em: $DB"
  psql -d "$DB" -c "$SQL_TUNE" > /dev/null 2>&1
  
  if [ $? -eq 0 ]; then
     echo "    ✅ Sucesso: $DB"
  else
     echo "    ❌ FALHA: $DB"
  fi
done
echo ">>> SINTONIZAÇÃO GLOBAL FINALIZADA! <<<"
