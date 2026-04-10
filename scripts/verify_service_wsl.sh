#!/usr/bin/env bash
set -euo pipefail
ROOT="/mnt/y/Projetos/BibliotecaCentral"
REPORTS="$ROOT/reports"
mkdir -p "$REPORTS"

need_install=false
command -v psql >/dev/null 2>&1 || need_install=true
command -v redis-server >/dev/null 2>&1 || need_install=true
if $need_install; then
  sudo apt-get update
  sudo apt-get install -y postgresql postgresql-contrib redis-server python3-venv python3-pip
fi

sudo service postgresql start
sudo service redis-server start

sudo -u postgres psql -tAc "select 1 from pg_database where datname='biblioteca_dev'" | grep -q 1 || sudo -u postgres createdb biblioteca_dev
sudo -u postgres psql -tAc "select 1 from pg_database where datname='biblioteca_staging'" | grep -q 1 || sudo -u postgres createdb biblioteca_staging
sudo -u postgres psql -tAc "select 1 from pg_database where datname='biblioteca_prod'" | grep -q 1 || sudo -u postgres createdb biblioteca_prod

set +e
sudo -u postgres psql -c "ALTER USER postgres WITH PASSWORD 'postgres';"
set -e

VENVDIR="$ROOT/.venv_api"
python3 -m venv "$VENVDIR"
source "$VENVDIR/bin/activate"
pip install --upgrade pip
pip install -r "$ROOT/apps/api/requirements.txt"

run_env () {
  ENV_NAME="$1"
  DB_NAME="$2"
  REDIS_DB="$3"
  PORT=8000
  export DATABASE_URL="postgresql+psycopg2://postgres:postgres@127.0.0.1:5432/$DB_NAME"
  export REDIS_URL="redis://127.0.0.1:6379/$REDIS_DB"
  pushd "$ROOT/apps/api" >/dev/null
  uvicorn app.main:app --host 0.0.0.0 --port $PORT & 
  PID=$!
  ok=0
  for i in $(seq 1 60); do
    if curl -sf http://localhost:$PORT/readyz >/dev/null; then ok=1; break; fi
    sleep 1
  done
  if [ "$ok" -ne 1 ]; then
    curl -sf http://localhost:$PORT/healthz -o "$REPORTS/${ENV_NAME}-healthz.json" || true
    echo "readyz_fail" > "$REPORTS/${ENV_NAME}-summary.txt"
    kill $PID || true
    wait $PID 2>/dev/null || true
    popd >/dev/null
    return 1
  fi
  curl -sf http://localhost:$PORT/healthz -o "$REPORTS/${ENV_NAME}-healthz.json"
  curl -sf http://localhost:$PORT/readyz -o "$REPORTS/${ENV_NAME}-readyz.json"
  echo "ok" > "$REPORTS/${ENV_NAME}-summary.txt"
  kill $PID
  wait $PID 2>/dev/null || true
  popd >/dev/null
}

set +e
run_env dev biblioteca_dev 0
run_env staging biblioteca_staging 1
run_env prod biblioteca_prod 2
set -e

echo "done" > "$REPORTS/summary.txt"
