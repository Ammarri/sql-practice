-- Які товари дорожчі за середній товар своєї ж категорії?
-- Підзапит: скалярний, корельований,порівнює ціну кожного товару із середнім по його категорії, аліаси обов'язково -одна таблиця

USE Northwind;
GO
SELECT 
	p.ProductID,
	p.ProductName,
	p.UnitPrice,
	p.CategoryID	
FROM Products AS p
-- NULL в CategoryID: підзапит поверне NULL, порівняння дасть UNKNOWN, товар зникне, контролювати
WHERE p.UnitPrice > (                                             -- 3.умова для порівняння з середнім по категорії, втрачаю товари які одні в категорії(і є середнє)
	SELECT AVG(p2.UnitPrice)                                      -- 2.середнє рахується вже у межах кожної категорії 
	FROM Products AS p2
	WHERE p.CategoryID=p2.CategoryID                              -- 1.відсікає інші категорії, зв'язок із зовнішнім запитом
	)
ORDER BY p.CategoryID ASC, p.UnitPrice DESC;