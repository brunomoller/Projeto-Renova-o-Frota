### Capturas do Visual Studio

As figuras seguintes mostram o pacote `Projeto_Carros` tal como foi montado e executado.

&#91;image: Figura 1\]

*Figura 1 – Fluxo de Controlo: Limpar staging, Carregar staging e Tratar e Carregar (antes da execução).*

&#91;image: Figura 2\]

*Figura 2 – Data Flow Carregar staging: Flat File Source para OLE DB Destination (`stg_Vendas`).*

&#91;image: Figura 3\]

*Figura 3 – Data Flow Tratar e Carregar: Limpeza, Motivo, Remover Duplicados e divisão entre Validos e Rejeitados.*

&#91;image: Figura 4\]

*Figura 4 – Colunas derivadas da transformação Limpeza.*

&#91;image: Figura 5\]

*Figura 5 – Coluna derivada Motivo.*

&#91;image: Figura 6\]

*Figura 6 – Remover Duplicados (Sort): chave `NumVenda`, restantes colunas em passagem.*

&#91;image: Figura 7\]

*Figura 7 – Mapeamentos do destino Validos (`Vendas_Limpa`), com a coluna `ID` ignorada.*

&#91;image: Figura 8\]

*Figura 8 – Mapeamentos do destino Rejeitados (`Vendas_Rejeitadas`), incluindo `Motivo`, com `DataCarga` ignorada.*

&#91;image: Figura 9\]

*Figura 9 – Execução do fluxo de controlo completo: as três tarefas concluídas com sucesso.*
