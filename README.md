# BI-Estágio — ETL de Limpeza de Dados de Carros

  

**Organização:** GrupoJAP-DMC  

**Projeto:** BI-Estágio  

**Autor:** Bruno Möller  

**Última atualização:** 24 de novembro de 2026  

  

---

  

## Descrição do projeto

  

Pipeline ETL desenvolvido em Python (Pandas) para limpeza, validação e padronização de um ficheiro CSV de vendas de automóveis.  

O objetivo é produzir um ficheiro tratado com dados de qualidade, registando todos os problemas encontrados num ficheiro de auditoria separado.

  

---

  

## Estrutura do repositório

  

```

BI-Estagio/

├── dados/

│   ├── Carros.csv                  ← ficheiro de origem

│   ├── carros_tratado.csv          ← saída: dados limpos (campos inválidos = NULL)

│   └── carros_rejeitados.csv       ← saída: auditoria de registos problemáticos

├── python/

│   └── limpar_carros.py            ← script ETL principal

├── sql/

│   └── 01_criar_tabelas.sql        ← script de criação das tabelas (SQL Server)

├── ssis/                           ← pacote SSIS (a desenvolver)

├── docs/

│   └── relatorio_etl_carros.md     ← relatório completo do ETL

└── README.md                       ← este ficheiro

```

  

---

  

## Como executar

  

### Pré-requisitos

- Python 3.8 ou superior

- Biblioteca Pandas (`pip install pandas`)

  

### Comando

```bash

# A partir da raiz do repositório

python python/limpar_carros.py dados/Carros.csv dados

```

  

Os ficheiros `carros_tratado.csv` e `carros_rejeitados.csv` são criados (ou substituídos) na pasta `dados/`.

  

### Saída esperada no terminal

```

Linhas lidas:              35

Linhas no CSV tratado:     35

  - com todos os campos OK: 26

  - com campos NULL:        9

Duplicados (só no rejeit.): 12

Emails inválidos -> NULL:  1

  

Linhas no CSV rejeitados:  21

```

  

---

  

## Regras de limpeza

  

| Campo | Regra |

|---|---|

| Marca | Remoção de espaços; normalização de capitalização; `VW → Volkswagen`, `Mercedes → Mercedes-Benz`, `Citroen → Citroën` |

| Modelo | Remoção de espaços; normalização; `serie 3 → Série 3` |

| Cor | Normalização; `Cinza → Cinzento` |

| Combustivel | Padronização: `Gasolina`, `Diesel`, `Elétrico`, `Híbrido`; `Gasóleo → Diesel`, etc. |

| Concessionario | Normalização; `Evora → Évora`, `Setubal → Setúbal` |

| Quilometros | Remove `km`, espaços e pontos; negativo → `NULL` |

| Preco | Remove `€`; converte formatos mistos; negativo ou zero → `NULL` |

| DataVenda | Aceita `YYYY-MM-DD` e `DD/MM/YYYY`; data impossível → `NULL` |

| Email_Cliente | Valida formato `x@y.z`; inválido → `NULL` |

  

---

  

## Resultados do ETL

  

| Métrica | Valor |

|---|---|

| Linhas lidas | 35 |

| Linhas no CSV tratado | 35 |

| — com todos os campos OK | 26 |

| — com campos NULL | 9 |

| Duplicados identificados | 12 |

| Erros de dados | 9 |

  

Consulta o [relatório completo](docs/relatorio_etl_carros.md) para o detalhe de cada registo problemático.

  

---

  

## Próximos passos

  

- [ ] Reproduzir o ETL num pacote SSIS no Visual Studio 2022.

- [ ] Criar as tabelas SQL Server (`stg.Carros`, `dbo.Carros`, `dbo.Carros_Rejeitados`).

- [ ] Publicar o pacote no catálogo SSISDB e agendar com o SQL Server Agent.

- [ ] Ligar os dados tratados a um relatório Power BI.