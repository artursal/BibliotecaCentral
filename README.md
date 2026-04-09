# Projeto Galatea 2026 — Auditoria e Otimização Thor

Este repositório contém o motor de auditoria e os scripts de manutenção cirúrgica executados no servidor **thor.aas.eti.br** em Abril de 2026. O objetivo principal foi a estabilização de performance das bases PostgreSQL (Comfitas, Tavares, Ecotech, etc.) através de auditorias estruturais e purgas controladas.

## 🛠️ Tecnologias e Ferramentas
- **PostgreSQL 16**: Motor de banco de dados alvo.
- **Python 3 / Psycopg2**: Motor de orquestração e auditoria (Galatea).
- **PL/pgSQL**: Scripts de baixo nível para purga e manutenção.
- **Projeto Galatea 2026**: Framework proprietário para análise de Bloat, Índices Inúteis e Otimização de Funções.

## 📁 Estrutura do Repositório
- `/galatea`: Núcleo do motor de auditoria (analyzers de índices, tabelas, functions, etc.).
- `/reports`: Dashboards gerados (.html, .md) e scripts de otimização sugeridos pela auditoria.
- `/config`: Modelos de conexão (arquivo `connection.ini` é ignorado no git por segurança).
- `purga_especial_tavares.sql`: Script de limpeza cirúrgica de pedidos históricos na `tavaresdb`.
- `aplicar_manutencao_global.py`: Script de automação para tuning de Autovacuum e ANALYZE em massa.

## 🚀 Intervenções Principais
1. **Purga Massiva Tavares**: Remoção de 35.439 registros obsoletos (pedidos > 365 dias) ignorando gatilhos de segurança ativos.
2. **Auditoria Estrutural**: Identificação de mais de 100 índices inúteis em cada banco núcleo.
3. **Rollout Global de Performance**: Aplicação de ajustes finos no Autovacuum da `sysfile` e `ANALYZE` total em todos os 35 tenants do servidor.

## 🛡️ Segurança
- O repositório **NÃO** versiona o arquivo `config/connection.ini`.
- Credenciais e senhas de produção devem ser mantidas localmente no servidor via `connection.ini.example`.

## 📈 Histórico Completo
Consulte o arquivo [reports/historico_infraestrutura.md](reports/historico_infraestrutura.md) para o log detalhado de cada comando executado.

---
**Responsável**: Antigravity AI via Projetos/BancoDados
**Data**: 09 de Abril de 2026
