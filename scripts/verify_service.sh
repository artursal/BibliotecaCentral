#!/usr/bin/env bash
set -euo pipefail
ROOT="/mnt/y/Projetos/BibliotecaCentral"
COMPOSE_FILE="$ROOT/infra/docker/docker-compose.yml"
REPORTS="$ROOT/reports"
mkdir -p "$REPORTS"
envs="${1:-all}"
if [ "$envs" = "all" ]; then envs="dev staging prod"; fi
for E in $envs; do
  export APP_ENV="$E"
  docker compose -f "$COMPOSE_FILE" up -d --build
  ok=0
  for i in $(seq 1 60); do
    if curl -sf http://localhost:8000/readyz >/dev/null; then ok=1; break; fi
    sleep 2
  done
  if [ "$ok" -ne 1 ]; then
    docker compose -f "$COMPOSE_FILE" logs api > "$REPORTS/$E-api-logs.txt" || true
    echo "readyz_fail" > "$REPORTS/$E-summary.txt"
    exit 1
  fi
  docker compose -f "$COMPOSE_FILE" exec -T postgres psql -U postgres -d biblioteca -c "select 1"
  docker compose -f "$COMPOSE_FILE" exec -T redis redis-cli PING
  curl -sf http://localhost:8000/healthz -o "$REPORTS/$E-healthz.json"
  curl -sf http://localhost:8000/readyz -o "$REPORTS/$E-readyz.json"
  docker compose -f "$COMPOSE_FILE" ps > "$REPORTS/$E-ps.txt"
  docker compose -f "$COMPOSE_FILE" logs api | tail -n 200 > "$REPORTS/$E-api-logs.txt" || true
  echo "ok" > "$REPORTS/$E-summary.txt"
done
echo "done" > "$REPORTS/summary.txt"
