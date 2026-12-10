use ETL_Aluguer

select count (*) from aluguer_original
select count (*) from aluguer_validos
select count (*) from aluguer_rejeitados



SELECT TOP 10 ID_Aluguer, Motivo, Preco_Diario, Valor_Total, Data_Levantamento, Data_Devolucao
FROM aluguer_rejeitados;

TRUNCATE TABLE dbo.aluguer_validos;
TRUNCATE TABLE dbo.aluguer_rejeitados;

SELECT ID_Aluguer, Regiao FROM dbo.aluguer_original WHERE LEN(LTRIM(RTRIM(Regiao))) > 20;

select * from aluguer_rejeitados 

select *
from aluguer_validos
where Matricula like '%BB%'

UPDATE aluguer_original
SET Matricula = 'AA-11-BB'
WHERE Matricula = 'AA11BB';

