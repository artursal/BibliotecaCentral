"""
Analisador de Triggers — Projeto Galatea 2026

Para cada trigger nas tabelas alvo:
  1. Lê o código fonte da função de trigger
  2. Detecta ausência da cláusula WHEN (trigger dispara sempre)
  3. Detecta múltiplos UPDATEs na mesma tabela (candidato a atomicidade)
  4. Detecta triggers AFTER que poderiam ser BEFORE (menos IO)
"""

from dataclasses import dataclass, field
import re


@dataclass
class TriggerInfo:
    table_name: str
    trigger_name: str
    function_name: str
    trigger_definition: str
    function_source: str
    timing: str          # BEFORE / AFTER / INSTEAD OF
    events: list[str]    # INSERT, UPDATE, DELETE
    level: str           # ROW / STATEMENT
    has_when_clause: bool
    enabled: str

@dataclass
class TriggerResult:
    schema: str
    table_name: str
    triggers: list[TriggerInfo]
    findings: list     = field(default_factory=list)
    recommendations: list = field(default_factory=list)
    severity: str      = field(default='INFO')


class TriggerAnalyzer:
    """Analisa triggers e suas funções nas tabelas alvo."""

    def __init__(self, connector, schema: str, tables: list[str]):
        self.connector = connector
        self.schema    = schema
        self.tables    = tables

    def analyze(self) -> list[TriggerResult]:
        rows = self._query_triggers()
        results: dict[str, TriggerResult] = {}

        for row in rows:
            tname = row['table_name']
            if tname not in results:
                results[tname] = TriggerResult(
                    schema=self.schema,
                    table_name=tname,
                    triggers=[],
                )
            ti = self._build_trigger_info(row)
            results[tname].triggers.append(ti)

        for tname, result in results.items():
            self._evaluate(result)

        return list(results.values())

    # ------------------------------------------------------------------
    # Query
    # ------------------------------------------------------------------
    def _query_triggers(self) -> list[dict]:
        query = """
            SELECT
                c.relname                          AS table_name,
                t.tgname                           AS trigger_name,
                pg_get_triggerdef(t.oid, true)     AS trigger_definition,
                p.proname                          AS function_name,
                p.prosrc                           AS function_source,
                t.tgenabled                        AS enabled,
                CASE t.tgtype & 66
                    WHEN 66 THEN 'BEFORE'
                    WHEN  2 THEN 'BEFORE'
                    WHEN 64 THEN 'INSTEAD OF'
                    ELSE         'AFTER'
                END                                AS timing,
                CASE t.tgtype & 1
                    WHEN 1 THEN 'ROW'
                    ELSE        'STATEMENT'
                END                                AS level,
                (t.tgqual IS NOT NULL)             AS has_when_clause,
                ARRAY(
                    SELECT unnest(ARRAY['INSERT','UPDATE','DELETE','TRUNCATE'])
                    FROM   (VALUES (1),(2),(4),(8)) AS v(bit)
                    WHERE  (t.tgtype & v.bit) > 0
                )                                  AS events
            FROM pg_trigger      t
            JOIN pg_class        c ON c.oid = t.tgrelid
            JOIN pg_proc         p ON p.oid = t.tgfoid
            JOIN pg_namespace    n ON n.oid = c.relnamespace
            WHERE n.nspname  = %s
              AND c.relname  = ANY(%s)
              AND NOT t.tgisinternal
            ORDER BY c.relname, t.tgname;
        """
        return self.connector.execute(query, (self.schema, self.tables))

    def _build_trigger_info(self, row: dict) -> TriggerInfo:
        defn  = row['trigger_definition'] or ''
        # Eventos: parsear da definição pois o array calculado pode ter gaps
        events = []
        for ev in ('INSERT', 'UPDATE', 'DELETE', 'TRUNCATE'):
            if ev in defn.upper():
                events.append(ev)
        return TriggerInfo(
            table_name          = row['table_name'],
            trigger_name        = row['trigger_name'],
            function_name       = row['function_name'],
            trigger_definition  = defn,
            function_source     = row['function_source'] or '',
            timing              = row['timing'],
            events              = events,
            level               = row['level'],
            has_when_clause     = row['has_when_clause'],
            enabled             = row['enabled'],
        )

    # ------------------------------------------------------------------
    # Avaliação
    # ------------------------------------------------------------------
    def _evaluate(self, result: TriggerResult):
        for ti in result.triggers:
            self._check_when_clause(result, ti)
            self._check_multiple_updates(result, ti)
            self._check_after_vs_before(result, ti)

        if any(f.startswith('CRÍTICO') or f.startswith('Múltiplos') for f in result.findings):
            result.severity = 'HIGH'
        elif result.findings:
            result.severity = 'MEDIUM'
        else:
            result.severity = 'OK'

    def _check_when_clause(self, result: TriggerResult, ti: TriggerInfo):
        """Trigger UPDATE sem cláusula WHEN dispara para qualquer UPDATE."""
        if 'UPDATE' in ti.events and not ti.has_when_clause and ti.level == 'ROW':
            # Quais colunas o trigger realmente usa?
            src    = ti.function_source.upper()
            cols   = re.findall(r'NEW\.(\w+)', ti.function_source, re.IGNORECASE)
            quoted = ', '.join(f'NEW.{c}' for c in set(cols[:5])) if cols else 'NEW.<colunas_relevantes>'

            result.findings.append(
                f"Trigger `{ti.trigger_name}` ({ti.timing} UPDATE FOR EACH ROW) "
                f"na função `{ti.function_name}` NÃO tem cláusula WHEN. "
                "Dispara para qualquer UPDATE na linha, mesmo que as colunas relevantes não mudem. "
                "Isso gera processamento desnecessário e escrita extra no log de auditoria."
            )
            if cols:
                cols_list = ', '.join(set(cols[:8]))
                result.recommendations.append({
                    'title': f'Adicionar cláusula WHEN ao trigger {ti.trigger_name}',
                    'impact': (
                        'Elimina execuções desnecessárias da função quando colunas '
                        'irrelevantes são atualizadas. Reduz diretamente os 6M de registros de auditoria.'
                    ),
                    'sql': (
                        f"-- A cláusula WHEN evita a chamada da função se as colunas não mudaram.\n"
                        f"-- Ajustar a lista de colunas conforme o que a função realmente processa:\n\n"
                        f"DROP TRIGGER IF EXISTS {ti.trigger_name} ON {result.schema}.{result.table_name};\n\n"
                        f"CREATE TRIGGER {ti.trigger_name}\n"
                        f"  {ti.timing} UPDATE OF {cols_list}\n"
                        f"  ON {result.schema}.{result.table_name}\n"
                        f"  FOR EACH ROW\n"
                        f"  WHEN (\n"
                        f"    -- Listar apenas as colunas que a função realmente usa:\n"
                        f"    OLD.{cols[0]} IS DISTINCT FROM NEW.{cols[0]}"
                        + (f"\n    OR OLD.{cols[1]} IS DISTINCT FROM NEW.{cols[1]}" if len(cols) > 1 else "")
                        + f"\n  )\n"
                        f"  EXECUTE FUNCTION {result.schema}.{ti.function_name}();"
                    ),
                    'tenant_safe': True,
                })

    def _check_multiple_updates(self, result: TriggerResult, ti: TriggerInfo):
        """Detecta múltiplos UPDATEs na mesma tabela dentro da função."""
        src = ti.function_source or ''
        # Variações: UPDATE tbl, UPDATE schema.tbl
        update_patterns = re.findall(
            r'UPDATE\s+(?:\w+\.)?(\w+)',
            src,
            re.IGNORECASE,
        )
        from collections import Counter
        counts = Counter(t.lower() for t in update_patterns)
        multi  = {t: c for t, c in counts.items() if c >= 2}

        if multi:
            for tbl, count in multi.items():
                result.findings.append(
                    f"Múltiplos UPDATEs: a função `{ti.function_name}` (trigger `{ti.trigger_name}`) "
                    f"executa {count}x UPDATE em `{tbl}`. "
                    "Cada UPDATE gera um registro de WAL e de auditoria separado. "
                    "Unificar em um único UPDATE reduz drasticamente o log de auditoria."
                )
                result.recommendations.append({
                    'title': f'Unificar UPDATEs múltiplos na função {ti.function_name}',
                    'impact': (
                        f'Substitui {count} escritas WAL por 1 por execução de trigger. '
                        'Impacto direto na redução dos 6M registros de auditoria.'
                    ),
                    'sql': (
                        f"-- Antes (múltiplos UPDATEs separados em {ti.function_name}):\n"
                        f"--   UPDATE {tbl} SET campo1 = ... WHERE ...;\n"
                        f"--   UPDATE {tbl} SET campo2 = ... WHERE ...;\n\n"
                        f"-- Depois (um único UPDATE atômico):\n"
                        f"--   UPDATE {tbl}\n"
                        f"--     SET campo1 = ...,\n"
                        f"--         campo2 = ...\n"
                        f"--   WHERE ...;\n\n"
                        f"-- Ver código completo da função:\n"
                        f"SELECT prosrc FROM pg_proc\n"
                        f"JOIN pg_namespace n ON n.oid = pronamespace\n"
                        f"WHERE proname = '{ti.function_name}' AND n.nspname = '{result.schema}';"
                    ),
                    'tenant_safe': True,
                })

    def _check_after_vs_before(self, result: TriggerResult, ti: TriggerInfo):
        """Triggers AFTER que fazem apenas cálculos poderiam ser BEFORE."""
        src = ti.function_source.upper()
        if ti.timing == 'AFTER' and 'RETURN NEW' in src and 'SELECT' in src:
            result.findings.append(
                f"Trigger `{ti.trigger_name}` é AFTER mas retorna NEW. "
                "Triggers AFTER FOR EACH ROW ignoram o valor de retorno — "
                "se o objetivo é modificar a linha, deve ser BEFORE."
            )
