import psycopg2
import time
from datetime import datetime

HOST     = "thor.aas.eti.br"
USER     = "thor"
PASSWORD = "260918"
PORT     = 5433

# Bases que falharam anteriormente por esquema legado
retry_bases = [
    "comfitasdb",
    "jmglobosdb",
    "solutionce",
    "rogeriodb"
]

with open("purga_brutal_universal.sql", "r") as f:
    sql_purge = f.read()

print(f">>> RE-TENTATIVA DE PURGA EM {len(retry_bases)} BANCOS (MODO RESILIENTE) <<<")

for db in retry_bases:
    print(f"[{db:<15}] Iniciando retry...", end=" ", flush=True)
    start_time = time.time()
    try:
        conn = psycopg2.connect(host=HOST, port=PORT, dbname=db, user=USER, password=PASSWORD, sslmode="disable", connect_timeout=15)
        conn.autocommit = True
        cur = conn.cursor()
        cur.execute(sql_purge)
        duration = time.time() - start_time
        print(f"✅ SUCESSO ({duration:.1f}s)")
        conn.close()
    except Exception as e:
        print(f"❌ FALHA: {e}")

print(">>> Processo concluído. <<<")
