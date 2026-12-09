# Pipeline ETL — Gestão e Qualidade de Dados de Aluguer de Viaturas

Projeto ETL – Aluguer de Carros
Ferramentas: SQL Server, Visual Studio (SSIS)
Autor: Bruno Möller
Data: 7 de dezembro de 2026

Projeto de **Extração, Transformação e Carga (ETL)** desenvolvido em **SQL Server Integration Services (SSIS)** e **SQL Server (T-SQL)** para ingestão, limpeza, deduplicação e auditoria de dados de aluguer automóvel.


## Visão Geral

O objetivo deste pipeline é automatizar o tratamento de ficheiros CSV de alugueres (`aluguer_original.csv`), assegurando que apenas registos íntegros, normalizados e livres de duplicados chegam à tabela analítica final, enquanto todos os registos inválidos são isolados com o diagnóstico detalhado do erro.

### Fluxo de Dados
1. **Staging (`dbo.aluguer_original`):** Ingestão dos dados brutos após limpeza da carga anterior.
2. **Limpeza & Normalização:** Remoção de espaços extras, formatação de matrículas/NIFs, conversão segura de datas e valores monetários.
3. **Auditoria & Validação:** Avaliação de 19 regras de qualidade de dados e geração de log de erros na coluna `Motivo`.
4. **Deduplicação & Roteamento:** Remoção de IDs duplicados e divisão entre **Válidos** e **Rejeitados**.
5. **Refinamento T-SQL:** Correção de codificação de acentos e capitalização de nomes próprios (*Title Case*).

---

## Tecnologias Utilizadas

* **SQL Server Integration Services (SSIS)** — Orquestração e fluxo de dados (Visual Studio / SSDT)
* **Microsoft SQL Server & SSMS** — Armazenamento relacional, restrições de integridade e pós-processamento T-SQL

---

## Estrutura da Base de Dados (`ETL_Aluguer`)

* **`dbo.aluguer_original`:** Tabela de *staging* para receção dos dados crus do CSV.
* **`dbo.aluguer_validos`:** Tabela final com restrições `PRIMARY KEY`, `NOT NULL` e `CHECK (Data_Devolucao >= Data_Levantamento)`.
* **`dbo.aluguer_rejeitados`:** Tabela de auditoria que preserva os dados originais, a data de rejeição (`SYSDATETIME()`) e a coluna `Motivo` com todas as inconsistências detetadas.

---

## Regras de Qualidade de Dados Implementadas

Os registos são encaminhados para `dbo.aluguer_rejeitados` sempre que falham em qualquer um dos seguintes critérios:
* **Identificação e Contacto:** `ID_Aluguer` vazio ou duplicado; `Cliente` ou `Telefone` vazios; `NIF` com tamanho diferente de 9 dígitos; `Email` sem formato válido (`@`).
* **Viatura e Contrato:** `Matricula`, `Marca`, `Modelo`, `Categoria`, `Combustivel`, `Seguro`, `Forma_Pagamento`, `Regiao` ou `Estado` vazios/inválidos.
* **Datas e Valores:** Datas inválidas ou `Data_Devolucao < Data_Levantamento`; `Dias`, `Preco_Diario` ou `Valor_Total` nulos, zero ou negativos.

---

## Como Executar

1. **Criar a Base de Dados e Tabelas:**
   * Execute os scripts DDL no SQL Server Management Studio (SSMS) para criar a base de dados `ETL_Aluguer` e as tabelas `aluguer_original`, `aluguer_validos` e `aluguer_rejeitados`.
2. **Configurar as Conexões no SSIS:**
   * Atualize o caminho do ficheiro no *Flat File Connection Manager* (`aluguer_original.csv`).
   * Ajuste o servidor no *OLE DB Connection Manager* para a sua instância local do SQL Server.
3. **Executar o Pacote:**
   * Abra a solução no Visual Studio e inicie a execução (`F5`).
4. **Validar Resultados:**
   ```sql
   USE ETL_Aluguer;
   SELECT COUNT(*) AS Total_Original FROM dbo.aluguer_original;
   SELECT COUNT(*) AS Total_Validos FROM dbo.aluguer_validos;
   SELECT COUNT(*) AS Total_Rejeitados FROM dbo.aluguer_rejeitados;
   ```
