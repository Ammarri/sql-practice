-- Які товари коштують дорожче за середній товар у каталозі? Найдорожчі зверху
-- Підзапит: скалярний, некорельований, зовнішній аліас для відпрацювання, тут можна не писати

USE Northwind;
GO
SELECT 
	p.ProductID,
	p.ProductName,
	p.UnitPrice
FROM Products AS p
WHERE p.UnitPrice > (
	SELECT AVG(UnitPrice) 
	FROM Products
	)
ORDER BY p.UnitPrice DESC;