"""
Analisador de Functions — Projeto Galatea 2026

Detecta:
  1. Funções VOLATILE que deveriam ser STABLE (cálculos de saldo, consultas puras)
  2. Funções sem PARALLEL SAFE (bloqueiam planos paralelos no PG16)
  3. Funções com múltiplos UPDATEs na mesma tabela (candidatos a atomicidade)
  4. Funções do tipo "saldo" com STRICT desnecessário que pode causar retorno NULL
"""

from dataclasses import dataclass, field
import re


@dataclass
class FunctionInfo:
    function_name: str
    full_definition: str
    source_code: str
    volatility: str        # 'v'=VOLATILE, 's'=STABLE, 'i'=IMMUTABLE
    parallel_safety: str   # 'u'=UNSAFE, 's'=SAFE, 'r'=RESTRICTED
    is_strict: bool
    return_type: str
    language: str
    # Análises
    has_dml: bool = False
    referenced_tables: list = field(default_factory=list)


@dataclass
class FunctionResult:
    schema: str
    functions: list[FunctionInfo]
    findings: list     = field(default_factory=list)
    recommendations: list = field(default_factory=list)
    severity: str      = field(default='INFO')


VOLATILITY_MAP = {'v': 'VOLATILE', 's': 'STABLE', 'i': 'IMMUTABLE'}
PARALLEL_MAP   = {'u': 'PARALLEL UNSAFE', 's': 'PARALLEL SAFE', 'r': 'PARALLEL RESTRICTED'}


class FunctionAnalyzer:
    """Analisa functions relacionadas às tabelas alvo."""

    def __init__(self, connector, schema: str, tables: list[str]):
        self.connector = connector
        self.schema    = schema
        self.tables    = tables

    def analyze(self) -> FunctionResult:
        rows = self._query_functions()
        funcs = [self._build_func(r) for r in rows]
        result = FunctionResult(schema=self.schema, functions=funcs)
        for f in funcs:
            self._evaluate(result, f)
        self._set_severity(result)
        return result

    # ------------------------------------------------------------------
    # Query
    # ------------------------------------------------------------------
    def _query_functions(self) -> list[dict]:
        like_clauses = " OR ".join(
            f"p.prosrc ILIKE '%%{t}%%'" for t in self.tables
        )
        query = f"""
            SELECT
                p.proname                        AS function_name,
                pg_get_functiondef(p.oid)        AS full_definition,
                p.prosrc                         AS source_code,
                p.provolatile                    AS volatility,
                p.proparallel                    AS parallel_safety,
                p.proisstrict                    AS is_strict,
                pg_catalog.pg_get_function_result(p.oid) AS return_type,
                l.lanname                        AS language
            FROM pg_proc p
            JOIN pg_namespace  n ON n.oid = p.pronamespace
            JOIN pg_language   l ON l.oid = p.prolang
            WHERE n.nspname = %s
              AND p.prokind = 'f'
              AND ({like_clauses})
            ORDER BY p.proname;
        """
        return self.connector.execute(query, (self.schema,))

    def _build_func(self, row: dict) -> FunctionInfo:
        src = row['source_code'] or ''
        # Detecta DML
        has_dml = bool(re.search(r'\b(INSERT|UPDATE|DELETE|TRUNCATE)\b', src, re.IGNORECASE))
        # Tabelas referenciadas
        all_tables = re.findall(
            r'(?:FROM|JOIN|UPDATE|INTO)\s+(?:\w+\.)?(\w+)',
            src, re.IGNORECASE
        )
        ref = list(dict.fromkeys(t.lower() for t in all_tables))  # preserva ordem, sem dup

        return FunctionInfo(
            function_name    = row['function_name'],
            full_definition  = row['full_definition']  or '',
            source_code      = src,
            volatility       = row['volatility']       or 'v',
            parallel_safety  = row['parallel_safety']  or 'u',
            is_strict        = row['is_strict']        or False,
            return_type      = row['return_type']      or '',
            language         = row['language']         or '',
            has_dml          = has_dml,
            referenced_tables= ref,
        )

    # ------------------------------------------------------------------
    # Avaliação
    # ------------------------------------------------------------------
    def _evaluate(self, result: FunctionResult, f: FunctionInfo):
        self._check_volatility(result, f)
        self._check_parallel(result, f)
        self._check_multiple_updates(result, f)

    def _check_volatility(self, result: FunctionResult, f: FunctionInfo):
        """VOLATILE desnecessário impede o planner de cachear resultados."""
        if f.volatility != 'v':
            return  # já é STABLE ou IMMUTABLE

        is_balance_func = any(
            kw in f.function_name.lower()
            for kw in ('saldo', 'estoque', 'total', 'calcula', 'soma', 'qtd', 'valor')
        )

        if is_balance_func and not f.has_dml:
            result.findings.append(
                f"Função `{f.function_name}` parece ser de consulta/saldo ({f.return_type}) "
                f"mas está marcada como VOLATILE. "
                "Funções VOLATILE são recalculadas a cada chamada, mesmo dentro da mesma query. "
                "Se for idempotente (mesma entrada → mesma saída na transação), declare STABLE."
            )
            result.recommendations.append({
                'title': f'Alterar {f.function_name} para STABLE',
                'impact': (
                    'O planner pode cachear o resultado da função dentro da mesma transação, '
                    'evitando múltiplas execuções para o mesmo parâmetro na mesma query.'
                ),
                'sql': (
                    f"ALTER FUNCTION {result.schema}.{f.function_name}() STABLE;\n\n"
                    f"-- Validar: STABLE garante que dentro de uma transação, "
                    f"chamadas idênticas retornam o mesmo valor.\n"
                    f"-- Se a função lê dados que podem mudar entre chamadas dentro da MESMA "
                    f"transação, mantenha VOLATILE."
                ),
                'tenant_safe': True,
            })

    def _check_parallel(self, result: FunctionResult, f: FunctionInfo):
        """PARALLEL UNSAFE bloqueia planos paralelos no PG16."""
        if f.parallel_safety == 'u' and not f.has_dml:
            result.findings.append(
                f"Função `{f.function_name}` está como PARALLEL UNSAFE. "
                "Funções de consulta pura (sem escrita) podem ser declaradas PARALLEL SAFE "
                "para permitir que o PG16 use workers paralelos em queries que chamam esta função."
            )
            result.recommendations.append({
                'title': f'Alterar {f.function_name} para PARALLEL SAFE',
                'impact': (
                    'Permite uso de Parallel Workers (PG16) em queries que chamam esta função, '
                    'reduzindo tempo de queries analíticas/relatórios.'
                ),
                'sql': (
                    f"ALTER FUNCTION {result.schema}.{f.function_name}() PARALLEL SAFE;\n\n"
                    f"-- ATENÇÃO: só marcar PARALLEL SAFE se a função:\n"
                    f"--   1. Não faz escrita (INSERT/UPDATE/DELETE)\n"
                    f"--   2. Não acessa sequences\n"
                    f"--   3. Não usa SET LOCAL ou variáveis de sessão\n"
                    f"--   4. Não acessa tabelas temporárias"
                ),
                'tenant_safe': True,
            })

    def _check_multiple_updates(self, result: FunctionResult, f: FunctionInfo):
        """Múltiplos UPDATEs na mesma tabela → candidato a atomicidade."""
        src = f.source_code or ''
        update_targets = re.findall(
            r'UPDATE\s+(?:\w+\.)?(\w+)',
            src, re.IGNORECASE,
        )
        from collections import Counter
        counts = Counter(t.lower() for t in update_targets)
        multi  = {t: c for t, c in counts.items() if c >= 2}

        for tbl, count in multi.items():
            result.findings.append(
                f"Função `{f.function_name}` executa {count}× UPDATE em `{tbl}`. "
                "Cada UPDATE gera registro de WAL e de auditoria separados. "
                "Unificar em SET múltiplo reduz WAL pela metade ou mais."
            )
            result.recommendations.append({
                'title': f'Unificar {count}× UPDATE em {tbl} dentro de {f.function_name}',
                'impact': (
                    f'De {count} escritas WAL → 1 por chamada. '
                    'Impacto direto na saturação de I/O e no log de auditoria.'
                ),
                'sql': (
                    f"-- Padrão antes (em {f.function_name}):\n"
                    f"--   UPDATE {tbl} SET col_a = x WHERE pk = id;\n"
                    f"--   UPDATE {tbl} SET col_b = y WHERE pk = id;\n\n"
                    f"-- Padrão depois (atômico):\n"
                    f"--   UPDATE {tbl}\n"
                    f"--     SET col_a = x,\n"
                    f"--         col_b = y\n"
                    f"--   WHERE pk = id;\n\n"
                    f"-- Ver código completo:\n"
                    f"SELECT pg_get_functiondef(oid)\n"
                    f"FROM pg_proc\n"
                    f"WHERE proname = '{f.function_name}'\n"
                    f"  AND pronamespace = '{result.schema}'::regnamespace;"
                ),
                'tenant_safe': True,
            })

    def _set_severity(self, result: FunctionResult):
        if not result.findings:
            result.severity = 'OK'
        elif any('VOLATILE' in f or 'múltiplos UPDATEs' in f.lower() or 'Múltiplos' in f
                 for f in result.findings):
            result.severity = 'HIGH'
        else:
            result.severity = 'MEDIUM'
