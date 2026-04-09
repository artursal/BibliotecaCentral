import psycopg2
import time
from datetime import datetime

HOST     = "thor.aas.eti.br"
USER     = "thor"
PASSWORD = "260918"
PORT     = 5433
DBNAME   = "tavaresdb"

# Carregar o script SQL de purga
with open("purga_especial_tavares.sql", "r") as f:
    sql_purge = f.read()

print(f">>> INICIANDO PURGA ESPECIAL: {DBNAME} <<<")
start_time_global = time.time()

try:
    # Conectar ao banco
    conn = psycopg2.connect(
        host=HOST, port=PORT, dbname=DBNAME,
        user=USER, password=PASSWORD,
        sslmode="disable",
        connect_timeout=15
    )
    conn.autocommit = True
    cur = conn.cursor()
    
    # Executar script de purga
    cur.execute(sql_purge)
    
    # Capturar logs do Postgres (NOTICES)
    for notice in conn.notices:
        print(notice.strip())
        
    conn.close()
    
    duration = time.time() - start_time_global
    print(f"\n✅ PURGA CONCLUÍDA EM {duration:.1f}s")

except Exception as e:
    print(f"\n❌ ERRO NA EXECUÇÃO: {e}")
