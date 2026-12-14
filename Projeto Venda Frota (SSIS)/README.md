# Renovação de Frota: ETL Carros + Aluguer

Projeto de integração de dados em SQL Server + SSIS que junta dois projetos anteriores (**venda de carros** e **aluguer de carros**) para responder a uma pergunta de negócio:

> **Quando é que um carro da frota de aluguer deixa de compensar (demasiados quilómetros) e passa para venda como usado?**

Resultado: uma base `ETL_Frota` com uma dimensão de **402 viaturas** e **406 alugueres**, classificando cada carro como *Ativo*, *A vigiar*, *Retirar* ou *Vendido*.

> ⚠️ **Aviso importante:** os ficheiros originais não tinham nenhuma chave em comum. A ligação entre vendas e frota (matrícula) e parte da quilometragem são **simuladas**. Ver [Limitações](#limitações-e-qualidade-dos-dados).

---

## 1. Ponto de partida

| Projeto | Base de dados | Tabela usada | Registos |
|---|---|---|---|
| Vendas de carros | `ETL_Carros` | `Vendas_Validas` | 460 vendas (jan 2023 a nov 2025) |
| Aluguer de carros | `ETL_Aluguer` | `aluguer_validos` | 406 alugueres, 402 matrículas (jan 2024 a jan 2026) |

O novo projeto parte das tabelas **válidas** (já limpas pelos projetos anteriores) e não das originais, para não repetir a limpeza nem recuperar linhas que já tinham sido rejeitadas.

## 2. Arquitetura

```
ETL_Carros.Vendas_Validas ──┐
                            ├─► ETL_Frota.stg_vendas ──┐
ETL_Aluguer.aluguer_validos ┤                           ├─► Tratar Frota ─► dim_viatura (402)
                            ├─► ETL_Frota.stg_frota ───┘                         │
                            └─► ETL_Frota.stg_aluguer ─► Carregar Aluguer ─► fact_aluguer (406)
                                                         (rejeitados → viaturas_rejeitadas / aluguer_rejeitados)
```

Uma só ligação OLE DB (`ETL_Frota`); as bases de origem são lidas com o nome completo (`ETL_Carros.dbo...`, `ETL_Aluguer.dbo...`).

## 3. O que fizemos (cronologia)

1. **Ideia:** juntar os dois projetos. Um carro de aluguer sai da frota quando fica obsoleto ou com muitos quilómetros e passa a ser vendido.
2. **Problema:** o aluguer tinha matrícula mas não quilometragem; as vendas tinham quilometragem mas não matrícula. Sem chave comum, não havia ligação possível.
3. **Solução (simulada):** criar a coluna `matricula` em `Vendas_Validas`, atribuindo a 50 vendas matrículas reais da frota, e simular a quilometragem dos restantes carros (ver secção 5).
4. **ETL em SSIS:** projeto `Renovacao_Frota` com staging, tratamento da frota, carga dos alugueres, rejeitados e log de erros.
5. **Validação:** contagens finais conferidas no SSMS.

## 4. Como fizemos

### 4.1 Preparar as bases (SSMS)
- `adicionar_matriculas_frota.sql`, **parte 1**: acrescenta `matricula` a `ETL_Carros.dbo.Vendas_Validas` e preenche-a por `NumVenda`.
- `criar_ETL_Frota.sql`: cria a base `ETL_Frota` com 3 tabelas de staging, `dim_viatura`, `fact_aluguer`, 2 tabelas de rejeitados, `log_etl` e as views `vw_plano_substituicao` e `vw_receita_viatura`.

> `criar_frota_viaturas.sql` (tabela `frota_viaturas`) acabou por **não ser usada**: a frota passou a ser montada diretamente a partir de `aluguer_validos`.

### 4.2 Control Flow (SSIS)

```
[Extrair para Staging] ─► [Tratar Frota] ─► [Carregar Aluguer]
```

- **Extrair para Staging** (Execute SQL Task): `TRUNCATE` das tabelas de destino e três `INSERT … SELECT` para as tabelas `stg_`. A frota é uma linha por matrícula (aluguer mais recente), com a quilometragem das vendas quando existe e simulada (`CHECKSUM` da matrícula, sempre o mesmo valor) quando não existe.
- **Event Handler OnError:** grava `System::SourceName` e `System::ErrorDescription` em `log_etl`.

### 4.3 Data Flow "Tratar Frota"

`stg_frota` → **Normalizar** → **Conditional Split** → **Lookup às vendas** → estado → **Union All** → `dim_viatura`

| Componente | O que faz |
|---|---|
| Derived Column `Normalizar` | `matricula_L` e `marca_L` em maiúsculas, `combustivel_L` sem acentos (Gasóleo→Diesel, Híbrido→Hibrido, Elétrico→Eletrico) e `Motivo` de rejeição |
| Conditional Split | `Rejeitado` se `LEN(Motivo) > 0` (matrícula inválida ou quilometragem ≤ 0); caso contrário `Valido` |
| Lookup `Vendas por matrícula` | Procura a matrícula em `stg_vendas`; *no match* é redirecionado |
| Derived Column `Vendido` | Se encontrou: `estado_frota = "Vendido"` |
| Derived Column `Estado por km` | Se não encontrou: aplica as regras de quilometragem (secção 4.5) |
| Union All | Junta as duas ramificações |

### 4.4 Data Flow "Carregar Aluguer"

`stg_aluguer` → Derived Column (`regiao_L`: o texto `"NULL"` passa a `"Desconhecida"`; matrícula normalizada) → **Lookup "Viatura existe"** em `dim_viatura` → `fact_aluguer` (match) ou `aluguer_rejeitados` (no match).

### 4.5 Regras de estado da frota

| Estado | Condição |
|---|---|
| **Vendido** | a matrícula existe nas vendas |
| **Retirar** | 150 000 km ou mais |
| **A vigiar** | 120 000 a 149 999 km |
| **Ativo** | menos de 120 000 km |

## 5. Resultados

| Tabela | Linhas |
|---|---|
| `stg_vendas` | 460 |
| `stg_frota` / `dim_viatura` | 402 |
| `stg_aluguer` / `fact_aluguer` | 406 |
| `viaturas_rejeitadas` / `aluguer_rejeitados` | 0 |

| Estado | Viaturas |
|---|---|
| Ativo | 211 |
| A vigiar | 47 |
| Retirar | 94 |
| **Vendido** | **50** |

---

## 6. Storytelling: os 50 carros que saíram da frota

> *Lê esta secção como uma narrativa construída sobre dados parcialmente simulados: os números são reais dos ficheiros, mas a ligação carro a carro foi atribuída por regras (secção 7). Serve para exemplificar o tipo de análise, não como conclusão de negócio.*

### Capítulo 1: quem são

De 402 viaturas, **50 já deixaram a frota** (12,4%). Equivalem a 11% das 460 vendas registadas. São carros do dia a dia, não de luxo: dominam **Peugeot (10)**, **Ford (8)**, **Nissan (7)** e **Opel (7)**; os modelos mais frequentes são o **Ford Focus (8)**, o **Nissan Qashqai (7)** e o **Opel Corsa (7)**. Quanto ao combustível, 19 são a gasolina, 13 diesel, 12 híbridos e 6 elétricos.

### Capítulo 2: o calendário da saída

A primeira venda é de **31 de maio de 2024** e a última de **25 de novembro de 2025**. O ritmo acelerou: **17 saíram em 2024 e 33 em 2025**. Depois do último aluguer, o carro esperou em média **207 dias** até ser vendido (mediana de 168). O mais rápido saiu **20 dias** depois de ser devolvido; o mais demorado, **617 dias**.

### Capítulo 3: nem todos saíram por desgaste

A hipótese inicial era que os carros saem por excesso de quilómetros. Os dados contam outra coisa: a quilometragem média dos vendidos é de **cerca de 102 mil km**, *abaixo* dos 114 mil km das restantes vendas. Só **10 dos 50** ultrapassavam os 150 000 km da regra de "Retirar"; **12 tinham menos de 60 000 km**. Ou seja, a frota não se renova apenas pelo critério de quilómetros: o ano do carro, o modelo ou uma oportunidade de venda também parecem pesar.

### Capítulo 4: o que renderam em aluguer

Cada um dos 50 aparece com **um único aluguer** na janela de dados, e todos juntos geraram cerca de **16 800 €** (média de **336 € por carro**, ligeiramente abaixo dos 380 € da frota em geral). O Nissan Qashqai `00-XF-59` foi a estrela, com **1 478 €** em aluguer e uma venda de **42 053 €**.

### Capítulo 5: o que valeram na venda

As 50 vendas somaram cerca de **1,30 milhões de euros**, com um preço médio de **25 936 €** (mínimo de 7 102 €, máximo de 44 984 €). O preço de venda é cerca de **77 vezes** o que os carros renderam em aluguer. Atenção: sem o custo de compra não se pode falar de lucro; é uma comparação de ordens de grandeza, não de rentabilidade.

### Capítulo 6: e os que ficam?

Dos 352 carros que continuam na frota, **94 já cumprem a regra de saída**, **47** estão a vigiar e **211** estão ativos. Esses 94 são a fila natural de substituição, e a pergunta seguinte é *quanto se pode recuperar* se forem vendidos ao preço médio de mercado dos modelos equivalentes (próximo passo).

---

## 7. Limitações e qualidade dos dados

- **A ligação vendas ↔ frota é simulada.** As 50 matrículas foram atribuídas a vendas com a mesma marca, modelo e combustível, ano de fabrico compatível com o primeiro aluguer e venda posterior ao último aluguer, sem repetir viaturas. Não são correspondências descobertas nos dados. As restantes 410 vendas ficaram com matrículas fictícias.
- **A quilometragem dos 352 carros não vendidos é simulada** (entre 5 000 e 199 999 km), pelo que os estados Ativo / A vigiar / Retirar dependem dessa simulação.
- **Erros herdados da origem:** a viatura `DE-96-QB` aparece como *Volkswagen Classe C* (o `Classe C` é um modelo Mercedes) e as matrículas `AB-12-CD` e `AA-11-BB` repetem-se em 3 alugueres cada, com carros diferentes. Não foram corrigidas neste projeto.
- **Combustível das vendas:** há elétricos com modelos de combustão, o que é incoerente.
- **Sem custo de compra:** não há dados para calcular lucro por viatura.
- **Dados pessoais:** nome, NIF, e-mail e telefone dos clientes do aluguer ficam de fora do staging, porque a análise não os usa.

## 8. Próximos passos

1. **Power BI:** ligar `dim_viatura`, `fact_aluguer`, `vw_plano_substituicao` e `vw_receita_viatura`, com relação `dim_viatura[matricula]` (1) → `fact_aluguer[matricula]` (N).
2. **Medidas DAX:** receita de aluguer (excluindo cancelados), viaturas a retirar, receita por viatura.
3. **Valor recuperável:** preço médio de venda por marca e modelo aplicado aos 94 carros a retirar.
4. **Limpar a origem:** regra de validação marca/modelo e matrículas duplicadas com carros diferentes.

## 9. Ficheiros

| Ficheiro | Para que serve |
|---|---|
| `criar_ETL_Frota.sql` | Cria a base `ETL_Frota`, as tabelas e as views |
| `adicionar_matriculas_frota.sql` | Parte 1: acrescenta e preenche `matricula` nas vendas |
| `criar_frota_viaturas.sql` | Não usado na versão final |
| `vendas_com_matricula.csv` | Vendas com matrícula (apoio e conferência) |
| `Renovacao_Frota` (projeto SSIS) | Pacote `Package.dtsx` com o ETL completo |

**Stack:** SQL Server · SSIS (Visual Studio) · SSMS · Power BI
