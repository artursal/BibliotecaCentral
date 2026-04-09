"""
Analisador de Índices — Projeto Galatea 2026

Detecta:
  1. Índices inúteis (idx_scan = 0) — atrasam INSERT/UPDATE sem benefício
  2. Índices redundantes — subconjunto de outro índice
  3. Sugestão de índices parciais para campos de status (status2, cdseparacao, etc.)
  4. Candidatos a Index Only Scan (PG 16+)
"""

from dataclasses import dataclass, field
from typing import Optional


@dataclass
class IndexInfo:
    table_name: str
    index_name: str
    is_unique: bool
    is_primary: bool
    index_size: str
    index_size_bytes: int
    idx_scan: int
    idx_tup_read: int
    idx_tup_fetch: int
    definition: str
    columns: list[str] = field(default_factory=list)

@dataclass
class IndexResult:
    schema: str
    table_name: str
    indexes: list[IndexInfo]
    # Classificados
    unused: list        = field(default_factory=list)
    redundant: list     = field(default_factory=list)
    recommendations: list = field(default_factory=list)
    findings: list      = field(default_factory=list)
    severity: str       = field(default='INFO')


class IndexAnalyzer:
    """Analisa integridade e eficiência dos índices das tabelas alvo."""

    # Campos de status que se beneficiam de índice parcial
    STATUS_COLUMNS = {
        'status2', 'status', 'cdseparacao', 'situacao',
        'ativo', 'bloqueado', 'impresso', 'cancelado',
        'cdstatus', 'tp', 'tipo',
    }

    def __init__(self, connector, schema: str, tables: list[str]):
        self.connector = connector
        self.schema    = schema
        self.tables    = tables

    def analyze(self) -> list[IndexResult]:
        all_indexes = self._query_indexes()
        results = {}

        # Agrupar por tabela
        for idx in all_indexes:
            tname = idx.table_name
            if tname not in results:
                results[tname] = IndexResult(
                    schema=self.schema,
                    table_name=tname,
                    indexes=[],
                )
            results[tname].indexes.append(idx)

        for tname, result in results.items():
            self._detect_unused(result)
            self._detect_redundant(result)
            self._suggest_partial(result)
            self._set_severity(result)

        return list(results.values())

    # ------------------------------------------------------------------
    # Query principal
    # ------------------------------------------------------------------
    def _query_indexes(self) -> list[IndexInfo]:
        query = """
            SELECT
                t.relname                                            AS table_name,
                i.relname                                            AS index_name,
                ix.indisunique                                       AS is_unique,
                ix.indisprimary                                      AS is_primary,
                pg_size_pretty(pg_relation_size(i.oid))             AS index_size,
                pg_relation_size(i.oid)                             AS index_size_bytes,
                COALESCE(s.idx_scan,       0)                       AS idx_scan,
                COALESCE(s.idx_tup_read,   0)                       AS idx_tup_read,
                COALESCE(s.idx_tup_fetch,  0)                       AS idx_tup_fetch,
                pg_get_indexdef(ix.indexrelid)                      AS definition,
                ARRAY(
                    SELECT a.attname
                    FROM   pg_attribute a
                    WHERE  a.attrelid = t.oid
                      AND  a.attnum   = ANY(ix.indkey)
                      AND  a.attnum   > 0
                    ORDER BY array_position(ix.indkey, a.attnum)
                )                                                    AS columns
            FROM pg_index ix
            JOIN pg_class t  ON t.oid  = ix.indrelid
            JOIN pg_class i  ON i.oid  = ix.indexrelid
            JOIN pg_namespace n ON n.oid = t.relnamespace
            LEFT JOIN pg_stat_user_indexes s
                   ON s.indexrelid = ix.indexrelid
                  AND s.schemaname = n.nspname
            WHERE n.nspname  = %s
              AND t.relname  = ANY(%s)
              AND t.relkind  = 'r'
            ORDER BY t.relname, ix.indisprimary DESC, ix.indisunique DESC,
                     pg_relation_size(i.oid) DESC;
        """
        rows = self.connector.execute(query, (self.schema, self.tables))
        return [
            IndexInfo(
                table_name      = r['table_name'],
                index_name      = r['index_name'],
                is_unique       = r['is_unique'],
                is_primary      = r['is_primary'],
                index_size      = r['index_size'],
                index_size_bytes= r['index_size_bytes'] or 0,
                idx_scan        = r['idx_scan']        or 0,
                idx_tup_read    = r['idx_tup_read']    or 0,
                idx_tup_fetch   = r['idx_tup_fetch']   or 0,
                definition      = r['definition']      or '',
                columns         = list(r['columns']    or []),
            )
            for r in rows
        ]

    # ------------------------------------------------------------------
    # Detecção de índices inúteis
    # ------------------------------------------------------------------
    def _detect_unused(self, result: IndexResult):
        for idx in result.indexes:
            if idx.is_primary or idx.is_unique:
                continue  # PK e UNIQUE têm função de constraint
            if idx.idx_scan == 0 and idx.index_size_bytes > 0:
                result.unused.append(idx)
                result.findings.append(
                    f"Índice INÚTIL: `{idx.index_name}` ({idx.index_size}) "
                    f"nunca foi usado (idx_scan=0). "
                    f"Colunas: {', '.join(idx.columns)}. "
                    "Cada INSERT/UPDATE paga o custo de manutenção sem retorno."
                )
                result.recommendations.append({
                    'title': f'Remover índice inútil: {idx.index_name}',
                    'impact': f'Economiza {idx.index_size} em disco e reduz WAL por INSERT/UPDATE',
                    'sql': (
                        f"-- Verificar antes: idx_scan pode ser 0 por reset recente de stats\n"
                        f"-- Confirmar com: SELECT pg_stat_reset_single_table_counters('{result.table_name}'::regclass);\n"
                        f"-- Aguardar pelo menos 1 semana de carga normal antes de dropar.\n\n"
                        f"-- CONCURRENTLY evita lock exclusivo na tabela:\n"
                        f"DROP INDEX CONCURRENTLY IF EXISTS {self.schema}.{idx.index_name};"
                    ),
                    'tenant_safe': True,
                })

    # ------------------------------------------------------------------
    # Detecção de índices redundantes
    # ------------------------------------------------------------------
    def _detect_redundant(self, result: IndexResult):
        idxs = result.indexes
        for i, a in enumerate(idxs):
            for b in idxs[i+1:]:
                if a.is_primary or b.is_primary:
                    continue
                # a é subconjunto de b?
                if (a.columns and b.columns
                        and a.columns == b.columns[:len(a.columns)]
                        and len(a.columns) < len(b.columns)):
                    result.redundant.append((a, b))
                    result.findings.append(
                        f"Índice REDUNDANTE: `{a.index_name}` {a.columns} "
                        f"é prefixo de `{b.index_name}` {b.columns}. "
                        f"O PostgreSQL pode usar o índice composto para as mesmas queries."
                    )
                    result.recommendations.append({
                        'title': f'Remover índice redundante: {a.index_name}',
                        'impact': f'Economiza {a.index_size} e reduz IO em escritas',
                        'sql': (
                            f"-- `{b.index_name}` já cobre as colunas de `{a.index_name}`\n"
                            f"DROP INDEX CONCURRENTLY IF EXISTS {self.schema}.{a.index_name};"
                        ),
                        'tenant_safe': True,
                    })

    # ------------------------------------------------------------------
    # Sugestão de índices parciais
    # ------------------------------------------------------------------
    def _suggest_partial(self, result: IndexResult):
        cols_indexed = {c for idx in result.indexes for c in idx.columns}
        status_cols_indexed = [c for c in cols_indexed if c.lower() in self.STATUS_COLUMNS]

        for col in status_cols_indexed:
            # Verificar se já existe índice parcial para esta coluna
            already_partial = any(
                col in idx.columns and 'WHERE' in idx.definition.upper()
                for idx in result.indexes
            )
            if not already_partial:
                result.findings.append(
                    f"Candidato a ÍNDICE PARCIAL: coluna `{col}` em `{result.table_name}`. "
                    f"Se a maioria dos registros tem um valor dominante (ex: status='F' = fechado), "
                    "um índice parcial filtra apenas os registros ativos, sendo menor e mais rápido."
                )
                result.recommendations.append({
                    'title': f'Criar índice parcial em {result.table_name}.{col}',
                    'impact': (
                        'Índice menor no disco (apenas registros ativos), '
                        'cabe melhor no shared_buffers, seq scan cai'
                    ),
                    'sql': (
                        f"-- EXEMPLO: ajustar o valor de filtro conforme o domínio real da coluna\n"
                        f"-- Verificar valores dominantes primeiro:\n"
                        f"SELECT {col}, COUNT(*) FROM {self.schema}.{result.table_name}\n"
                        f"GROUP BY {col} ORDER BY COUNT(*) DESC LIMIT 10;\n\n"
                        f"-- Criar índice parcial apenas para registros não-finalizados:\n"
                        f"CREATE INDEX CONCURRENTLY IF NOT EXISTS\n"
                        f"  idx_{result.table_name}_{col}_ativo\n"
                        f"  ON {self.schema}.{result.table_name} ({col})\n"
                        f"  WHERE {col} NOT IN ('<VALOR_DOMINANTE_1>', '<VALOR_DOMINANTE_2>');\n\n"
                        f"-- Após criar, verificar uso:\n"
                        f"SELECT idx_scan FROM pg_stat_user_indexes\n"
                        f"WHERE indexrelname = 'idx_{result.table_name}_{col}_ativo';"
                    ),
                    'tenant_safe': True,
                })

    def _set_severity(self, result: IndexResult):
        if result.unused:
            result.severity = 'HIGH' if len(result.unused) >= 3 else 'MEDIUM'
        elif result.redundant:
            result.severity = 'MEDIUM'
        elif result.recommendations:
            result.severity = 'LOW'
        else:
            result.severity = 'OK'
