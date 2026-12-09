use ETL_Aluguer

select count (*) from aluguer_original
select count (*) from aluguer_validos
select count (*) from aluguer_rejeitados



SELECT TOP 10 ID_Aluguer, Motivo, Preco_Diario, Valor_Total, Data_Levantamento, Data_Devolucao
FROM aluguer_rejeitados;

TRUNCATE TABLE dbo.aluguer_validos;
TRUNCATE TABLE dbo.aluguer_rejeitados;