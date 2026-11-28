-- Останнє замовлення кожного клієнта, по одному рядку на клієнта. Якщо в один день їх кілька, беремо те, що оформлене пізніше

-- ВАР1. Логіка: рейтинг по замовленням для кожного клієнта, дві умови сортування: по даті та по ID замовлення
-- Підзапит: скалярний, корельований, аліаси обов'язкові

USE Northwind;
GO
SELECT
	o.OrderID,
	o.CustomerID,
	o.EmployeeID,
	o.OrderDate,
	o.RequiredDate,
	o.ShippedDate
FROM Orders AS o 
WHERE o.OrderID = (                                              
	SELECT TOP 1 o2.OrderID
	FROM Orders AS o2
	WHERE o.CustomerID=o2.CustomerID                        -- відбираємо всі замовлення по клієнту, зв'язок із зовнішнім запитом     
	ORDER BY o2.OrderDate DESC, o2.OrderID DESC             -- сортування в підзапиті тут можна, бо є TOP
	)
ORDER BY o.OrderDate DESC;

-- ВАР2. Логіка: перевірка конкурентів, у клієнта не існує замовлень, що зроблені пізніше. Ті ж умови: по даті та по ID замовлення
-- Підзапит: табличний, корельований, аліаси обов'язкові

SELECT
	o.OrderID,
	o.CustomerID,
	o.EmployeeID,
	o.OrderDate,
	o.RequiredDate,
	o.ShippedDate
FROM Orders AS o 
WHERE NOT EXISTS (                                       -- 2. такого не існує    
	SELECT 1                                             -- 1. заглушка, перевірка самого факта наявності рядка із більш пізднім замовленням
	FROM Orders AS o2 
	WHERE o.CustomerID=o2.CustomerID 
	AND (o.OrderDate < o2.OrderDate                         -- дата більша за поточну АБО
		OR (o.OrderDate = o2.OrderDate                      -- дати співпадають,але номер замовлення більший за поточний
			AND o.OrderID < o2.OrderID)) 
	)
ORDER BY o.OrderDate DESC;