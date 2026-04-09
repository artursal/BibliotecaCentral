#!/usr/bin/env python3
"""
Projeto Galatea 2026 — Auditoria Estrutural PostgreSQL 16
Modo: SOMENTE LEITURA (READ ONLY)

Outputs gerados:
  reports/galatea_audit_<ts>.html    → Dashboard visual premium
  reports/galatea_audit_<ts>.md      → Documentação estrutural
  reports/otimizacoes_<ts>.sql       → Script SQL para revisão e aplicação manual

Uso:
  python main.py --config config/connection.ini
  python main.py --config config/connection.ini --schema tenant_01
  python main.py --config config/connection.ini --all-schemas
  python main.py --config config/connection.ini --tables peds itpeds kardexs
"""

import argparse
import sys
import os
from datetime import datetime

from galatea.connector import GalateaConnector, ReadOnlyViolation
from galatea.analyzers.bloat       import BloatAnalyzer
from galatea.analyzers.indexes     import IndexAnalyzer
from galatea.analyzers.triggers    import TriggerAnalyzer
from galatea.analyzers.functions   import FunctionAnalyzer
from galatea.analyzers.tables      import TableAnalyzer
from galatea.analyzers.slow_queries import SlowQueryAnalyzer
from galatea.reporter              import GalateaReporter

DEFAULT_TABLES = ['peds', 'itpeds', 'kardexs', 'diaprods']

BANNER = r"""
 ██████╗  █████╗ ██╗      █████╗ ████████╗███████╗ █████╗
██╔════╝ ██╔══██╗██║     ██╔══██╗╚══██╔══╝██╔════╝██╔══██╗
██║  ███╗███████║██║     ███████║   ██║   █████╗  ███████║
██║   ██║██╔══██║██║     ██╔══██║   ██║   ██╔══╝  ██╔══██║
╚██████╔╝██║  ██║███████╗██║  ██║   ██║   ███████╗██║  ██║
 ╚═════╝ ╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝   ╚═╝   ╚══════╝╚═╝  ╚═╝
       PROJETO GALATEA 2026 — Auditoria PostgreSQL 16
              🔒 MODO READ-ONLY — SEM MODIFICAÇÕES
"""


# ─── CLI ──────────────────────────────────────────────────────────────────────

def parse_args():
    parser = argparse.ArgumentParser(
        description='Galatea 2026 — Auditoria Estrutural PostgreSQL (READ-ONLY)',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Exemplos:
  python main.py --config config/connection.ini
  python main.py --config config/connection.ini --schema tenant_01
  python main.py --config config/connection.ini --all-schemas
  python main.py --config config/connection.ini --tables peds itpeds
  python main.py --config config/connection.ini --top-n 10
        """,
    )
    parser.add_argument('--config',
                        default='config/connection.ini',
                        help='Arquivo de configuração (padrão: config/connection.ini)')
    parser.add_argument('--schema',
                        default='public',
                        help='Schema único a analisar (padrão: public)')
    parser.add_argument('--all-schemas',
                        action='store_true',
                        help='Analisar todos os schemas de tenants')
    parser.add_argument('--tables',
                        nargs='+',
                        default=None,
                        help='Tabelas alvo (padrão: todas do schema)')
    parser.add_argument('--all-tables',
                        action='store_true',
                        help='Auditar TODAS as tabelas do schema (ignora --tables)')
    parser.add_argument('--output-dir',
                        default='reports',
                        help='Diretório de saída (padrão: reports)')
    parser.add_argument('--format',
                        choices=['html', 'markdown', 'sql', 'all'],
                        default='all',
                        help='Formato dos relatórios (padrão: all)')
    parser.add_argument('--top-n',
                        type=int,
                        default=None,
                        help='Limitar análise às N maiores tabelas por tamanho físico')
    parser.add_argument('--verbose', '-v',
                        action='store_true',
                        help='Saída detalhada durante a análise')
    return parser.parse_args()


# ─── Schema discovery ─────────────────────────────────────────────────────────

def get_schemas(connector: GalateaConnector, all_schemas: bool, single: str) -> list[str]:
    if not all_schemas:
        return [single]
    schemas = connector.list_tenant_schemas()
    print(f"  Schemas encontrados: {len(schemas)}")
    return schemas


# ─── Table discovery ─────────────────────────────────────────────────────────

def discover_all_tables(connector: GalateaConnector, schema: str) -> list[str]:
    """Retorna TODAS as tabelas de usuário do schema, ordenadas do maior para o menor."""
    rows = connector.execute("""
        SELECT c.relname AS table_name
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = %s
          AND c.relkind = 'r'
          AND c.relname NOT LIKE 'pg_%%'
        ORDER BY pg_total_relation_size(c.oid) DESC
    """, (schema,))
    tables = [r['table_name'] for r in rows]
    print(f"  📋  {len(tables)} tabelas encontradas no schema '{schema}'")
    return tables


# ─── Table ordering by size (largest first) ───────────────────────────────────

def order_tables_by_size(connector: GalateaConnector, schema: str, tables: list[str]) -> list[str]:
    """
    Retorna as tabelas ordenadas do maior para o menor tamanho físico.
    Priorizar tabelas maiores garante que as otimizações de maior impacto
    venham primeiro nos relatórios e no script SQL.
    """
    query = """
        SELECT
            c.relname                              AS table_name,
            pg_total_relation_size(c.oid)          AS total_bytes
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = %s
          AND c.relname = ANY(%s)
          AND c.relkind = 'r'
        ORDER BY total_bytes DESC;
    """
    rows = connector.execute(query, (schema, tables))
    ordered = [r['table_name'] for r in rows]

    # Preservar tabelas que não foram encontradas no pg_class (schema errado, etc.)
    missing = [t for t in tables if t not in ordered]
    return ordered + missing


# ─── Audit core ───────────────────────────────────────────────────────────────

def run_audit(connector: GalateaConnector, schema: str, tables: list[str],
              top_n: int = None, verbose: bool = False) -> dict:
    """Executa todos os analisadores e devolve o dict de resultados."""

    # 1. Ordenar tabelas do maior para o menor
    ordered_tables = order_tables_by_size(connector, schema, tables)
    if top_n:
        ordered_tables = ordered_tables[:top_n]
        print(f"  ↳ Limitado às {top_n} maiores tabelas")

    print(f"\n{'═' * 62}")
    print(f"  Schema  : {schema}")
    print(f"  Tabelas : {len(ordered_tables)} (ordenadas maior → menor)")
    if len(ordered_tables) <= 20:
        print(f"  Lista   : {', '.join(ordered_tables)}")
    print(f"{'═' * 62}")

    result = {
        'schema':      schema,
        'tables':      ordered_tables,
        'timestamp':   datetime.now().isoformat(),
        'bloat':       [],
        'table_stats': [],
        'indexes':     [],
        'triggers':    [],
        'functions':   None,
        'slow_queries': None,
    }

    steps = [
        ('1/6', 'Estatísticas de tabelas (tamanho, seq_scan, HOT updates)',
         lambda: TableAnalyzer(connector, schema, ordered_tables).analyze()),
        ('2/6', 'Bloat — dead tuples e histórico de VACUUM',
         lambda: BloatAnalyzer(connector, schema, ordered_tables).analyze()),
        ('3/6', 'Índices — inúteis, redundantes, parciais',
         lambda: IndexAnalyzer(connector, schema, ordered_tables).analyze()),
        ('4/6', 'Triggers — cláusula WHEN, UPDATEs múltiplos',
         lambda: TriggerAnalyzer(connector, schema, ordered_tables).analyze()),
        ('5/6', 'Functions — volatilidade, paralelismo, UPDATEs múltiplos',
         lambda: FunctionAnalyzer(connector, schema, ordered_tables).analyze()),
        ('6/6', 'Queries lentas (pg_stat_statements)',
         lambda: SlowQueryAnalyzer(connector, schema, ordered_tables).analyze()),
    ]

    keys = ['table_stats', 'bloat', 'indexes', 'triggers', 'functions', 'slow_queries']

    for i, (step_label, step_desc, step_fn) in enumerate(steps):
        print(f"  [{step_label}] {step_desc}...", flush=True)
        try:
            result[keys[i]] = step_fn()
            ok_label = getattr(result[keys[i]], '__class__', type(result[keys[i]])).__name__
            count = len(result[keys[i]]) if isinstance(result[keys[i]], list) else ''
            print(f"         ✓ {count} objeto(s) analisado(s)", flush=True)
        except Exception as exc:
            print(f"  ⚠ Erro no passo {step_label}: {exc}", flush=True)
            if verbose:
                import traceback
                traceback.print_exc()

    # Reordenar bloat e índices pela mesma ordem de tamanho (garantia)
    size_rank = {t: i for i, t in enumerate(ordered_tables)}
    for key in ('bloat', 'table_stats', 'indexes', 'triggers'):
        result[key] = sorted(
            result[key],
            key=lambda obj: size_rank.get(getattr(obj, 'table_name', ''), 999)
        )

    return result


# ─── Summary print ────────────────────────────────────────────────────────────

def print_summary(all_results: list[dict]):
    n_critical = n_high = n_medium = n_ok = 0
    n_unused_idx = 0
    n_trigger_issues = 0

    for r in all_results:
        for obj in r.get('bloat', []) + r.get('table_stats', []):
            sev = getattr(obj, 'severity', 'INFO')
            if sev == 'CRITICAL': n_critical += 1
            elif sev == 'HIGH':   n_high     += 1
            elif sev == 'MEDIUM': n_medium   += 1
            elif sev == 'OK':     n_ok       += 1
        n_unused_idx    += sum(len(ir.unused)    for ir in r.get('indexes',  []))
        n_trigger_issues += sum(len(tr.findings) for tr in r.get('triggers', []))

    print(f"\n  📊 Resumo da auditoria:")
    print(f"     🔴 Críticos      : {n_critical}")
    print(f"     🟠 Altos         : {n_high}")
    print(f"     🟡 Médios        : {n_medium}")
    print(f"     ✅  OK            : {n_ok}")
    print(f"     🗂️  Índices inúteis: {n_unused_idx}")
    print(f"     ⚡ Issues triggers: {n_trigger_issues}")


# ─── Entrypoint ───────────────────────────────────────────────────────────────

def main():
    args = parse_args()
    print(BANNER)

    if not os.path.exists(args.config):
        print(f"❌  Configuração não encontrada: {args.config}")
        print(f"    Copie config/connection.ini.example → config/connection.ini")
        sys.exit(1)

    os.makedirs(args.output_dir, exist_ok=True)

    connector = GalateaConnector(args.config)

    try:
        print(f"🔗  Conectando (READ-ONLY)...")
        connector.connect()
        print(f"✅  Conectado como [{connector.connected_user}]"
              f" → banco [{connector.connected_db}]")
        print(f"    Versão: {connector.db_version[:60]}...")

        schemas = get_schemas(connector, args.all_schemas, args.schema)
        print(f"📋  Schemas a auditar: {', '.join(schemas)}\n")

        all_results = []
        for schema in schemas:
            # Descobrir tabelas
            if args.all_tables or args.tables is None:
                tables = discover_all_tables(connector, schema)
            else:
                tables = args.tables

            if args.top_n:
                # top-n já aplicado dentro de run_audit, mas mostra aqui
                pass

            res = run_audit(
                connector,
                schema,
                tables,
                top_n=args.top_n,
                verbose=args.verbose,
            )
            all_results.append(res)

        print_summary(all_results)

        print(f"\n📊  Gerando relatórios em '{args.output_dir}/'...")
        reporter = GalateaReporter(all_results, args.output_dir)

        generated = []
        if args.format in ('html', 'all'):
            p = reporter.generate_html()
            generated.append(('HTML Dashboard', p))

        if args.format in ('markdown', 'all'):
            p = reporter.generate_markdown()
            generated.append(('Markdown Docs', p))

        if args.format in ('sql', 'all'):
            p = reporter.generate_optimization_script()
            generated.append(('Script SQL (otimizacoes)', p))

        print()
        for label, path in generated:
            abs_path = os.path.abspath(path)
            print(f"  ✅  {label:25s} → {abs_path}")

        print(f"\n{'═' * 62}")
        print(f"  Auditoria concluída — {len(schemas)} schema(s) auditado(s)")
        print(f"  Revise cada sugestão antes de aplicar em produção.")
        print(f"{'═' * 62}\n")

    except ReadOnlyViolation as exc:
        print(f"\n🚨  VIOLAÇÃO DE SEGURANÇA: {exc}")
        sys.exit(2)
    except KeyboardInterrupt:
        print("\n⚠  Interrompido pelo usuário.")
        sys.exit(0)
    except Exception as exc:
        print(f"\n❌  Erro durante a auditoria: {exc}")
        if args.verbose:
            import traceback
            traceback.print_exc()
        sys.exit(1)
    finally:
        connector.close()


if __name__ == '__main__':
    main()
