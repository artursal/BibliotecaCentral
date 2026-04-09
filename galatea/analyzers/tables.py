"""
Analisador de Estatísticas de Tabelas — Projeto Galatea 2026

Métricas coletadas:
  - Sequential Scans vs Index Scans
  - HOT Update ratio (quanto do UPDATE evita reescrita de índices)
  - Topologia de colunas (tabelas largas como 'peds')
  - Estimativas de linhas e tamanhos
"""

from dataclasses import dataclass, field
from typing import Optional


@dataclass
class TableStatsResult:
    schema: str
    table_name: str
    # Acesso
    seq_scan: int
    seq_tup_read: int
    idx_scan: int
    idx_tup_fetch: int
    seq_scan_pct: float
    # Escritas
    n_tup_ins: int
    n_tup_upd: int
    n_tup_del: int
    n_tup_hot_upd: int
    hot_upd_pct: float
    # Estrutura
    column_count: int
    columns_detail: list
    # Avaliação
    severity: str = field(default='INFO')
    findings: list = field(default_factory=list)
    recommendations: list = field(default_factory=list)


class TableAnalyzer:
    """Analisa estatísticas de uso e topologia das tabelas alvo."""

    SEQ_SCAN_RATIO_WARN  = 30.0   # % de acessos via sequential scan → alertar
    SEQ_SCAN_RATIO_CRIT  = 60.0   # % → crítico
    WIDE_TABLE_THRESHOLD = 60     # colunas → tabela larga
    HOT_WARN_THRESHOLD   = 20.0   # % HOT update abaixo disso → índices excessivos

    def __init__(self, connector, schema: str, tables: list[str]):
        self.connector = connector
        self.schema    = schema
        self.tables    = tables

    def analyze(self) -> list[TableStatsResult]:
        stats_rows   = self._query_stats()
        columns_map  = self._query_columns()

        results = []
        for row in stats_rows:
            tname = row['table_name']
            result = TableStatsResult(
                schema         = self.schema,
                table_name     = tname,
                seq_scan       = row['seq_scan']       or 0,
                seq_tup_read   = row['seq_tup_read']   or 0,
                idx_scan       = row['idx_scan']       or 0,
                idx_tup_fetch  = row['idx_tup_fetch']  or 0,
                seq_scan_pct   = float(row['seq_scan_pct'] or 0),
                n_tup_ins      = row['n_tup_ins']      or 0,
                n_tup_upd      = row['n_tup_upd']      or 0,
                n_tup_del      = row['n_tup_del']      or 0,
                n_tup_hot_upd  = row['n_tup_hot_upd']  or 0,
                hot_upd_pct    = float(row['hot_upd_pct'] or 0),
                column_count   = columns_map.get(tname, {}).get('count', 0),
                columns_detail = columns_map.get(tname, {}).get('columns', []),
            )
            self._evaluate(result)
            results.append(result)
        return results

    # ------------------------------------------------------------------
    # Queries
    # ------------------------------------------------------------------
    def _query_stats(self) -> list[dict]:
        query = """
            SELECT
                s.relname AS table_name,
                s.seq_scan,
                s.seq_tup_read,
                COALESCE(s.idx_scan, 0)      AS idx_scan,
                COALESCE(s.idx_tup_fetch, 0) AS idx_tup_fetch,
                CASE
                    WHEN (s.seq_scan + COALESCE(s.idx_scan, 0)) > 0
                    THEN round(
                        s.seq_scan::numeric
                        / (s.seq_scan + COALESCE(s.idx_scan, 0)) * 100, 2
                    )
                    ELSE 0
                END AS seq_scan_pct,
                s.n_tup_ins,
                s.n_tup_upd,
                s.n_tup_del,
                s.n_tup_hot_upd,
                CASE
                    WHEN s.n_tup_upd > 0
                    THEN round(s.n_tup_hot_upd::numeric / s.n_tup_upd * 100, 2)
                    ELSE 100
                END AS hot_upd_pct
            FROM pg_stat_user_tables s
            WHERE s.schemaname = %s
              AND s.relname    = ANY(%s)
            ORDER BY seq_scan_pct DESC, seq_scan DESC;
        """
        return self.connector.execute(query, (self.schema, self.tables))

    def _query_columns(self) -> dict:
        """Retorna mapa {table_name: {count, columns: [...]}}."""
        query = """
            SELECT
                c.table_name,
                COUNT(*)        AS column_count,
                json_agg(
                    json_build_object(
                        'name',       c.column_name,
                        'type',       c.data_type,
                        'max_length', c.character_maximum_length,
                        'nullable',   c.is_nullable,
                        'position',   c.ordinal_position
                    )
                    ORDER BY c.ordinal_position
                ) AS columns
            FROM information_schema.columns c
            WHERE c.table_schema = %s
              AND c.table_name   = ANY(%s)
            GROUP BY c.table_name;
        """
        rows = self.connector.execute(query, (self.schema, self.tables))
        result = {}
        for r in rows:
            result[r['table_name']] = {
                'count':   int(r['column_count']),
                'columns': r['columns'] or [],
            }
        return result

    # ------------------------------------------------------------------
    # Avaliação
    # ------------------------------------------------------------------
    def _evaluate(self, r: TableStatsResult):
        # Sequential Scan excessivo
        if r.seq_scan > 0:
            if r.seq_scan_pct >= self.SEQ_SCAN_RATIO_CRIT:
                r.severity = 'CRITICAL'
                r.findings.append(
                    f"Sequential Scan CRÍTICO: {r.seq_scan_pct:.1f}% dos acessos "
                    f"são seq_scan ({r.seq_scan:,} scans, {r.seq_tup_read:,} tuplas lidas). "
                    "O planner ignora os índices existentes — verificar estatísticas desatualizadas ou falta de índice."
                )
                r.recommendations.append({
                    'title': 'ANALYZE imediato para atualizar estatísticas do planner',
                    'impact': 'O planner passa a usar índices em vez de seq scan',
                    'sql': f"ANALYZE {self.schema}.{r.table_name};\n\n"
                           f"-- Verificar se o planner agora usa índice:\n"
                           f"EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM {self.schema}.{r.table_name} WHERE <coluna_filtro> = <valor>;",
                    'tenant_safe': True,
                })
            elif r.seq_scan_pct >= self.SEQ_SCAN_RATIO_WARN:
                r.severity = 'HIGH'
                r.findings.append(
                    f"Sequential Scan ALTO: {r.seq_scan_pct:.1f}% dos acessos via seq_scan. "
                    f"Investigar queries sem filtro indexado."
                )
        else:
            r.findings.append(
                "Nenhum Sequential Scan registrado desde o último reset de estatísticas. "
                "Índices efetivos."
            )
            if r.severity == 'INFO':
                r.severity = 'OK'

        # HOT Update ratio baixo (muitos índices impedindo HOT)
        if r.n_tup_upd > 1000 and r.hot_upd_pct < self.HOT_WARN_THRESHOLD:
            r.findings.append(
                f"HOT Update baixo: apenas {r.hot_upd_pct:.1f}% dos UPDATEs são HOT. "
                "Isso indica que muitos índices precisam ser atualizados a cada UPDATE, "
                "aumentando I/O e WAL. Candidato a remoção de índices pouco usados."
            )
            r.recommendations.append({
                'title': 'Revisar e remover índices desnecessários para aumentar HOT updates',
                'impact': 'Reduz WAL e I/O por UPDATE; melhora throughput de escrita',
                'sql': f"-- Ver índices desta tabela com idx_scan = 0:\n"
                       f"SELECT indexrelname, idx_scan, pg_size_pretty(pg_relation_size(indexrelid))\n"
                       f"FROM pg_stat_user_indexes\n"
                       f"WHERE relname = '{r.table_name}'\n"
                       f"  AND schemaname = '{self.schema}'\n"
                       f"ORDER BY idx_scan ASC;",
                'tenant_safe': True,
            })

        # Tabela larga
        if r.column_count >= self.WIDE_TABLE_THRESHOLD:
            r.findings.append(
                f"Tabela LARGA: {r.column_count} colunas. "
                "Tabelas largas prejudicam o buffer cache — cada página carrega menos linhas, "
                "aumentando o custo de Sequential Scans e o footprint de memória."
            )
            r.recommendations.append({
                'title': 'Avaliar verticalização (split de tabela)',
                'impact': 'Reduz tamanho de página, melhora cache hit rate e seq scan cost',
                'sql': f"-- Identificar colunas menos acessadas (candidatas a mover para tabela auxiliar):\n"
                       f"-- Exemplo conceitual — requer análise dos campos de negócio:\n"
                       f"-- CREATE TABLE {self.schema}.{r.table_name}_ext AS\n"
                       f"--   SELECT id, col_rara1, col_rara2 FROM {self.schema}.{r.table_name};\n"
                       f"-- (Não aplicar sem validação com o código Java)",
                'tenant_safe': False,  # requer análise
            })
        elif r.column_count > 0:
            r.findings.append(
                f"Topologia: {r.column_count} colunas — dentro do limite razoável."
            )
