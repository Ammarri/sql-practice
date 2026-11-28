--  Два найдорожчі товари в кожній категорії, з назвою категорії. За однакової ціни береться товар із меншим номером.

-- ВАР1. Логіка: рейтинг товарів у категорії (топ-N по групі). Сортування по ціні та ID старішому
-- Підзапит: багатозначний, корельований, запускається для кожного товару !(77 разів)

USE Northwind;
GO
SELECT 
	p.ProductID,
	p.ProductName,
	p.UnitPrice,
	p.CategoryID,
	c.CategoryName
FROM Products AS p
INNER JOIN Categories AS c                                   -- 3. Джойн тільки для отримання поля CategoryName, іннер достатньо, WHERE після все одно не пропустить пусті CategoryID
  ON p.CategoryID=c.CategoryID
WHERE p.ProductID IN (                                       -- 2. Умова для відбору фінального. IN = OR ...OR. Декілька рядків на виході: оператор = не підійде
	SELECT TOP 2 p1.ProductID                                -- 1. Виводимо топ2 товара по ціні в кожній категорії
	FROM Products AS p1
	WHERE p1.CategoryID = p.CategoryID                          -- фільтруємо по категорії, зв'язок з зовнішнім запитом
	ORDER BY p1.UnitPrice DESC, p1.ProductID ASC 
	)
ORDER BY p.CategoryID ASC, p.UnitPrice DESC;



-- ВАР2. Логіка: через CROSS APPLY (тільки для T-SQL)
-- Підзапит: табличний, корельований, запускається для кожної категорії !(8 разів) - ШВИДШЕ за IN

SELECT 
	top2.ProductID,
	top2.ProductName,
	top2.UnitPrice,
	c.CategoryID,
	c.CategoryName
FROM Categories AS c                                        -- 1. Categories як основна таблиця (ліва)
CROSS APPLY (                                               -- 2. Як INNER JOIN для підзапиту: бере рядок з лівої таблиці (категорії) і запускає для нього підзапит (порожню категорію відсіє)
	SELECT TOP 2 p.ProductID,                               -- 3. Виводимо топ2 товара по ціні в кожній категорії
	p.ProductName,
	p.UnitPrice
	FROM Products AS p
	WHERE p.CategoryID = c.CategoryID                          -- зв'язок із таблицею Categories
	ORDER BY p.UnitPrice DESC, p.ProductID ASC 
	) AS top2
ORDER BY c.CategoryID ASC, top2.UnitPrice DESC;