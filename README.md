# Sistema de Reservas de Salas e Recursos (PostgreSQL + Python)
## Alunos: 
Artie Gomes da Silva - 20240037165

Laís Viana de Azevedo Melo - 20240037343

---
Este projeto implementa um sistema completo de gerenciamento de reservas de salas e equipamentos utilizando **PostgreSQL** e **Python (`psycopg`)**, com controle atômico de concorrência (`TSTZRANGE` + `EXCLUDE USING gist`), auditoria em `JSONB`, visão materializada e isolamento de privilégios (`SECURITY DEFINER`).

---

## Estrutura de Arquivos

```text
projeto_sistema_reservas/
├── modelagem/                    # Diagramas Conceitual (DER) e Lógico Relacional
├── scripts/                      # Scripts SQL executados em ordem sequencial
│   ├── 01_ddl.sql                # Extensão btree_gist, ENUMs, tabelas e restrição GiST
│   ├── 02_triggers.sql           # Triggers de regras de negócio e auditoria JSONB
│   ├── 03_functions.sql          # Stored functions (criar, cancelar e taxa_ocupacao)
│   ├── 04_views.sql              # Views de consulta e Materialized View
│   ├── 05_seed.sql               # Carga inicial e massa de teste (12.000 registros)
│   ├── 06_performance.sql        # Criação de índices e análise com EXPLAIN ANALYZE
│   ├── 07_seguranca.sql          # Role app_reservas e Princípio do Privilégio Mínimo
│   ├── 08_consultas.sql          # Consultas analíticas (CTEs, Window Functions, etc.)
│   ├── 09.1_teste_concorrencia.sql # Sessão A para teste de concorrência
│   └── 09.2_teste_concorrencia.sql # Sessão B para teste de concorrência
├── evidencias/                   # Prints de performance, concorrência e execução CLI
├── app.py                        # Aplicação CLI em Python conectada como app_reservas
├── requirements.txt              # Dependência do driver PostgreSQL (psycopg)
└── README.md                     # Este guia de execução
```

---

## Pré-requisitos

* **PostgreSQL 14+** (com suporte à extensão nativa `btree_gist`)
* **Python 3.10+**
* Cliente SQL de preferência (**DBeaver**, **pgAdmin** ou terminal `psql`)

---

## Passo 1: Criação e Carga do Banco de Dados

1. Conecte-se à instância do PostgreSQL com um superusuário (ex.: `postgres`).
2. Crie o banco de dados `sistema_reservas` e conecte-se a ele:
   ```sql
   CREATE DATABASE sistema_reservas;
   ```
3. Execute os scripts da pasta `scripts/` **rigorosamente na sequência numérica** abaixo:

| Ordem | Arquivo | Descrição da Execução |
| :--- | :--- | :--- |
| **1** | `scripts/01_ddl.sql` | Habilita `btree_gist`, cria os tipos `ENUM`, define as tabelas e aplica a restrição `EXCLUDE USING gist` para impedir sobreposição de horários na mesma sala. |
| **2** | `scripts/02_triggers.sql` | Cria os gatilhos que validam a duração máxima (4h), o limite de reservas ativas por usuário (máx. 3) e o registro automático de auditoria na tabela `log_reserva` em `JSONB`. |
| **3** | `scripts/03_functions.sql` | Cria as funções `criar_reserva`, `cancelar_reserva` e `taxa_ocupacao` com `SECURITY DEFINER`. |
| **4** | `scripts/04_views.sql` | Cria as views `v_agenda_dia`, `v_reservas_usuario` e a visão materializada `mv_ocupacao_mensal`. |
| **5** | `scripts/05_seed.sql` | Popula o banco com usuários, salas, recursos, 12.000 reservas históricas para teste de carga e executa `REFRESH MATERIALIZED VIEW`. |
| **6** | `scripts/06_performance.sql` | Cria os índices (`idx_reserva_periodo_lower` e `idx_reserva_usuario_status`) e executa o comparativo de planos com `EXPLAIN ANALYZE`. |
| **7** | `scripts/07_seguranca.sql` | Cria a role restrita `app_reservas` (senha padrão: `senha_segura`), revoga acesso direto às tabelas base e libera apenas as views e functions autorizadas. |

*(Opcional)* Os arquivos `08_consultas.sql` e `09_teste_concorrencia.sql` contêm, respectivamente, as consultas analíticas avançadas e o roteiro de simulação de concorrência para execução manual em duas abas/sessões simultâneas.

---

## Passo 2: Execução da Aplicação Python (`app.py`)

A aplicação conecta-se exclusivamente utilizando a role restrita `app_reservas`.

1. Abra o terminal na raiz da pasta `projeto_sistema_reservas/`.
2. Crie e ative um ambiente virtual Python:
   * **Linux / macOS:**
     ```bash
     python3 -m venv .venv
     source .venv/bin/activate
     ```
   * **Windows (PowerShell):**
     ```powershell
     python -m venv .venv
     .venv\Scripts\Activate.ps1
     ```
3. Instale a dependência listada no `requirements.txt`:
   ```bash
   pip install -r requirements.txt
   ```
4. Caso o seu servidor PostgreSQL utilize porta diferente de `5432` ou outra senha para `app_reservas`, ajuste a variável `DB_CONFIG` no topo do arquivo `app.py`:
   ```python
   DB_CONFIG = "dbname=sistema_reservas user=app_reservas password=mugiwara host=localhost port=5432"
   ```
5. Inicie a aplicação:
   ```bash
   python app.py
   ```

---

## Passo 3: Roteiro Rápido de Teste via Menu CLI

Com o `app.py` em execução, as seguintes operações podem ser validadas diretamente pelo menu interativo:

1. **Criar Reserva (Opção `2`):**
   * Informe `ID Usuário: 1`, `ID Sala: 2`, `Início: 2026-12-22 08:00:00-03`, `Fim: 2026-12-22 10:00:00-03`.
   * *Resultado esperado:* Retorna o ID da reserva criada. Tentar inserir outra reserva sobreposta no mesmo horário/sala exibe a mensagem de erro tratada do PostgreSQL e realiza `rollback()`.
2. **Listar Agenda do Dia (Opção `1`):**
   * Informe `ID Sala: 2` e `Data: 2026-12-22`.
   * *Resultado esperado:* Exibe a reserva recém-criada consultando a view `v_agenda_dia`.
3. **Cancelar Reserva (Opção `3`):**
   * Informe o `ID da Reserva` gerado no passo 1 e `ID Usuário: 1`.
   * *Resultado esperado:* Altera o status para `CANCELADA` via stored function e grava o registro anterior e novo em `JSONB` na tabela `log_reserva`.
4. **Relatório Mensal de Ocupação (Opção `4`):**
   * Informe `2025-02-01` (mês populado pela massa de dados do `05_seed.sql`).
   * *Resultado esperado:* Exibe o consolidado de reservas, horas ocupadas e percentual de ocupação por sala a partir da `mv_ocupacao_mensal`.
