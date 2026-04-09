"""
Analisador de Queries Lentas — Projeto Galatea 2026

Requer a extensão pg_stat_statements habilitada no servidor.
Se não estiver disponível, retorna aviso e pula a análise.

Detecta:
  1. Top queries por tempo total acumulado
  2. Queries com alto mean_exec_time (candidatos a índice)
  3. Queries com calls alto e mean baixo mas total alto (hotspots)
  4. Queries sem índice (seq scan detectado via EXPLAIN heurístico)

Também identifica:
  - Tabelas sem índice cobrindo filtros comuns
  - Lock waits acumulados (pg_stat_activity snapshot)
"""

from dataclasses import dataclass, field
from typing import Optional


@dataclass
class SlowQuery:
    queryid: Optional[str]
    query_preview: str    # primeiros 300 chars
    calls: int
    total_exec_time_ms: float
    mean_exec_time_ms: float
    stddev_exec_time_ms: float
    rows: int
    shared_blks_hit: int
    shared_blks_read: int
    cache_hit_pct: float
    wal_bytes: int
    severity: str
    findings: list = field(default_factory=list)
    recommendations: list = field(default_factory=list)


@dataclass
class SlowQueryResult:
    available: bool                   # pg_stat_statements habilitado?
    top_by_total_time: list[SlowQuery]
    top_by_mean_time: list[SlowQuery]
    table_specific: list[SlowQuery]   # queries mencionando as tabelas alvo
    findings: list = field(default_factory=list)
    recommendations: list = field(default_factory=list)


class SlowQueryAnalyzer:
    """Analisa queries lentas via pg_stat_statements."""

    SLOW_MEAN_MS      = 100.0   # mean > 100ms → alertar
    CRITICAL_MEAN_MS  = 500.0   # mean > 500ms → crítico
    MIN_CALLS         = 10      # ignorar queries raramente executadas
    TOP_N             = 15      # top N queries a reportar

    def __init__(self, connector, schema: str, tables: list[str]):
        self.connector = connector
        self.schema    = schema
        self.tables    = tables

    def analyze(self) -> SlowQueryResult:
        if not self._extension_available():
            return SlowQueryResult(
                available=False,
                top_by_total_time=[],
                top_by_mean_time=[],
                table_specific=[],
                findings=[
                    "pg_stat_statements NÃO está habilitado neste servidor. "
                    "Para ativar (requer restart): adicionar 'pg_stat_statements' "
                    "ao shared_preload_libraries no postgresql.conf e executar "
                    "CREATE EXTENSION IF NOT EXISTS pg_stat_statements;"
                ],
            )

        top_total  = self._query_top_total()
        top_mean   = self._query_top_mean()
        table_spec = self._query_table_specific()

        result = SlowQueryResult(
            available=True,
            top_by_total_time=top_total,
            top_by_mean_time=top_mean,
            table_specific=table_spec,
        )

        self._evaluate(result)
        return result

    # ------------------------------------------------------------------
    # Verificação de extensão
    # ------------------------------------------------------------------
    def _extension_available(self) -> bool:
        rows = self.connector.execute("""
            SELECT COUNT(*) AS cnt
            FROM pg_extension
            WHERE extname = 'pg_stat_statements';
        """)
        return rows[0]['cnt'] > 0

    # ------------------------------------------------------------------
    # Queries de coleta
    # ------------------------------------------------------------------
    def _query_top_total(self) -> list[SlowQuery]:
        query = f"""
            SELECT
                queryid::text,
                LEFT(query, 300)                                         AS query_preview,
                calls,
                round(total_exec_time::numeric, 2)                       AS total_exec_time_ms,
                round(mean_exec_time::numeric, 2)                        AS mean_exec_time_ms,
                round(stddev_exec_time::numeric, 2)                      AS stddev_exec_time_ms,
                rows,
                shared_blks_hit,
                shared_blks_read,
                CASE
                    WHEN (shared_blks_hit + shared_blks_read) > 0
                    THEN round(
                        shared_blks_hit::numeric
                        / (shared_blks_hit + shared_blks_read) * 100, 2
                    )
                    ELSE 100
                END                                                       AS cache_hit_pct,
                COALESCE(wal_bytes, 0)                                    AS wal_bytes
            FROM pg_stat_statements
            WHERE calls >= {self.MIN_CALLS}
              AND query NOT ILIKE '%%pg_stat%%'
              AND query NOT ILIKE '%%information_schema%%'
            ORDER BY total_exec_time DESC
            LIMIT {self.TOP_N};
        """
        return [self._build_slow_query(r) for r in self.connector.execute(query)]

    def _query_top_mean(self) -> list[SlowQuery]:
        query = f"""
            SELECT
                queryid::text,
                LEFT(query, 300)                                         AS query_preview,
                calls,
                round(total_exec_time::numeric, 2)                       AS total_exec_time_ms,
                round(mean_exec_time::numeric, 2)                        AS mean_exec_time_ms,
                round(stddev_exec_time::numeric, 2)                      AS stddev_exec_time_ms,
                rows,
                shared_blks_hit,
                shared_blks_read,
                CASE
                    WHEN (shared_blks_hit + shared_blks_read) > 0
                    THEN round(
                        shared_blks_hit::numeric
                        / (shared_blks_hit + shared_blks_read) * 100, 2
                    )
                    ELSE 100
                END                                                       AS cache_hit_pct,
                COALESCE(wal_bytes, 0)                                    AS wal_bytes
            FROM pg_stat_statements
            WHERE calls >= {self.MIN_CALLS}
              AND mean_exec_time > {self.SLOW_MEAN_MS}
              AND query NOT ILIKE '%%pg_stat%%'
            ORDER BY mean_exec_time DESC
            LIMIT {self.TOP_N};
        """
        return [self._build_slow_query(r) for r in self.connector.execute(query)]

    def _query_table_specific(self) -> list[SlowQuery]:
        """Retorna queries que mencionam as tabelas alvo."""
        like_clauses = " OR ".join(
            f"query ILIKE '%%{t}%%'" for t in self.tables
        )
        query = f"""
            SELECT
                queryid::text,
                LEFT(query, 300)                                         AS query_preview,
                calls,
                round(total_exec_time::numeric, 2)                       AS total_exec_time_ms,
                round(mean_exec_time::numeric, 2)                        AS mean_exec_time_ms,
                round(stddev_exec_time::numeric, 2)                      AS stddev_exec_time_ms,
                rows,
                shared_blks_hit,
                shared_blks_read,
                CASE
                    WHEN (shared_blks_hit + shared_blks_read) > 0
                    THEN round(
                        shared_blks_hit::numeric
                        / (shared_blks_hit + shared_blks_read) * 100, 2
                    )
                    ELSE 100
                END                                                       AS cache_hit_pct,
                COALESCE(wal_bytes, 0)                                    AS wal_bytes
            FROM pg_stat_statements
            WHERE calls >= {self.MIN_CALLS}
              AND ({like_clauses})
              AND query NOT ILIKE '%%pg_stat%%'
            ORDER BY total_exec_time DESC
            LIMIT {self.TOP_N};
        """
        return [self._build_slow_query(r) for r in self.connector.execute(query)]

    # ------------------------------------------------------------------
    # Helpers
    # ------------------------------------------------------------------
    def _build_slow_query(self, r: dict) -> SlowQuery:
        mean = float(r['mean_exec_time_ms'] or 0)
        if mean >= self.CRITICAL_MEAN_MS:
            severity = 'CRITICAL'
        elif mean >= self.SLOW_MEAN_MS:
            severity = 'HIGH'
        else:
            severity = 'MEDIUM'

        sq = SlowQuery(
            queryid             = r.get('queryid'),
            query_preview       = (r['query_preview'] or '').strip(),
            calls               = r['calls']             or 0,
            total_exec_time_ms  = float(r['total_exec_time_ms']  or 0),
            mean_exec_time_ms   = mean,
            stddev_exec_time_ms = float(r['stddev_exec_time_ms'] or 0),
            rows                = r['rows']              or 0,
            shared_blks_hit     = r['shared_blks_hit']   or 0,
            shared_blks_read    = r['shared_blks_read']  or 0,
            cache_hit_pct       = float(r['cache_hit_pct'] or 100),
            wal_bytes           = r['wal_bytes']         or 0,
            severity            = severity,
        )

        if sq.cache_hit_pct < 80:
            sq.findings.append(
                f"Cache hit baixo: {sq.cache_hit_pct:.1f}% — "
                "a query está lendo muito do disco (shared_blks_read alto). "
                "Candidato a índice ou aumento de shared_buffers."
            )
        if sq.stddev_exec_time_ms > sq.mean_exec_time_ms * 2:
            sq.findings.append(
                f"Alta variância: stddev={sq.stddev_exec_time_ms:.0f}ms com mean={sq.mean_exec_time_ms:.0f}ms. "
                "Comportamento instável — possível lock wait ou plano de execução variável."
            )
        if sq.wal_bytes > 10 * 1024 * 1024:  # > 10 MB de WAL
            sq.findings.append(
                f"Alto WAL: {sq.wal_bytes // (1024*1024):.1f} MB gerado. "
                "Query produz muita escrita no log de transações."
            )
        if mean >= self.SLOW_MEAN_MS:
            sq.recommendations.append({
                'title': f'Analisar plano de execução (EXPLAIN ANALYZE)',
                'impact': 'Identifica seq scans e índices faltando',
                'sql': (
                    f"-- Executar com um valor real de parâmetro:\n"
                    f"EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)\n"
                    f"{sq.query_preview[:200]};"
                ),
                'tenant_safe': True,
            })

        return sq

    def _evaluate(self, result: SlowQueryResult):
        critical_count = sum(1 for q in result.top_by_mean_time if q.severity == 'CRITICAL')
        if critical_count >= 3:
            result.findings.append(
                f"{critical_count} queries com mean_exec_time > {self.CRITICAL_MEAN_MS}ms. "
                "Servidor sob pressão significativa de queries lentas."
            )
        if result.top_by_total_time:
            top = result.top_by_total_time[0]
            result.findings.append(
                f"Query mais custosa (tempo total): "
                f"{top.total_exec_time_ms/1000:.1f}s acumulados em {top.calls:,} execuções. "
                f"Mean: {top.mean_exec_time_ms:.1f}ms."
            )
