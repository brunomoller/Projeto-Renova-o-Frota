# 🚗 Projeto BI: Dashboard de Vendas Auto | Portugal

![Status](https://img.shields.io/badge/Status-Conclu%C3%ADdo-brightgreen)
![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?logo=powerbi&logoColor=black)
![Tabular Editor](https://img.shields.io/badge/Tabular%20Editor-2.29-blue)
![SSIS](https://img.shields.io/badge/ETL-SSIS%20%2F%20Visual%20Studio-CC2927)
![Azure DevOps](https://img.shields.io/badge/CI%2FCD-Azure%20DevOps%20%26%20Git-0078D7?logo=azuredevops)

Documentação técnica e funcional da arquitetura ponta a ponta (*End-to-End*) desenvolvida para análise comercial do setor automóvel em Portugal, integrando ingestão de dados via **SSIS**, modelação semântica avançada no **Tabular Editor 2.29**, visualização no **Power BI** e versionamento contínuo no **Azure DevOps**.

---

## 📑 Índice
1. [Arquitetura e Estrutura do Repositório](#-arquitetura-e-estrutura-do-repositório)
2. [Etapas de Desenvolvimento & Evidências Visuais](#-etapas-de-desenvolvimento--evidências-visuais)
   - [1. Atualização do Dashboard com `Vendas_Validas`](#1-atualização-do-dashboard-com-vendas_validas)
   - [2. Ligação ao Tabular Editor 2.29](#2-ligação-ao-tabular-editor-229)
   - [3. Higienização de Metadados (`Summarize By: None`)](#3-higienização-de-metadados-summarize-by-none)
   - [4. Novos KPIs Estratégicos do Setor Automóvel](#4-novos-kpis-estratégicos-do-setor-automóvel)
   - [5. Inteligência Temporal Dinâmica (`Calculation Group`)](#5-inteligência-temporal-dinâmica-calculation-group)
   - [6. Organização do Painel de Dados (`Display Folders`)](#6-organização-do-painel-de-dados-display-folders)
   - [7. Controlo de Versões no Visual Studio (`Commit & Push`)](#7-controlo-de-versões-no-visual-studio-commit--push)
   - [8. Decomposição do Modelo em Ficheiros JSON / BIM](#8-decomposição-do-modelo-em-ficheiros-json--bim)
   - [9. Sincronização Completa no Azure DevOps](#9-sincronização-completa-no-azure-devops)
3. [Dicionário de Medidas DAX](#-dicionário-de-medidas-dax)

---

## 🗂️ Arquitetura e Estrutura do Repositório

```text
BI-Estágio/
├── Projeto Carros (SSIS)/
│   ├── Dados/                      # Ficheiros fonte brutos
│   ├── Dados Transformados/        # Outputs tratados pelo pipeline ETL
│   ├── Projeto SSIS/               # Pacotes Integration Services (Visual Studio)
│   ├── SQL/                        # Scripts de base de dados e validação
│   ├── Dashboard_Vendas_Validas.pbix # Relatório interativo Power BI
│   └── README.md                   # Documentação do projeto
├── Tabular/                        # Metadados exportados pelo Tabular Editor 2.29
│   ├── cultures/                   # Configurações regionais (pt-PT)
│   ├── expressions/                # Expressões partilhadas
│   ├── relationships/              # Relações do modelo
│   ├── tables/                     # Definições JSON de tabelas, medidas e Calculation Groups
│   ├── database.json               # Configuração global da base de dados tabular
│   └── Tabular_Carros.bim          # Ficheiro mestre do modelo tabular
└── .gitignore                      # Regras de exclusão de ficheiros temporários
```

---

## 🚀 Etapas de Desenvolvimento & Evidências Visuais

### 1. Atualização do Dashboard com `Vendas_Validas`
Atualização do relatório interativo alimentado pelos registos validados no processo de ETL, apresentando os principais indicadores comerciais (**€ 11.876.175,03** em vendas totais, **€ 25.817,77** de ticket médio, **460** viaturas vendidas e **16** clientes), evolução mensal, ranking Top 10 modelos e distribuição por regiões de Portugal.

![Dashboard Power BI](docs/imagens/01_dashboard_powerbi.png)

---

### 2. Ligação ao Tabular Editor 2.29
Conexão direta entre a instância local do Power BI Desktop (`Dashboard_Vendas_Validas.pbix`) e o **Tabular Editor 2.29**, separando estruturalmente a tabela de dados (`Vendas_Validas`), a tabela dedicada de métricas (`Medidas DAX`) e o grupo de cálculo (`Inteligência Temporal`).

![Ligação Tabular Editor](docs/imagens/02_ligacao_tabular.png)

---

### 3. Higienização de Metadados (`Summarize By: None`)
Alteração da propriedade de sumarização padrão (*Summarize By*) de `Sum` para **`None`** nas colunas numéricas descritivas (`NumVenda`, `Ano` e `Quilometros`), eliminando o risco de somas acidentais nos relatórios.

![Alteração Summarize By](docs/imagens/03_summarize_none.png)

---

### 4. Novos KPIs Estratégicos do Setor Automóvel
Criação de três novas métricas analíticas orientadas ao negócio automóvel para avaliar o perfil da frota comercializada, a produtividade da equipa comercial e a recorrência de compra dos clientes:
* `KM Médio`
* `Média Vendas p/ Vendedor`
* `Vendas p/ Cliente`

![Novas Medidas DAX](docs/imagens/04_novas_medidas.png)

---

### 5. Inteligência Temporal Dinâmica (`Calculation Group`)
Implementação do grupo de cálculo **`Inteligência Temporal`** utilizando a função `SELECTEDMEASURE()` e a coluna `DataVenda`, com três itens reutilizáveis (`Atual`, `Acumulado (YTD)` e `YoY`). Permite aplicar comparações temporais dinâmicas a qualquer métrica sem duplicar fórmulas DAX.

![Calculation Group Inteligência Temporal](docs/imagens/05_calculation_group.png)

---

### 6. Organização do Painel de Dados (`Display Folders`)
Estruturação de todas as 10 medidas em pastas temáticas numeradas (`01. Vendas e Receita`, `02. Volume e Clientes` e `03. Inteligência Temporal`), ocultação da coluna técnica vazia da tabela de medidas e padronização das máscaras de formatação (moeda `€`, inteiros, decimais e percentagens).

![Painel de Dados Organizado](docs/imagens/06_display_folders.png)

---

### 7. Controlo de Versões no Visual Studio (`Commit & Push`)
Integração das alterações do projeto no fluxo Git através do **Visual Studio**, registando o histórico com mensagens descritivas (*Commit*) e sincronizando com o repositório remoto (`origin/master`).

![Git Commit e Push Visual Studio](docs/imagens/07_git_commit_push.png)

---

### 8. Decomposição do Modelo em Ficheiros JSON / BIM
Exportação dos metadados do modelo tabular (*Save to Folder*) para a pasta local `BI-Estágio\Tabular`, decompondo o modelo em ficheiros JSON legíveis (`cultures`, `expressions`, `relationships`, `tables`, `database.json` e `Tabular_Carros.bim`) para comparação linha a linha no Git.

![Ficheiros JSON Tabular](docs/imagens/08_ficheiros_json_tabular.png)

---

### 9. Sincronização Completa no Azure DevOps
Consolidação de todas as camadas do projeto (ETL SSIS, SQL, Modelo Tabular e Dashboard Power BI) num repositório centralizado no **Azure DevOps**, garantindo rastreabilidade e manutenção colaborativa.

![Repositório Azure DevOps](docs/imagens/09_azure_devops_repo.png)

---

## 📊 Dicionário de Medidas DAX

| Pasta (`Display Folder`) | Medida | Fórmula DAX | Formato |
| :--- | :--- | :--- | :--- |
| `01. Vendas e Receita` | **Total de Vendas** | `SUM(Vendas_Validas[Preco])` | `€ #,##0.00` |
| `01. Vendas e Receita` | **Venda Média** | `AVERAGE(Vendas_Validas[Preco])` | `€ #,##0.00` |
| `01. Vendas e Receita` | **Vendas %** | `DIVIDE([Total de Vendas], CALCULATE([Total de Vendas], ALL(Vendas_Validas)))` | `0.00%` |
| `01. Vendas e Receita` | **Média Vendas p/ Vendedor** | `DIVIDE([Total de Vendas], DISTINCTCOUNT(Vendas_Validas[Vendedor]))` | `€ #,##0.00` |
| `02. Volume e Clientes` | **N.º Vendas** | `COUNTROWS(Vendas_Validas)` | `#,##0` |
| `02. Volume e Clientes` | **N.º Clientes** | `DISTINCTCOUNT(Vendas_Validas[Cliente])` | `#,##0` |
| `02. Volume e Clientes` | **Vendas p/ Cliente** | `DIVIDE([N.º Vendas], [N.º Clientes])` | `#,##0.00` |
| `02. Volume e Clientes` | **KM Médio** | `AVERAGE(Vendas_Validas[Quilometros])` | `#,##0` |
| `03. Inteligência Temporal` | **Vendas YoY** | `CALCULATE([Total de Vendas], SAMEPERIODLASTYEAR(Vendas_Validas[DataVenda]))` | `€ #,##0.00` |
| `03. Inteligência Temporal` | **Vendas YoY %** | `DIVIDE([Total de Vendas] - [Vendas YoY], [Vendas YoY])` | `0.00%` |
