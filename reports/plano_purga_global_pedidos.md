# Especificação Técnica: Purga de Pedidos Auxiliares (cnped < 0)

Este documento documenta a arquitetura de limpeza automática de dados históricos para o servidor Thor. A rotina elimina pedidos negativos e dados vinculados com mais de 360 dias de idade.

## 🎯 Objetivo
Reduzir o inchaço (bloat) dos bancos de dados, removendo registros de pedidos negativos (`cnped < 0`) e seus logs, economizando espaço em disco e acelerando índices de busca sem comprometer a integridade fiscal/financeira.

## 🛠️ Tabelas Afetadas (Escopo de Limpeza)

A purga segue uma hierarquia de três níveis para garantir a integridade referencial:

### Nível 3: Detalhamento Técnico (Netos)
- `caracitpeds`: Características de itens.
- `comsxvens`: Comissões/Vendedores vinculados a itens.
- `coringaforms` / `coringaformslog`: Formulários customizados.
- `coringaprocess` / `coringaprocesslog`: Processos de produção.

### Nível 2: Estrutura do Documento (Filhos)
- `itpeds`: Itens de pedidos.
- `pedsvens`: Vendedores do pedido.
- `scitpeds`: Solicitações e status de itens.

### Nível 1: Auditoria e Raiz (Pai e Logs)
- `pedslogs`: Histórico de auditoria do pedido.
- `itpedslogs` / `itpedslog`: Logs de itens (Detecção dinâmica).
- `worklogs`: Histórico de workflow.
- **`peds`**: O cabeçalho do pedido (Raiz do documento).

---

## 🛡️ Regras de Segurança e Integridade
1. **Filtro de Corte**: Apenas registros com `cnped < 0` e `dtpedido < (Hoje - 360 dias)`.
2. **Preservação de Dados Sensíveis**: As tabelas `nfiscais` (Notas), `fins` (Financeiro) e `kardexs` (Estoque) **NÃO** serão afetadas para manter a rastreabilidade fiscal.
3. **Execução em Lotes (Batching)**: A remoção deve ser feita em blocos de 5.000 ou 10.000 linhas com `COMMIT` para evitar locks longos e estouro de logs de transação.

## ⚙️ Pré-requisitos Técnicos
Antes da execução, o gatilho de segurança `ftg_itpeds_d` deve ser adaptado no banco para permitir a remoção de itens com `cnped < 0`. Sem esse ajuste, a trava de integridade impedirá a deleção.
- **Ação**: Atualizar a função para incluir `IF old.cnped < 0 THEN return old; END IF;` no início da lógica.

---

## 📋 Arquitetura de Automação

A rotina não é mais executada manualmente. Ela foi integrada ao fluxo de manutenção e backup do servidor:

1.  **Gatilho de Segurança (`ftg_itpeds_d`)**: Realizado rollout global em todos os bancos para permitir a exclusão de `cnped < 0`. Esta alteração é definitiva.
2.  **Integração com Backup**: O script `/srv/sdb/diversos/backup_semanal.sh` executa o arquivo `purga_brutal_universal.sql` antes de realizar o dump do banco.
3.  **Monitoramento**: O log de execução é consolidado em `/srv/sdb/backup/backup_history.log`, reportando o tempo de execução e o sucesso de cada lote.

---

## 🛠️ Manutenção Manual (Se necessário)

Caso seja necessário disparar a purga manualmente em um novo banco antes do ciclo semanal:
```bash
psql -d NOME_DO_BANCO -f /srv/sdb/diversos/purga_brutal_universal.sql
```
