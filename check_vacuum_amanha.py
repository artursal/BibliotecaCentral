"""
Compara tempo de backup e tamanho após a mudança do vacuum.
Rodar na manhã seguinte para avaliar o resultado.
"""
from galatea.connector import GalateaConnector

c = GalateaConnector('config/connection.ini').connect()

rows = c.execute("""
    SELECT
        relname                                                      AS tabela,
        pg_size_pretty(pg_total_relation_size(schemaname||'.'||relname)) AS tamanho,
        n_live_tup,
        n_dead_tup,
        round(n_dead_tup::numeric / NULLIF(n_live_tup+n_dead_tup,0)*100,1) AS bloat_pct,
        to_char(last_vacuum,     'DD/MM HH24:MI') AS ultimo_vacuum,
        to_char(last_autovacuum, 'DD/MM HH24:MI') AS ultimo_autovacuum
    FROM pg_stat_user_tables
    WHERE schemaname = 'public'
      AND relname IN ('logins','worklogs','nfiscaiserrors')
    ORDER BY pg_total_relation_size(schemaname||'.'||relname) DESC;
""")

print(f"\n{'Tabela':<20} {'Tamanho':>10} {'Vivas':>10} {'Mortas':>8} "
      f"{'Bloat%':>7} {'Últ.Vacuum':<13} {'Últ.AutoVacuum'}")
print("-" * 90)
for r in rows:
    print(f"{r['relname']:<20} {r['tamanho']:>10} {r['n_live_tup']:>10,} "
          f"{r['n_dead_tup']:>8,} {float(r['bloat_pct'] or 0):>6.1f}% "
          f"{(r['ultimo_vacuum'] or 'nunca'):<13} "
          f"{(r['ultimo_autovacuum'] or 'nunca')}")

print("\n💡 Se bloat_pct ≈ 0 nas 3 tabelas → VACUUM FULL cirúrgico funcionou")
print("   Se tamanho encolheu vs ontem   → espaço foi devolvido ao disco ✅")
c.close()
