# ETL Vendas de Carros (SQL Server + SSIS)

Projeto ETL que lê um CSV de vendas de carros com dados sujos, carrega-o para uma tabela de staging no SQL Server, trata e valida os registos, e separa-os em **válidos** e **rejeitados** (com o motivo).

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
| `01_recriar_tabelas.sql` | Cria a base `ETL_Carros` e recria as tabelas em `NVARCHAR` (faz `DROP` das existentes) |
| `02_validacao.sql` | Consultas de validação e de consulta dos rejeitados |
| `03_restaurar_versao_anterior.sql` | Recria as tabelas na versão anterior (`VARCHAR`). Só para reverter |
| `04_tratar_com_sql.sql` | Alternativa: tratamento feito em SQL, para uma Execute SQL Task |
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

1. No SSMS, executar `01_recriar_tabelas.sql`.
2. Guardar o CSV numa pasta acessível (por exemplo `C:\Dados`) e apontar a conexão Flat File do pacote para ele (UTF-8, delimitador `;`, nomes de coluna na primeira linha).
3. No Visual Studio, abrir o projeto `Projeto_Carros` e confirmar a conexão OLE DB (`localhost`, base `ETL_Carros`, **Trust Server Certificate = True**).
4. Executar o **pacote completo** (clicar numa zona vazia do Fluxo de Controlo e premir F5). Não executar só uma tarefa, porque `Limpar staging` esvazia a staging.
5. Validar com `02_validacao.sql`.

### Fluxo do pacote

1. `Limpar staging` (Execute SQL Task): `TRUNCATE` de `stg_Vendas`, `Vendas_Limpa` e `Vendas_Rejeitadas`.
2. `Carregar staging` (Data Flow): Flat File Source -> OLE DB Destination (`stg_Vendas`).
3. `Tratar e Carregar` (Data Flow): OLE DB Source -> Derived Column (`Limpeza`) -> Derived Column (`Motivo`) -> Sort (remove duplicados por `NumVenda`) -> Conditional Split (`Motivo == ""`) -> `Vendas_Limpa` / `Vendas_Rejeitadas`.
   - Alternativa: Execute SQL Task com o conteúdo de `04_tratar_com_sql.sql`.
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
| `Cannot obtain IID_IColumnsInfo ... BULK` (7301) | O serviço do SQL Server não acede ao ficheiro (pasta de utilizador/OneDrive) | Pasta local com permissão ou Flat File Source |
| `SQLNCLI11 não está registado` | Driver antigo | Usar o Microsoft OLE DB Driver for SQL Server |
| Lista de conexões vazia no OLE DB Source | Conexão criada como ODBC | Criar conexão OLE DB |
| Conflito de páginas de código (65001 e 1252) | Mistura UTF-8 / `VARCHAR` | Usar `NVARCHAR` e `DT_WSTR` ou Conversão de Dados |
| `Motivo` não converte Unicode / não Unicode | `Motivo` é `DT_WSTR`, coluna é `VARCHAR` | `ALTER TABLE Vendas_Rejeitadas ALTER COLUMN Motivo NVARCHAR(30);` |
| `read-only column "ID"` | Coluna do ficheiro ligada à coluna automática | `<ignorar>` no mapeamento |
| `Invalid character value for cast specification` | Mapeamento para a coluna original em vez de `PrecoN`, `KmN`, `AnoN`, `DataN` | Corrigir mapeamentos ou usar `04_tratar_com_sql.sql` |
| `MaximumErrorCount` atingido | Resumo de erros anteriores | Ler a primeira mensagem de erro e corrigir a causa |

## Próximos passos

- Montar o Data Flow de exportação.
- Opcional: tabela de auditoria, deploy para SSISDB e agendamento (SQL Server Agent), painel no Power BI.
