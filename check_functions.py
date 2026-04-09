"""Analisa volatilidade e código das funções-chave da query de reconciliação."""
from galatea.connector import GalateaConnector

c = GalateaConnector('config/connection.ini').connect()

funcs = ['thor_acdiaprods', 'thor_getqtsaldoinicial', 'thor_getqtsaldofinal']

rows = c.execute("""
    SELECT
        proname,
        provolatile,
        proparallel,
        procost,
        LEFT(prosrc, 400) AS src_preview
    FROM pg_proc
    JOIN pg_namespace n ON n.oid = pronamespace
    WHERE n.nspname = 'public'
      AND proname = ANY(%s)
    ORDER BY proname;
""", (funcs,))

VOL = {'v': '🔴 VOLATILE (recalcula sempre)', 's': '✅ STABLE', 'i': '✅ IMMUTABLE'}
PAR = {'u': '⚠  PARALLEL UNSAFE', 's': '✅ PARALLEL SAFE', 'r': 'RESTRICTED'}

for r in rows:
    print(f"\n{'═'*60}")
    print(f"  Função     : {r['proname']}")
    print(f"  Volatilidade: {VOL.get(r['provolatile'], r['provolatile'])}")
    print(f"  Paralelismo : {PAR.get(r['proparallel'], r['proparallel'])}")
    print(f"  Cost estimado: {r['procost']}")
    print(f"  Código (400 chars):\n")
    print(f"    {(r['src_preview'] or '').strip()[:400]}")

c.close()
