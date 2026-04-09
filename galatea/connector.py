"""
Galatea 2026 — Conector PostgreSQL (SOMENTE LEITURA)

Garante leitura pura em dois níveis:
  1. Parâmetro da sessão: default_transaction_read_only=on
  2. Verificação explícita pós-conexão com SHOW e SET SESSION CHARACTERISTICS

Qualquer tentativa de escrita resultará em erro do próprio PostgreSQL.
"""

import configparser
import psycopg2
import psycopg2.extras


class ReadOnlyViolation(Exception):
    """Levantada se o banco não honrar o modo READ ONLY."""
    pass


class GalateaConnector:
    """Conector seguro e somente-leitura para auditoria Galatea."""

    def __init__(self, config_path: str = 'config/connection.ini'):
        self.config_path = config_path
        self._conn = None
        self._config = self._load_config()
        self.db_version: str = ''
        self.connected_user: str = ''
        self.connected_db: str = ''

    # ------------------------------------------------------------------
    # Configuração
    # ------------------------------------------------------------------
    def _load_config(self) -> configparser.ConfigParser:
        cfg = configparser.ConfigParser()
        cfg.read(self.config_path, encoding='utf-8')
        if 'database' not in cfg:
            raise FileNotFoundError(
                f"Arquivo de configuração inválido ou não encontrado: {self.config_path}\n"
                "Copie config/connection.ini.example → config/connection.ini e preencha as credenciais."
            )
        return cfg

    def get_audit_config(self, key: str, fallback=None):
        """Retorna valor da seção [audit] do config."""
        return self._config.get('audit', key, fallback=fallback)

    # ------------------------------------------------------------------
    # Conexão
    # ------------------------------------------------------------------
    def connect(self) -> 'GalateaConnector':
        """Abre conexão read-only e valida o modo."""
        db = self._config['database']

        sslmode = db.get('sslmode', 'disable')

        self._conn = psycopg2.connect(
            host=db['host'],
            port=db.getint('port', 5432),
            dbname=db['dbname'],
            user=db['user'],
            password=db['password'],
            sslmode=sslmode,
            options='-c default_transaction_read_only=on',
            connect_timeout=10,
            application_name='Galatea-Audit-2026-READONLY',
        )

        self._enforce_readonly()
        self._collect_server_info()
        return self

    def _enforce_readonly(self):
        """Garante que a sessão está em modo somente-leitura."""
        with self._conn.cursor() as cur:
            # Reforça no nível de sessão
            cur.execute("SET SESSION CHARACTERISTICS AS TRANSACTION READ ONLY;")
            # Confirma
            cur.execute("SHOW default_transaction_read_only;")
            value = cur.fetchone()[0]
            if value.lower() != 'on':
                raise ReadOnlyViolation(
                    f"FALHA DE SEGURANÇA: o banco não ativou READ ONLY (valor={value}). "
                    "Abortando para preservar o banco de produção."
                )
        self._conn.rollback()  # garante que não ficou em transação pendente

    def _collect_server_info(self):
        """Coleta informações de diagnóstico do servidor."""
        rows = self.execute("SELECT version(), current_user, current_database();")
        r = rows[0]
        self.db_version    = r['version']
        self.connected_user = r['current_user']
        self.connected_db   = r['current_database']

    # ------------------------------------------------------------------
    # Execução de queries (apenas SELECT)
    # ------------------------------------------------------------------
    def execute(self, query: str, params=None) -> list:
        """
        Executa uma query e retorna lista de dicts (RealDictRow).
        Lança exceção se a query não for SELECT/SHOW/EXPLAIN.
        """
        normalized = query.strip().upper().lstrip('(')
        allowed = ('SELECT', 'SHOW', 'EXPLAIN', 'WITH', 'TABLE')
        if not any(normalized.startswith(k) for k in allowed):
            raise ReadOnlyViolation(
                f"Query bloqueada (não é SELECT/SHOW/EXPLAIN): {query[:80]}..."
            )

        with self._conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute(query, params)
            results = cur.fetchall()
        self._conn.rollback()  # nunca deixa transação aberta
        return [dict(r) for r in results]

    # ------------------------------------------------------------------
    # Schemas disponíveis (multi-tenant)
    # ------------------------------------------------------------------
    def list_tenant_schemas(self) -> list[str]:
        """Retorna schemas de usuário (exclui pg_* e information_schema)."""
        rows = self.execute("""
            SELECT schema_name
            FROM information_schema.schemata
            WHERE schema_name NOT IN ('information_schema', 'pg_catalog', 'pg_toast')
              AND schema_name NOT LIKE 'pg_%temp%'
              AND schema_name NOT LIKE 'pg_toast%'
            ORDER BY schema_name;
        """)
        return [r['schema_name'] for r in rows]

    # ------------------------------------------------------------------
    # Context manager
    # ------------------------------------------------------------------
    def __enter__(self) -> 'GalateaConnector':
        return self.connect()

    def __exit__(self, *args):
        self.close()

    def close(self):
        if self._conn and not self._conn.closed:
            self._conn.close()
