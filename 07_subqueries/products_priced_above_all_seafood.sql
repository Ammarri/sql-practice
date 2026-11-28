-- Які товари дорожчі за кожен товар категорії Seafood?

--ВАР1
-- Логіка: дорожче кожного товару з групи=дорожче макс дорогого товару групи
-- Підзапит: скалярний, некорельований, з MAX (MAX ігнорує NULL) 
-- !товарів у категорії Seafood немає = p.UnitPrice > NULL ->  порівняння з NULL дасть UNKNOWN -> поверне 0 рядків (відсіє) - безпечніше за ALL! 

USE Northwind;
GO
SELECT
	p.ProductID,
	p.ProductName,
	p.UnitPrice,
	c.CategoryName                                         -- left join заради цього поля
FROM Products AS p
	LEFT JOIN Categories AS c
		   ON p.CategoryID=c.CategoryID
WHERE p.UnitPrice > (                                  -- 2. порівнюю ціну кожного товару з макс в Seafood
	SELECT MAX(p2.UnitPrice)                           -- 1. шукаю найдорожчий товар в категорії Seafood 
	FROM  Products AS p2
		INNER JOIN  Categories AS c2                       -- інер джойн, щоб отримати назву категорії, товари без категорії (з NULL в CategoryID) не потрібні
				ON p2.CategoryID=c2.CategoryID
	WHERE c2.CategoryName='Seafood'                        -- фільтр за назвою категорії
	)
ORDER BY p.UnitPrice DESC;               




--ВАР2 
-- Логіка: дорожче кожного товару з групи буквально (звірка товара зі всім списком цін)
-- Підзапит: багатозначний (1 стовпець/багато рядків), некорельований, через квантор загальності ALL

-- WHERE пропустить лише TRUE,  WHERE з ALL: TRUE AND TRUE AND UNKNOWN -> UNKNOWN (відсіє)// TRUE AND FALSE AND UNKNOWN -> FALSE (відсіє)
-- !товарів у категорії Seafood немає = порожній список -> умова стає порожньою -> TRUE -> поверне всю таблицю товарів
-- !є NULL у списку цін = порівняння з NULL дає UNKNOWN -> AND не дасть TRUE -> поверне 0 рядків (товар відсіє)

USE Northwind;
GO
SELECT
	p.ProductID,
	p.ProductName,
	p.UnitPrice,
	c.CategoryName                                    
FROM Products AS p
	LEFT JOIN Categories AS c
		   ON p.CategoryID=c.CategoryID
WHERE p.UnitPrice > ALL (                             -- 2. порівнюю ціну кожного товару з кожним в Seafood 
	SELECT p2.UnitPrice                               -- 1. виводжу всі ціни товарів в категорії Seafood
	FROM  Products AS p2
		INNER JOIN  Categories AS c2                   -- інер джойн, щоб отримати назву категорії
				ON p2.CategoryID=c2.CategoryID
	WHERE c2.CategoryName='Seafood'
	)
ORDER BY p.UnitPrice DESC;               