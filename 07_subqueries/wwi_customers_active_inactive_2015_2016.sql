-- Які клієнти замовляли у 2015 році, але в 2016-му не зробили жодного замовлення?

USE WideWorldImporters;
GO

-- Перевірки:  
-- всього клієнтів  (663)
SELECT COUNT(*)                                                -- нема NULL, довідник 
FROM Sales.Customers;

-- замовляли у 2015 (657)
SELECT  COUNT(DISTINCT CustomerID)
FROM Sales.Orders
WHERE OrderDate >= '2015-01-01' AND OrderDate < '2016-01-01';  --  або BETWEEN, тут тип date, а не datetime (там ризик втратити все, що після 31 грудня 00:00)

-- замовляли у 2016 (663)
SELECT  COUNT(DISTINCT CustomerID)
FROM Sales.Orders
WHERE OrderDate >= '2016-01-01' AND OrderDate < '2017-01-01'; 

-- ВАР1. Логіка: дві умови -> 2015 - є хоча б 1 замовлення + 2016- анті-джойн патерн (NOT EXISTS), клієнти без замовлень
-- Підзапит: у WHERE табличний, корельований
-- Результат:  0 рядків, всі замовляли обидва роки

-- 1. 2015. Виводжу всіх клієнтів, які є в таблиці замовлень на 2015, отже робили замовлення
SELECT so.CustomerID
FROM Sales.Orders AS so
WHERE (so.OrderDate >= '2015-01-01' AND so.OrderDate < '2016-01-01')

-- 2. 2016
AND NOT EXISTS (
		SELECT 1
		FROM Sales.Orders AS so1
		WHERE so1.CustomerID = so.CustomerID
		AND (so1.OrderDate >= '2016-01-01' AND so1.OrderDate < '2017-01-01') 
		)
GROUP BY so.CustomerID                          -- групую по клієнту (1 рядок на клієнта)
ORDER BY so.CustomerID;



-- ВАР2. Краще так, нема груп бай та перебору всієї бази замовлень
-- Логіка: порівнюю таблиці клієнтів та замовлень, задача навпаки: не замовляли у 2015,замовляли у 2016
-- Підзапити: у WHERE табличні, корельовані
-- Результат відловлено 6 ID з різниці по перевіркам

SELECT 
	c.CustomerID,
	c.CustomerName
FROM Sales.Customers AS c
WHERE EXISTS (
		SELECT 1
		FROM Sales.Orders AS o
		WHERE o.CustomerID = c.CustomerID
		AND (o.OrderDate >= '2016-01-01' AND o.OrderDate < '2017-01-01')  
	)	
AND NOT EXISTS (
		SELECT 1
		FROM Sales.Orders AS o1
		WHERE o1.CustomerID = c.CustomerID
		AND (o1.OrderDate >= '2015-01-01' AND o1.OrderDate < '2016-01-01')
	)
ORDER BY c.CustomerID; 