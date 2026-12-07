/* =====================================================================
   Projeto SSIS - Aluguer de Carros em Portugal
   Script 02: criar as tabelas na base de dados ETL_Aluguer
   Correr UMA vez no SSMS, antes de configurar os destinos no pacote SSIS.
   O script e seguro de repetir: so cria as tabelas que ainda nao existem.
   ===================================================================== */

USE ETL_Aluguer;
GO

/* ---------------------------------------------------------------------
   1) aluguer_original  (staging: dados em bruto, tal como vem do CSV)
      Tudo em NVARCHAR para o CSV sujo entrar sem erros de tipo.
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.aluguer_original', N'U') IS NULL
DROP TABLE dbo.aluguer_original
(
    ID_Aluguer        NVARCHAR(50)  NULL,
    Cliente           NVARCHAR(200) NULL,
    NIF               NVARCHAR(50)  NULL,
    Email             NVARCHAR(200) NULL,
    Telefone          NVARCHAR(50)  NULL,
    Regiao            NVARCHAR(100) NULL,
    Marca             NVARCHAR(100) NULL,
    Modelo            NVARCHAR(100) NULL,
    Categoria         NVARCHAR(100) NULL,
    Combustivel       NVARCHAR(100) NULL,
    Matricula         NVARCHAR(50)  NULL,
    Data_Levantamento NVARCHAR(50)  NULL,
    Data_Devolucao    NVARCHAR(50)  NULL,
    Dias              NVARCHAR(50)  NULL,
    Preco_Diario      NVARCHAR(50)  NULL,
    Seguro            NVARCHAR(100) NULL,
    Forma_Pagamento   NVARCHAR(100) NULL,
    Estado            NVARCHAR(100) NULL,
    Valor_Total       NVARCHAR(50)  NULL
);
GO

/* ---------------------------------------------------------------------
   2) aluguer_validos  (registos tratados, com tipos corretos)
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.aluguer_validos', N'U') IS NULL
CREATE TABLE dbo.aluguer_validos
(
    ID_Aluguer        NVARCHAR(50)  NOT NULL CONSTRAINT PK_aluguer_validos PRIMARY KEY,
    Cliente           NVARCHAR(200) NOT NULL,
    NIF               NVARCHAR(9)   NOT NULL,
    Email             NVARCHAR(200) NOT NULL,
    Telefone          NVARCHAR(20)  NOT NULL,
    Regiao            NVARCHAR(20)  NOT NULL,   -- Norte, Centro, Lisboa, Alentejo, Algarve
    Marca             NVARCHAR(100) NOT NULL,
    Modelo            NVARCHAR(100) NOT NULL,
    Categoria         NVARCHAR(100) NOT NULL,
    Combustivel       NVARCHAR(50)  NOT NULL,
    Matricula         NVARCHAR(10)  NOT NULL,
    Data_Levantamento DATE          NOT NULL,
    Data_Devolucao    DATE          NOT NULL,
    Dias              INT           NOT NULL,
    Preco_Diario      DECIMAL(10,2) NOT NULL,
    Seguro            NVARCHAR(50)  NOT NULL,
    Forma_Pagamento   NVARCHAR(50)  NOT NULL,
    Estado            NVARCHAR(50)  NOT NULL,
    Valor_Total       DECIMAL(10,2) NOT NULL,
    Data_Carga        DATETIME2(0)  NOT NULL CONSTRAINT DF_aluguer_validos_carga DEFAULT SYSDATETIME(),
    CONSTRAINT CK_aluguer_validos_datas CHECK (Data_Devolucao >= Data_Levantamento)
);
GO

/* ---------------------------------------------------------------------
   3) aluguer_rejeitados  (registos recusados + o motivo)
      Colunas em NVARCHAR: guarda o valor original, mesmo quando nao da
      para o converter (data invalida, preco com texto, etc.).
   --------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.aluguer_rejeitados', N'U') IS NULL
CREATE TABLE dbo.aluguer_rejeitados
(
    ID_Rejeitado      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_aluguer_rejeitados PRIMARY KEY,
    ID_Aluguer        NVARCHAR(50)  NULL,
    Cliente           NVARCHAR(200) NULL,
    NIF               NVARCHAR(50)  NULL,
    Email             NVARCHAR(200) NULL,
    Telefone          NVARCHAR(50)  NULL,
    Regiao            NVARCHAR(100) NULL,
    Marca             NVARCHAR(100) NULL,
    Modelo            NVARCHAR(100) NULL,
    Categoria         NVARCHAR(100) NULL,
    Combustivel       NVARCHAR(100) NULL,
    Matricula         NVARCHAR(50)  NULL,
    Data_Levantamento NVARCHAR(50)  NULL,
    Data_Devolucao    NVARCHAR(50)  NULL,
    Dias              NVARCHAR(50)  NULL,
    Preco_Diario      NVARCHAR(50)  NULL,
    Seguro            NVARCHAR(100) NULL,
    Forma_Pagamento   NVARCHAR(100) NULL,
    Estado            NVARCHAR(100) NULL,
    Valor_Total       NVARCHAR(50)  NULL,
    Motivo            NVARCHAR(500) NULL,
    Data_Rejeicao     DATETIME2(0)  NOT NULL CONSTRAINT DF_aluguer_rejeitados_data DEFAULT SYSDATETIME()
);
GO

/* Verificacao: devem aparecer as 3 tabelas */
SELECT name AS tabela FROM sys.tables
WHERE name IN (N'aluguer_original', N'aluguer_validos', N'aluguer_rejeitados')
ORDER BY name;

USE ETL_Aluguer;
SELECT COUNT(*) AS Total_Original FROM dbo.aluguer_original;
SELECT COUNT(*) AS Total_Validos FROM dbo.aluguer_validos;
SELECT COUNT(*) AS Total_Rejeitados FROM dbo.aluguer_rejeitados;


select * from aluguer_validos

USE ETL_Aluguer;
GO

-- 1. Corrigir os caracteres UTF-8 mal codificados na tabela aluguer_validos
UPDATE dbo.aluguer_validos
SET 
    Cliente = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
              REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
              Cliente,
              N'Ã¡', N'á'), N'Ã ', N'à'), N'Ã¢', N'â'), N'Ã£', N'ã'),
              N'Ã©', N'é'), N'Ã¨', N'è'), N'Ãª', N'ê'),
              N'Ã­', N'í'), N'Ã¬', N'ì'), N'Ã®', N'î'),
              N'Ã³', N'ó'), N'Ã²', N'ò'), N'Ã´', N'ô'), N'Ãµ', N'õ'),
              N'Ãº', N'ú'), N'Ã¹', N'ù'), N'Ã»', N'û'), N'Ã¼', N'ü'),
              N'Ã§', N'ç'), N'Ã«', N'ë'),
              N'Ã‡', N'Ç'), N'Ãƒ', N'Ã'), N'Ã‰', N'É'), N'Ã“', N'Ó'),

    Regiao = REPLACE(REPLACE(Regiao, N'Ã£', N'ã'), N'Ã', N'Í'),
    Marca = REPLACE(REPLACE(Marca, N'Ã«', N'ë'), N'Ã©', N'é'),
    Modelo = REPLACE(REPLACE(REPLACE(Modelo, N'Ã©', N'é'), N'Ã¡', N'á'), N'Ã³', N'ó'),
    Categoria = REPLACE(REPLACE(REPLACE(Categoria, N'Ã³', N'ó'), N'Ã©', N'é'), N'Ã¡', N'á'),
    Combustivel = REPLACE(REPLACE(REPLACE(Combustivel, N'Ã©', N'é'), N'Ã³', N'ó'), N'Ã­', N'í'),
    Seguro = REPLACE(REPLACE(Seguro, N'Ã¡', N'á'), N'Ã©', N'é'),
    Forma_Pagamento = REPLACE(REPLACE(REPLACE(Forma_Pagamento, N'Ã£', N'ã'), N'Ã©', N'é'), N'Ã¡', N'á'),
    Estado = REPLACE(REPLACE(Estado, N'Ã­', N'í'), N'Ã£', N'ã');
GO

-- 2. Formatar os nomes dos Clientes (Primeira letra de cada palavra em Maiúscula)
WITH NomesDivididos AS (
    SELECT 
        v.ID_Aluguer,
        STRING_AGG(
            CASE 
                -- Mantém preposições portuguesas em minúsculas (exceto se for a 1ª palavra)
                WHEN s.ordinal > 1 AND LOWER(s.value) IN (N'de', N'da', N'do', N'dos', N'das', N'e') 
                    THEN LOWER(s.value)
                ELSE UPPER(LEFT(s.value, 1)) + LOWER(SUBSTRING(s.value, 2, LEN(s.value)))
            END, 
            N' '
        ) WITHIN GROUP (ORDER BY s.ordinal) AS NomeFormatado
    FROM dbo.aluguer_validos v
    CROSS APPLY STRING_SPLIT(TRIM(v.Cliente), N' ', 1) s
    WHERE s.value <> N''
    GROUP BY v.ID_Aluguer
)
UPDATE v
SET v.Cliente = n.NomeFormatado
FROM dbo.aluguer_validos v
INNER JOIN NomesDivididos n ON v.ID_Aluguer = n.ID_Aluguer;
GO

-- 3. Conferir o resultado
SELECT TOP 20 ID_Aluguer, Cliente, Regiao, Marca, Categoria, Combustivel, Seguro
FROM dbo.aluguer_validos;
GO


select * from aluguer_validos