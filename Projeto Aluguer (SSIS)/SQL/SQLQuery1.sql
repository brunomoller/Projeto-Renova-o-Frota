use ETL_Aluguer

select count (*) from aluguer_original
select count (*) from aluguer_validos
select count (*) from aluguer_rejeitados

TRUNCATE TABLE dbo.aluguer_original;
TRUNCATE TABLE dbo.aluguer_validos;
TRUNCATE TABLE dbo.aluguer_rejeitados;

select * from aluguer_original
select * from aluguer_validos
select * from aluguer_rejeitados 

-- Para alterar a matrícula
select *
from aluguer_validos
where Matricula like '%BB%'

UPDATE aluguer_original
SET Matricula = 'AA-11-BB'
WHERE Matricula = 'AA11BB';

-- Para checar os avisos de rejeição
SELECT TOP 10 *
FROM aluguer_rejeitados;

select *
from aluguer_validos
where ID_Aluguer like 'AL00300'

SELECT Motivo, COUNT(*) AS Qtd
FROM dbo.aluguer_rejeitados
GROUP BY Motivo
ORDER BY Qtd DESC;

--Workaround para que dados bons não sejam ivalidados por causa de falta de Telefone e Email
ALTER TABLE dbo.aluguer_validos ALTER COLUMN Email NVARCHAR(200) NULL;
ALTER TABLE dbo.aluguer_validos ALTER COLUMN Telefone NVARCHAR(20) NULL;

--Workaround para que dados bons não sejam ivalidados por causa de falta de Região e Seguro
ALTER TABLE dbo.aluguer_validos ALTER COLUMN Regiao NVARCHAR(100) NULL;
ALTER TABLE dbo.aluguer_validos ALTER COLUMN Seguro NVARCHAR(100) NULL;

    ''
);

-- Dar permissão à conta do SSAS no SQL Server (ETL_Aluguer)
USE [master];
GO
CREATE LOGIN [NT Service\MSSQLServerOLAPService] FROM WINDOWS;
GO
USE [ETL_Aluguer];
GO
CREATE USER [NT Service\MSSQLServerOLAPService] FOR LOGIN [NT Service\MSSQLServerOLAPService];
ALTER ROLE [db_datareader] ADD MEMBER [NT Service\MSSQLServerOLAPService];
GO

-- -- Dar permissão à conta do SSAS no SQL Server (ETL_Carros)

USE [master];
GO

-- 1. Cria o login do serviço SSAS no servidor (se ainda não existir)
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'NT Service\MSSQLServerOLAPService')
BEGIN
    CREATE LOGIN [NT Service\MSSQLServerOLAPService] FROM WINDOWS;
END
GO

-- 2. Dá acesso de leitura à base de dados ETL_Carros
USE [ETL_Carros];
GO

IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'NT Service\MSSQLServerOLAPService')
BEGIN
    CREATE USER [NT Service\MSSQLServerOLAPService] FOR LOGIN [NT Service\MSSQLServerOLAPService];
END
GO

ALTER ROLE [db_datareader] ADD MEMBER [NT Service\MSSQLServerOLAPService];
GO

USE ETL_Aluguer
select * from aluguer_validos

