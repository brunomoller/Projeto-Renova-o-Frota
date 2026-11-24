CREATE DATABASE CarrosDW;
GO
USE CarrosDW;
GO

CREATE SCHEMA stg;
GO

-- Staging: tudo em texto, para o SSIS nunca falhar na leitura
CREATE TABLE stg.Carros (
    ID              NVARCHAR(50),
    Marca           NVARCHAR(100),
    Modelo          NVARCHAR(100),
    Ano             NVARCHAR(50),
    Cor             NVARCHAR(50),
    Combustivel     NVARCHAR(50),
    Quilometros     NVARCHAR(50),
    Preco           NVARCHAR(50),
    DataVenda       NVARCHAR(50),
    Concessionario  NVARCHAR(100),
    Email_Cliente   NVARCHAR(200)
);

-- Destino: dados limpos e com os tipos corretos
CREATE TABLE dbo.Carros (
    CarroID         INT            NOT NULL PRIMARY KEY,
    Marca           NVARCHAR(50)   NOT NULL,
    Modelo          NVARCHAR(50)   NOT NULL,
    Ano             SMALLINT       NOT NULL,
    Cor             NVARCHAR(30)   NULL,
    Combustivel     NVARCHAR(30)   NOT NULL,
    Quilometros     INT            NULL,
    Preco           DECIMAL(10,2)  NOT NULL,
    DataVenda       DATE           NOT NULL,
    Concessionario  NVARCHAR(50)   NULL,
    Email_Cliente   NVARCHAR(150)  NULL,
    DataCarga       DATETIME2      NOT NULL DEFAULT SYSDATETIME()
);

-- Rejeitados: linhas originais + motivo
CREATE TABLE dbo.Carros_Rejeitados (
    ID              NVARCHAR(50),
    Marca           NVARCHAR(100),
    Modelo          NVARCHAR(100),
    Ano             NVARCHAR(50),
    Cor             NVARCHAR(50),
    Combustivel     NVARCHAR(50),
    Quilometros     NVARCHAR(50),
    Preco           NVARCHAR(50),
    DataVenda       NVARCHAR(50),
    Concessionario  NVARCHAR(100),
    Email_Cliente   NVARCHAR(200),
    MotivoRejeicao  NVARCHAR(200),
    DataCarga       DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO