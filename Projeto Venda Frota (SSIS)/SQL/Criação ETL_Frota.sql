-- Base de destino do projeto SSIS Renovacao_Frota
-- Executar no SSMS antes de montar o pacote (SQL Server 2016 ou superior)

IF DB_ID('ETL_Frota') IS NULL CREATE DATABASE ETL_Frota;
GO
USE ETL_Frota;
GO

-- Limpar (permite repetir o script)
DROP VIEW  IF EXISTS dbo.vw_plano_substituicao;
DROP VIEW  IF EXISTS dbo.vw_receita_viatura;
DROP TABLE IF EXISTS dbo.stg_vendas, dbo.stg_frota, dbo.stg_aluguer,
                     dbo.dim_viatura, dbo.fact_aluguer,
                     dbo.viaturas_rejeitadas, dbo.aluguer_rejeitados, dbo.log_etl;
GO

-- Staging (cópia das origens, sem dados pessoais do aluguer)
CREATE TABLE dbo.stg_vendas (
    NumVenda NVARCHAR(20), Marca NVARCHAR(50), Modelo NVARCHAR(50), Ano INT,
    Combustivel NVARCHAR(30), Quilometros INT, Preco DECIMAL(12,2),
    DataVenda DATE, Regiao NVARCHAR(30), Matricula NVARCHAR(10));

CREATE TABLE dbo.stg_frota (
    matricula NVARCHAR(10), marca NVARCHAR(50), modelo NVARCHAR(50),
    combustivel NVARCHAR(30), ultima_regiao NVARCHAR(30),
    quilometragem INT, origem_km NVARCHAR(20));

CREATE TABLE dbo.stg_aluguer (
    id_aluguer NVARCHAR(20), regiao NVARCHAR(30), categoria NVARCHAR(30),
    matricula NVARCHAR(10), data_inicio DATE, data_fim DATE, dias INT,
    preco_dia DECIMAL(10,2), total DECIMAL(10,2), estado NVARCHAR(20));

-- Destino
CREATE TABLE dbo.dim_viatura (
    matricula NVARCHAR(10) NOT NULL PRIMARY KEY,
    marca NVARCHAR(50), modelo NVARCHAR(50), combustivel NVARCHAR(30),
    ultima_regiao NVARCHAR(30), quilometragem INT, origem_km NVARCHAR(20),
    estado_frota NVARCHAR(20),
    num_venda NVARCHAR(20) NULL, data_venda DATE NULL, preco_venda DECIMAL(12,2) NULL,
    data_carga DATETIME NOT NULL DEFAULT GETDATE());

CREATE TABLE dbo.fact_aluguer (
    id_aluguer NVARCHAR(20) NOT NULL PRIMARY KEY,
    matricula NVARCHAR(10), regiao NVARCHAR(30), categoria NVARCHAR(30),
    data_inicio DATE, data_fim DATE, dias INT,
    preco_dia DECIMAL(10,2), total DECIMAL(10,2), estado NVARCHAR(20),
    data_carga DATETIME NOT NULL DEFAULT GETDATE());

-- Rejeitados e log
CREATE TABLE dbo.viaturas_rejeitadas (
    matricula NVARCHAR(10), marca NVARCHAR(50), modelo NVARCHAR(50),
    quilometragem INT, motivo NVARCHAR(100),
    data_carga DATETIME NOT NULL DEFAULT GETDATE());

CREATE TABLE dbo.aluguer_rejeitados (
    id_aluguer NVARCHAR(20), matricula NVARCHAR(10), motivo NVARCHAR(100),
    data_carga DATETIME NOT NULL DEFAULT GETDATE());

CREATE TABLE dbo.log_etl (
    id INT IDENTITY PRIMARY KEY, tarefa NVARCHAR(200), mensagem NVARCHAR(2000),
    data_log DATETIME NOT NULL DEFAULT GETDATE());
GO

-- Views para o Power BI
CREATE VIEW dbo.vw_plano_substituicao AS
SELECT ultima_regiao AS regiao, estado_frota,
       COUNT(*) AS viaturas, AVG(quilometragem) AS km_medio
FROM dbo.dim_viatura
GROUP BY ultima_regiao, estado_frota;
GO

CREATE VIEW dbo.vw_receita_viatura AS
SELECT d.matricula, d.marca, d.modelo, d.estado_frota,
       COUNT(f.id_aluguer) AS alugueres,
       SUM(CASE WHEN f.estado <> N'Cancelado' THEN f.total ELSE 0 END) AS receita
FROM dbo.dim_viatura d
LEFT JOIN dbo.fact_aluguer f ON f.matricula = d.matricula
GROUP BY d.matricula, d.marca, d.modelo, d.estado_frota;
GO

USE ETL_Aluguer;
SELECT COLUMN_NAME, DATA_TYPE FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'aluguer_validos' ORDER BY ORDINAL_POSITION;

