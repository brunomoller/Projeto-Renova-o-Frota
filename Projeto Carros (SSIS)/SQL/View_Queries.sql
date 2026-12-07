USE ETL_Carros

GO

--Views de dimensão (esquema em estrela)
--Em vez de ter tudo numa tabela larga, separas as dimensões e ligas por relações no modelo:

CREATE VIEW dbo.vw_DimVendedor AS
SELECT DISTINCT Vendedor FROM dbo.Vendas_Validas WHERE Vendedor IS NOT NULL;
GO

CREATE VIEW dbo.vw_DimVeiculo AS
SELECT DISTINCT Marca, Modelo, Ano, Combustivel, Cor
FROM dbo.Vendas_Validas;
GO

CREATE VIEW dbo.vw_DimCliente AS
SELECT DISTINCT Cliente, Regiao FROM dbo.Vendas_Validas;

--lista com duplicados nos rejeitados
CREATE VIEW dbo.vw_Vendas_Duplicadas AS
SELECT *
FROM (
    SELECT *,
           COUNT(*) OVER (PARTITION BY NumVenda) AS NumRepeticoes,
           ROW_NUMBER() OVER (PARTITION BY NumVenda ORDER BY ID DESC) AS Ordem
    FROM dbo.stg_Vendas
) t
WHERE NumRepeticoes > 1;
GO

select * from vw_Vendas_Duplicadas

-- View agregada (resumo)

CREATE VIEW dbo.vw_Vendas_Mensal AS
SELECT YEAR(DataVenda) AS Ano, MONTH(DataVenda) AS Mes, Marca,
       COUNT(*) AS NumVendas, SUM(Preco) AS Receita
FROM dbo.Vendas_Validas
WHERE Preco > 0
GROUP BY YEAR(DataVenda), MONTH(DataVenda), Marca;
GO

select * from vw_Vendas_Mensal

GO

SELECT * FROM vw_DimCliente
SELECT * FROM vw_DimVeiculo
SELECT * FROM vw_DimVendedor

SELECT *
FROM Vendas_Validas



-- Correr caso a tabela apareça como Varchar:
--PRECO
SELECT ID, NumVenda, Preco
FROM dbo.Vendas_Validas
WHERE Preco IS NOT NULL
  AND TRY_CAST(REPLACE(REPLACE(REPLACE(LTRIM(RTRIM(Preco)), '€', ''), ' ', ''), ',', '.') AS decimal(12,2)) IS NULL;
-- DATA
BEGIN TRAN;

UPDATE dbo.Vendas_Validas
SET DataVenda = CONVERT(varchar(10),
        COALESCE(
            TRY_CONVERT(date, LTRIM(RTRIM(DataVenda)), 103),
            TRY_CONVERT(date, LTRIM(RTRIM(DataVenda)), 105),
            TRY_CONVERT(date, LTRIM(RTRIM(DataVenda)), 23)
        ), 23)   -- guarda tudo como yyyy-mm-dd
WHERE DataVenda IS NOT NULL;

COMMIT;
--MUDAR COLUNAS
ALTER TABLE dbo.Vendas_Validas ALTER COLUMN DataVenda   date NULL;
ALTER TABLE dbo.Vendas_Validas ALTER COLUMN Ano         int  NULL;
ALTER TABLE dbo.Vendas_Validas ALTER COLUMN Quilometros int  NULL;
