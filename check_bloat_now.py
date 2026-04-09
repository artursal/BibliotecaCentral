"""Mostra estado atual de dead tuples vs último vacuum nas tabelas maiores."""
from galatea.connector import GalateaConnector

c = GalateaConnector('config/connection.ini').connect()
rows = c.execute("""
    SELECT
        relname                                                      AS tabela,
        n_live_tup,
        n_dead_tup,
        round(n_dead_tup::numeric / NULLIF(n_live_tup+n_dead_tup,0)*100,1) AS bloat_pct,
        to_char(last_vacuum,     'DD/MM/YYYY HH24:MI')              AS ultimo_vacuum,
        to_char(last_autovacuum, 'DD/MM/YYYY HH24:MI')              AS ultimo_autovacuum,
        to_char(last_analyze,    'DD/MM/YYYY HH24:MI')              AS ultimo_analyze,
        pg_size_pretty(pg_total_relation_size(schemaname||'.'||relname)) AS tamanho
    FROM pg_stat_user_tables
    WHERE schemaname = 'public'
      AND (n_live_tup + n_dead_tup) > 1000
    ORDER BY n_dead_tup DESC
    LIMIT 25;
""")

print(f"\n{'Tabela':<25} {'Vivas':>10} {'Mortas':>10} {'Bloat%':>7} "
      f"{'Último Vacuum':<18} {'Último AutoVacuum':<18} {'Tamanho':>10}")
print("-" * 105)
for r in rows:
    bloat = r['bloat_pct'] or 0
    flag  = ' ⚠' if float(bloat) > 10 else ('  🔴' if float(bloat) > 20 else '')
    print(f"{r['tabela']:<25} {r['n_live_tup']:>10,} {r['n_dead_tup']:>10,} "
          f"{float(bloat):>6.1f}% "
          f"{(r['ultimo_vacuum'] or 'nunca'):<18} "
          f"{(r['ultimo_autovacuum'] or 'nunca'):<18} "
          f"{r['tamanho']:>10}{flag}")
c.close()
