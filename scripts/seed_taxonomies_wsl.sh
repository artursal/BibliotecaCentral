#!/usr/bin/env bash
set -euo pipefail
API_BASE="${API_BASE:-http://127.0.0.1:8001}"
post(){ curl -s -X POST "$API_BASE/$1" -H 'Content-Type: application/json' -d "$2" >/dev/null; }
echo "Seeding taxonomias em $API_BASE"
post projetos '{"nome":"Galatea","ativo":true}'
post projetos '{"nome":"Atlas","ativo":true}'
post projetos '{"nome":"Hermes","ativo":true}'
post clientes '{"nome":"Interno","ativo":true}'
post clientes '{"nome":"Cliente A","ativo":true}'
post areas '{"nome":"Produto","ativo":true}'
post areas '{"nome":"Marketing","ativo":true}'
post topicos '{"nome":"Lançamento","ativo":true}'
post topicos '{"nome":"Onboarding","ativo":true}'
echo "OK"
