"""
Analisador de Bloat — Projeto Galatea 2026

Métricas coletadas via pg_stat_user_tables:
  - Dead tuples absolutas e percentual de bloat
  - Histórico de VACUUM / AUTOVACUUM
  - Estimativa de espaço desperdiçado

Também consulta pg_class para tamanhos físicos reais.
"""

from dataclasses import dataclass, field
from typing import Optional


@dataclass
class BloatResult:
    schema: str
    table_name: str
    n_live_tup: int
    n_dead_tup: int
    bloat_pct: float
    total_size: str
    total_size_bytes: int
    table_size: str
    toast_size: str
    index_size: str
    last_vacuum: Optional[str]
    last_autovacuum: Optional[str]
    last_analyze: Optional[str]
    vacuum_count: int
    autovacuum_count: int
    # Derivados
    severity: str = field(default='INFO')
    findings: list = field(default_factory=list)
    recommendations: list = field(default_factory=list)


class BloatAnalyzer:
    """Analisa bloat (dead tuples) nas tabelas alvo."""

    CRITICAL_BLOAT_PCT = 20.0
    HIGH_BLOAT_PCT     = 10.0
    MEDIUM_BLOAT_PCT   =  5.0

    def __init__(self, connector, schema: str, tables: list[str]):
        self.connector = connector
        self.schema    = schema
        self.tables    = tables

    def analyze(self) -> list[BloatResult]:
        rows = self._query_bloat()
        results = []
        for row in rows:
            result = self._build_result(row)
            self._evaluate(result)
            results.append(result)
        return results

    # ------------------------------------------------------------------
    # Query principal
    # ------------------------------------------------------------------
    def _query_bloat(self) -> list[dict]:
        query = """
            SELECT
                s.schemaname                                             AS schema,
                s.relname                                                AS table_name,
                s.n_live_tup,
                s.n_dead_tup,
                CASE
                    WHEN (s.n_live_tup + s.n_dead_tup) > 0
                    THEN round(
                        s.n_dead_tup::numeric / (s.n_live_tup + s.n_dead_tup) * 100,
                        2
                    )
                    ELSE 0
                END                                                      AS bloat_pct,

                pg_size_pretty(pg_total_relation_size(c.oid))           AS total_size,
                pg_total_relation_size(c.oid)                           AS total_size_bytes,
                pg_size_pretty(pg_relation_size(c.oid))                 AS table_size,
                pg_size_pretty(pg_total_relation_size(c.oid)
                    - pg_relation_size(c.oid)
                    - COALESCE(pg_relation_size(c.reltoastrelid), 0))   AS index_size,
                pg_size_pretty(COALESCE(pg_relation_size(c.reltoastrelid), 0))
                                                                         AS toast_size,

                to_char(s.last_vacuum,      'YYYY-MM-DD HH24:MI')      AS last_vacuum,
                to_char(s.last_autovacuum,  'YYYY-MM-DD HH24:MI')      AS last_autovacuum,
                to_char(s.last_analyze,     'YYYY-MM-DD HH24:MI')      AS last_analyze,
                s.vacuum_count,
                s.autovacuum_count
            FROM pg_stat_user_tables s
            JOIN pg_class c
              ON c.relname = s.relname
             AND c.relnamespace = (
                    SELECT oid FROM pg_namespace WHERE nspname = %s
                 )
            WHERE s.schemaname = %s
              AND s.relname    = ANY(%s)
            ORDER BY bloat_pct DESC, total_size_bytes DESC;
        """
        return self.connector.execute(query, (self.schema, self.schema, self.tables))

    # ------------------------------------------------------------------
    # Construção e avaliação
    # ------------------------------------------------------------------
    def _build_result(self, row: dict) -> BloatResult:
        return BloatResult(
            schema           = row['schema'],
            table_name       = row['table_name'],
            n_live_tup       = row['n_live_tup']       or 0,
            n_dead_tup       = row['n_dead_tup']       or 0,
            bloat_pct        = float(row['bloat_pct']  or 0),
            total_size       = row['total_size']       or '0 bytes',
            total_size_bytes = row['total_size_bytes'] or 0,
            table_size       = row['table_size']       or '0 bytes',
            toast_size       = row['toast_size']       or '0 bytes',
            index_size       = row['index_size']       or '0 bytes',
            last_vacuum      = row['last_vacuum'],
            last_autovacuum  = row['last_autovacuum'],
            last_analyze     = row['last_analyze'],
            vacuum_count     = row['vacuum_count']     or 0,
            autovacuum_count = row['autovacuum_count'] or 0,
        )

    def _evaluate(self, r: BloatResult):
        """Classifica severidade e gera recomendações."""
        # Severidade por bloat
        if r.bloat_pct >= self.CRITICAL_BLOAT_PCT:
            r.severity = 'CRITICAL'
            r.findings.append(
                f"Bloat CRÍTICO: {r.bloat_pct:.1f}% das tuplas são mortas "
                f"({r.n_dead_tup:,} dead, {r.n_live_tup:,} live). "
                "O AUTOVACUUM não está conseguindo acompanhar o ritmo de escritas."
            )
            r.recommendations.append({
                'title': 'VACUUM ANALYZE imediato (fora do horário de pico)',
                'impact': 'Libera espaço físico e atualiza estatísticas do planner',
                'sql': f"-- Executar fora do horário de pico, por um DBA\n"
                       f"VACUUM (ANALYZE, VERBOSE) {r.schema}.{r.table_name};\n\n"
                       f"-- Verificar resultado:\n"
                       f"SELECT relname, n_dead_tup, last_vacuum\n"
                       f"FROM pg_stat_user_tables WHERE relname = '{r.table_name}';",
                'tenant_safe': True,
            })
            r.recommendations.append({
                'title': 'Ajustar autovacuum_vacuum_scale_factor para esta tabela',
                'impact': 'AUTOVACUUM dispara mais cedo, evitando acúmulo de dead tuples',
                'sql': f"-- Reduzir o limiar de 20% (padrão) para 5%\n"
                       f"ALTER TABLE {r.schema}.{r.table_name}\n"
                       f"  SET (autovacuum_vacuum_scale_factor = 0.05,\n"
                       f"       autovacuum_analyze_scale_factor = 0.02,\n"
                       f"       autovacuum_vacuum_cost_delay = 2);",
                'tenant_safe': True,
            })

        elif r.bloat_pct >= self.HIGH_BLOAT_PCT:
            r.severity = 'HIGH'
            r.findings.append(
                f"Bloat ALTO: {r.bloat_pct:.1f}% de espaço desperdiçado "
                f"({r.n_dead_tup:,} dead tuples). Candidato a ajuste de AUTOVACUUM."
            )
            r.recommendations.append({
                'title': 'Ajustar autovacuum_vacuum_scale_factor',
                'impact': 'AUTOVACUUM mais agressivo; reduz bloat gradualmente',
                'sql': f"ALTER TABLE {r.schema}.{r.table_name}\n"
                       f"  SET (autovacuum_vacuum_scale_factor = 0.05,\n"
                       f"       autovacuum_analyze_scale_factor = 0.02);",
                'tenant_safe': True,
            })

        elif r.bloat_pct >= self.MEDIUM_BLOAT_PCT:
            r.severity = 'MEDIUM'
            r.findings.append(
                f"Bloat MODERADO: {r.bloat_pct:.1f}% ({r.n_dead_tup:,} dead tuples). "
                "Monitorar evolução nos próximos dias."
            )

        else:
            r.severity = 'OK'
            r.findings.append(
                f"Bloat OK: {r.bloat_pct:.1f}% ({r.n_dead_tup:,} dead tuples). "
                "Dentro dos limites aceitáveis."
            )

        # VACUUM nunca rodou manualmente?
        if r.vacuum_count == 0 and r.last_vacuum is None:
            r.findings.append(
                "ATENÇÃO: Nenhum VACUUM manual foi executado nesta tabela. "
                "Dependência total do AUTOVACUUM."
            )

        # Tabela grande sem vacuum recente
        if r.total_size_bytes > 500 * 1024 * 1024 and r.last_autovacuum is None:
            r.severity = max(r.severity, 'HIGH', key=_severity_rank)
            r.findings.append(
                f"Tabela grande ({r.total_size}) sem registro de AUTOVACUUM recente. "
                "Verificar se o autovacuum_vacuum_scale_factor está muito alto."
            )


def _severity_rank(s: str) -> int:
    return {'OK': 0, 'INFO': 0, 'LOW': 1, 'MEDIUM': 2, 'HIGH': 3, 'CRITICAL': 4}.get(s, 0)
