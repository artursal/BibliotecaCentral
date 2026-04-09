"""Descobre todas as tabelas do schema public ordenadas por tamanho."""
from galatea.connector import GalateaConnector

c = GalateaConnector('config/connection.ini').connect()
rows = c.execute("""
    SELECT relname,
           pg_size_pretty(pg_total_relation_size(c.oid)) AS sz,
           pg_total_relation_size(c.oid) AS bytes
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public' AND c.relkind = 'r'
    ORDER BY bytes DESC
""")
print(f"Total tabelas: {len(rows)}")
for r in rows:
    print(f"  {r['relname']:<35} {r['sz']}")
c.close()
