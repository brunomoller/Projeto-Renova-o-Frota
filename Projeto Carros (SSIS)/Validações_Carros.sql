select count (*) from stg_Vendas
select count (*) from Vendas_Limpa
select count (*) from Vendas_Rejeitadas

select * from Vendas_Limpa
select * from Vendas_Rejeitadas
select * from stg_Vendas

TRUNCATE TABLE stg_Vendas;
TRUNCATE TABLE Vendas_Limpa;
TRUNCATE TABLE Vendas_Rejeitadas;

