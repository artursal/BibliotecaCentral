#!/usr/bin/env bash
set -euo pipefail
ROOT="/mnt/y/Projetos/BibliotecaCentral"
bash "$ROOT/scripts/verify_service.sh" all
cd "$ROOT"
tar -czf reports.tar.gz reports
