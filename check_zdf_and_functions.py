"""
Gera ALTER FUNCTION correto para as funções de saldo
e mostra quantas tabelas zdf existem para exclusão futura.
"""
from galatea.connector import GalateaConnector

c = GalateaConnector('config/connection.ini').connect()

# ── 1. Assinaturas exatas das funções de saldo ────────────────────────────
print("=" * 60)
print("ALTER FUNCTION — assinaturas exatas")
print("=" * 60)

rows = c.execute("""
    SELECT
        p.proname                           AS nome,
        pg_get_function_identity_arguments(p.oid) AS args,
        p.provolatile,
        p.proparallel
    FROM pg_proc p
    JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public'
      AND p.proname IN ('thor_getqtsaldoinicial', 'thor_getqtsaldofinal')
    ORDER BY p.proname, p.oid;
""")

for r in rows:
    print(f"\n-- Atual: {'VOLATILE' if r['provolatile']=='v' else 'STABLE'}")
    print(f"ALTER FUNCTION public.{r['nome']}({r['args']}) STABLE PARALLEL SAFE;")

# ── 2. Tabelas zdf — quantidade e tamanho total ───────────────────────────
print("\n\n" + "=" * 60)
print("Tabelas ZDF (para exclusão futura)")
print("=" * 60)

zdf = c.execute("""
    SELECT
        c.relname                                                AS tabela,
        pg_size_pretty(pg_total_relation_size(c.oid))           AS tamanho,
        pg_total_relation_size(c.oid)                           AS bytes,
        coalesce(s.n_live_tup, 0)                               AS linhas_vivas
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    LEFT JOIN pg_stat_user_tables s
           ON s.relname = c.relname AND s.schemaname = n.nspname
    WHERE n.nspname = 'public'
      AND c.relkind = 'r'
      AND c.relname LIKE 'zdf%%'
    ORDER BY bytes DESC;
""")

total_bytes = sum(r['bytes'] for r in zdf)
total_rows  = sum(r['linhas_vivas'] for r in zdf)

for r in zdf:
    print(f"  {r['tabela']:<40} {r['tamanho']:>10}  {r['linhas_vivas']:>10,} linhas")

print(f"\n  Total: {len(zdf)} tabelas  |  "
      f"{total_bytes/(1024**3):.2f} GB  |  {total_rows:,} linhas")

c.close()
