import psycopg2

HOST     = "thor.aas.eti.br"
DB       = "comfitasdb"
USER     = "thor"
PASSWORD = "26091"

ports = [
    (5433, "PostgreSQL direto"),
]

for port, desc in ports:
    for sslmode in ("disable", "prefer", "require"):
        try:
            conn = psycopg2.connect(
                host=HOST, port=port, dbname=DB,
                user=USER, password=PASSWORD,
                sslmode=sslmode,
                connect_timeout=6,
            )
            cur = conn.cursor()
            cur.execute("SELECT version(), current_user;")
            row = cur.fetchone()
            print(f"✅ porta={port} ({desc}) ssl={sslmode} → OK | {row[0][:45]}")
            conn.close()
            break  # se conectou, não precisa testar outros SSL
        except Exception as e:
            first = str(e).splitlines()[0][:70]
            print(f"❌ porta={port} ssl={sslmode:8s} → {first}")
