#!/bin/bash
export PGPASSWORD="260918"
export PGHOST="127.0.0.1"
export PGPORT="5433"
export PGUSER="thor"

mkdir -p /srv/sdb/backup/zdf_legacy_dumps

# List all relevant databases
DBS=$(psql -t -c "SELECT datname FROM pg_database WHERE datname NOT LIKE 'template%' AND datname != 'postgres' AND datistemplate = false;" | tr -d ' ')

for DB in $DBS; do
  if [ -z "$DB" ]; then continue; fi
  
  echo ">>> Verificando banco: $DB"
  # Check if there are any zdf tables (excluding zdftabelas) in this DB
  COUNT=$(psql -d "$DB" -t -c "SELECT count(*) FROM pg_tables WHERE schemaname='public' AND tablename LIKE 'zdf%' AND tablename != 'zdftabelas';" | tr -d ' ')
  
  if [ "$COUNT" -gt 0 ]; then
    echo "    Encontrado $COUNT tabelas zdf* em $DB. Iniciando backup físico real..."
    DUMP_FILE="/srv/sdb/backup/zdf_legacy_dumps/${DB}_zdf_tables.dump"
    
    # Perform Backup
    pg_dump -Fc -t 'zdf*' -T 'zdftabelas' -d "$DB" -f "$DUMP_FILE"
    
    # Verify Backup
    pg_restore -l "$DUMP_FILE" > /dev/null 2>&1
    if [ $? -eq 0 ]; then
      echo "    ✅ Backup validado com sucesso. Executando Drop Cascade Global em zdf*."
      psql -d "$DB" -c "
      DO \$\$ 
      DECLARE 
        r RECORD; 
      BEGIN 
        FOR r IN (SELECT tablename FROM pg_tables WHERE schemaname='public' AND tablename LIKE 'zdf%' AND tablename != 'zdftabelas') 
        LOOP 
          EXECUTE 'DROP TABLE public.' || quote_ident(r.tablename) || ' CASCADE;'; 
        END LOOP; 
      END \$\$;" > /dev/null
      echo "    ✅ Drop concluído para o banco $DB."
    else
      echo "    ❌ ERRO: Arquivo de backup corrompido para $DB. Cancelando DROP de segurança."
    fi
  else
    echo "    Nenhuma tabela zdf* zumbi encontrada. Pulando."
  fi
done
echo ">>> Processo Global Finalizado."
