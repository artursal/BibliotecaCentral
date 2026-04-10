#!/usr/bin/env bash
set -euo pipefail
API="http://127.0.0.1:8001"
curl -s -X POST "$API/lotes" -H 'Content-Type: application/json' -d '{"nome_lote":"Lote ERP Galatea","origem_provider":"gdrive","status_lote":"consolidado"}' >/dev/null
LID=$(curl -s "$API/lotes" | python3 -c "import sys,json;print(json.loads(sys.stdin.read())[0]['id'])")
create_item(){ curl -s -X POST "$API/itens" -H 'Content-Type: application/json' -d "$1" >/dev/null; }
create_file(){ curl -s -X POST "$API/itens/$1/arquivos" -H 'Content-Type: application/json' -d "$2" >/dev/null; }
create_item "{\"projeto_id\":1,\"cliente_id\":1,\"area_funcional_id\":1,\"topico_id\":1,\"lote_id\":$LID,\"tipo_conteudo\":\"video\",\"titulo\":\"ERP - Visão Geral Financeiro\",\"descricao\":\"Introdução aos fluxos financeiros do ERP Galatea\",\"tags\":[\"financeiro\",\"erp\",\"galatea\"],\"status_tecnico\":\"concluido\"}"
create_item "{\"projeto_id\":1,\"cliente_id\":1,\"area_funcional_id\":1,\"topico_id\":2,\"lote_id\":$LID,\"tipo_conteudo\":\"video\",\"titulo\":\"ERP - Integração Fiscal\",\"descricao\":\"Integrações fiscais e notas\",\"tags\":[\"fiscal\",\"integração\"],\"status_tecnico\":\"concluido\"}"
create_item "{\"projeto_id\":1,\"cliente_id\":1,\"area_funcional_id\":1,\"topico_id\":1,\"lote_id\":$LID,\"tipo_conteudo\":\"documento\",\"titulo\":\"Manual de Faturamento\",\"descricao\":\"Procedimentos de faturamento\",\"tags\":[\"faturamento\",\"manual\"],\"status_tecnico\":\"concluido\"}"
create_item "{\"projeto_id\":1,\"cliente_id\":1,\"area_funcional_id\":1,\"topico_id\":2,\"lote_id\":$LID,\"tipo_conteudo\":\"imagem\",\"titulo\":\"Diagrama de Integração ERP\",\"descricao\":\"Arquitetura de integrações\",\"tags\":[\"diagrama\",\"arquitetura\"],\"status_tecnico\":\"concluido\"}"
create_item "{\"projeto_id\":1,\"cliente_id\":1,\"area_funcional_id\":1,\"topico_id\":2,\"lote_id\":$LID,\"tipo_conteudo\":\"texto\",\"titulo\":\"Checklist de Fechamento\",\"descricao\":\"Passos do fechamento mensal\",\"tags\":[\"checklist\",\"fechamento\"],\"status_tecnico\":\"concluido\"}"
IDS=$(curl -s "$API/itens?projeto_id=1" | python3 -c "import sys,json;print(' '.join([str(x['id']) for x in json.loads(sys.stdin.read())]))")
i=1
for ID in $IDS; do
  create_file $ID "{\"nome_arquivo\":\"conteudo_$i.bin\",\"tipo_arquivo\":\"bin\",\"mime_type\":\"application/octet-stream\",\"tamanho\":1024,\"provider_origem\":\"gdrive\",\"caminho_origem\":\"/origem/$i\",\"caminho_destino\":\"/destino/$i\",\"status_sincronizacao\":\"verificado\"}"
  i=$((i+1))
done
curl -s "$API/itens?projeto_id=1"
