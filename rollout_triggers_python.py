import psycopg2

HOST     = "thor.aas.eti.br"
USER     = "thor"
PASSWORD = "260918"
PORT     = 5433

# Carregar o SQL de modificação do gatilho
with open("update_trigger_safety.sql", "r") as f:
    sql_trigger = f.read()

try:
    # 1. Obter lista de bancos
    conn = psycopg2.connect(host=HOST, port=PORT, dbname='postgres', user=USER, password=PASSWORD, sslmode="disable")
    cur = conn.cursor()
    cur.execute("SELECT datname FROM pg_database WHERE datistemplate = false AND datname NOT IN ('postgres', 'admin', 'thor', 'testing')")
    databases = [r[0] for r in cur.fetchall()]
    conn.close()

    print(f">>> Iniciando Rollout Global de Gatilhos em {len(databases)} bancos <<<")

    for db in databases:
        try:
            conn = psycopg2.connect(host=HOST, port=PORT, dbname=db, user=USER, password=PASSWORD, sslmode="disable", connect_timeout=5)
            conn.autocommit = True
            cur = conn.cursor()
            
            # Aplicar o script de trigger
            cur.execute(sql_trigger)
            
            print(f"[{db:<15}] ✅ Sucesso")
            conn.close()
        except Exception as e:
            print(f"[{db:<15}] ❌ Erro: {str(e).splitlines()[0][:50]}")

    print(">>> Rollout concluído. <<<")

except Exception as e:
    print(f"ERRO FATAL: {e}")
