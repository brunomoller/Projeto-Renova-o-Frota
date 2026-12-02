# Projeto ETL – Vendas de Carros

Ferramentas: SQL Server, Visual Studio (SSIS)
Autor: Bruno Möller
Data: 2 de dezembro de 2026

## Objetivo

Construir um processo ETL completo que lê um ficheiro CSV de vendas de carros com dados sujos, carrega-o para uma tabela de staging no SQL Server, trata e valida os registos, grava os registos válidos numa tabela final e os rejeitados numa tabela própria (com o motivo), e por fim exporta os resultados para ficheiros.
```
CSV  ->  stg_Vendas  ->  tratamento/validação  ->  Vendas_Limpa
                                               ->  Vendas_Rejeitadas
                                               ->  ficheiros CSV de saída
```
## Requisitos

- SQL Server (instância padrão, ligação por `localhost`)
- SSMS (ou `sqlcmd`)
- Visual Studio com a extensão **SQL Server Integration Services Projects**
- Driver **Microsoft OLE DB Driver for SQL Server**

## Ficheiros

| Ficheiro | Descrição |
|---|---|
| `vendas_carros_500.csv` | Dados de origem: 500 vendas + 12 duplicados (512 linhas), separador `;`, UTF-8 |
| `Script_Carros.sql` | Cria a base `ETL_Carros` e recria as tabelas em `NVARCHAR` (faz `DROP` das existentes) 
| `Validações_Carros.sql` |	Consultas de validação e de consulta dos válidos e rejeitados.
| `Package.dtsx` | Pacote SSIS (projeto `Projeto_Carros`) |

## Tabelas

- `stg_Vendas`: staging com os dados crus (tudo texto).
- `Vendas_Limpa`: registos válidos, com tipos corretos e `NumVenda` único.
- `Vendas_Rejeitadas`: registos rejeitados (valores originais) + coluna `Motivo`.

## Regras de tratamento

| Campo | Regra |
|---|---|
| Marca | Maiúsculas, sem espaços a mais |
| Combustivel | Maiúsculas, sem espaços, sem acentos |
| Cliente | Vazio passa a `NAO INFORMADO` |
| Preco | Vírgula decimal convertida; `DECIMAL(10,2)`; vazio rejeita (`Preco em falta`) |
| Quilometros | Inteiro; vazio ou negativo rejeita (`Km invalido`) |
| Ano | Inteiro entre 2012 e 2025; caso contrário rejeita (`Ano invalido`) |
| DataVenda | Aceita `yyyy-MM-dd` e `dd/MM/yyyy`; convertida para `DATE` |
| Duplicados | Removidos por `NumVenda` |

## Como executar

1. No SSMS, executar `Script_Carros.sql`.
2. Guardar o CSV numa pasta acessível (por exemplo `C:\Dados`) e apontar a conexão Flat File do pacote para ele (UTF-8, delimitador `;`, nomes de coluna na primeira linha).
3. No Visual Studio, abrir o projeto `Projeto_Carros` e confirmar a conexão OLE DB (`localhost`, base `ETL_Carros`, **Trust Server Certificate = True**).
4. Executar o **pacote completo** (clicar numa zona vazia do Fluxo de Controlo e premir F5). Não executar só uma tarefa, porque `Limpar staging` esvazia a staging.
5. Validar com `Validações_Carros.sql`.

### Fluxo do pacote

1. `Limpar staging` (Execute SQL Task): `TRUNCATE` de `stg_Vendas`, `Vendas_Limpa` e `Vendas_Rejeitadas`.
2. `Carregar staging` (Data Flow): Flat File Source -> OLE DB Destination (`stg_Vendas`).
3. `Tratar e Carregar` (Data Flow): OLE DB Source -> Derived Column (`Limpeza`) -> Derived Column (`Motivo`) -> Sort (remove duplicados por `NumVenda`) -> Conditional Split (`Motivo == ""`) -> `Vendas_Limpa` / `Vendas_Rejeitadas`.
4. `Exportar ficheiros` (Data Flow, a montar): `Vendas_Limpa` -> `vendas_tratadas.csv` e `Vendas_Rejeitadas` -> `vendas_rejeitadas.csv`.

## Resultados esperados

- `stg_Vendas`: 512 linhas (500 únicas)
- `Vendas_Limpa` + `Vendas_Rejeitadas` = 500
- Cerca de 30 rejeitados (estimativa)
- Nenhum `NumVenda` repetido em `Vendas_Limpa`
- Duas execuções seguidas dão os mesmos números

## Problemas comuns

| Mensagem | Causa provável | Solução |
|---|---|---|
| Erro 26 ao ligar | Nome de instância errado | Usar `localhost` |
| Conflito de páginas de código (65001 e 1252) | Mistura UTF-8 / `VARCHAR` | Usar `NVARCHAR` e `DT_WSTR` ou Conversão de Dados |
| `Motivo` não converte Unicode / não Unicode | `Motivo` é `DT_WSTR`, coluna é `VARCHAR` | `ALTER TABLE Vendas_Rejeitadas ALTER COLUMN Motivo NVARCHAR(30);` |
| `read-only column "ID"` | Coluna do ficheiro ligada à coluna automática | `<ignorar>` no mapeamento |