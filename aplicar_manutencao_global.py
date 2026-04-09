import psycopg2

HOST     = "thor.aas.eti.br"
USER     = "thor"
PASSWORD = "260918"
PORT     = 5433

# Tabelas principais para ANALYZE em todos os bancos
TABLES_TO_ANALYZE = [
    "public.sysfile",
    "public.logins",
    "public.clislog",
    "public.nfes",
    "public.itpeds",
    "public.peds",
    "public.worklogs",
    "public.itnfiscais"
]

def apply_optimization():
    try:
        # 1. Obter lista de bancos
        conn = psycopg2.connect(host=HOST, port=PORT, dbname="postgres", user=USER, password=PASSWORD, sslmode="disable")
        conn.autocommit = True
        cur = conn.cursor()
        cur.execute("SELECT datname FROM pg_database WHERE datistemplate = false AND datname NOT IN ('postgres', 'azure_maintenance', 'azure_sys')")
        databases = [r[0] for r in cur.fetchall()]
        conn.close()

        print(f">>> MONITOR GLOBAL: {len(databases)} bancos detectados <<<\n")

        # 2. Iterar e aplicar
        for db in databases:
            print(f"[{db}] Iniciando manutenção...")
            try:
                db_conn = psycopg2.connect(host=HOST, port=PORT, dbname=db, user=USER, password=PASSWORD, sslmode="disable")
                db_conn.autocommit = True
                db_cur = db_conn.cursor()

                # A. Ajuste de Autovacuum na sysfile (Geralmente a mais problemática)
                try:
                    db_cur.execute("""
                        ALTER TABLE public.sysfile 
                        SET (autovacuum_vacuum_scale_factor = 0.05, 
                             autovacuum_analyze_scale_factor = 0.02, 
                             autovacuum_vacuum_cost_delay = 2)
                    """)
                    print(f"  ✅ Autovacuum sysfile: OK")
                except Exception as e:
                    print(f"  ⚠️ Autovacuum sysfile: Pulado (tabela não existe ou erro)")

                # B. Analyze Global (Tudo que for conveniente/necessário)
                try:
                    db_cur.execute("ANALYZE")
                    print(f"  ✅ Analyze Global: OK")
                except Exception as e:
                    print(f"  ⚠️ Analyze Global: Erro ({e})")
                
                db_conn.close()

            except Exception as dbe:
                print(f"  ❌ Erro ao conectar/processar {db}: {dbe}")

        print("\n>>> MANUTENÇÃO GLOBAL FINALIZADA <<<")

    except Exception as e:
        print(f"ERRO FATAL: {e}")

if __name__ == "__main__":
    apply_optimization()
