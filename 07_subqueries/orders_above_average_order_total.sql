-- Які замовлення мають вартість вищу за середню вартість замовлення (з урахуванням знижок)? Найбільші зверху
-- Робити через CTE потім, простіше!

--ВАР1. Скалярні, некорельовані підзапити у HAVING та SELECT. Похідна таблиця (derived table) у FROM, некорельований підзапит: 
USE Northwind;
GO
SELECT 
	od.OrderID AS order_id,
	CAST(SUM(od.UnitPrice * (1 - od.Discount) * od.Quantity) AS decimal (10,2)) AS price_with_discount,
	CAST((                                                                                -- округлюю до двох знаків після коми для читабельності 
	SELECT  														               -- 5. Повний дубль підзапита, щоб вивести середнє у звіт				  
		AVG(sumpr2.sum_price2) AS avg_price2
	FROM (                                                                  
		SELECT  
			SUM(od2.UnitPrice * (1 - od2.Discount) * od2.Quantity)  AS sum_price2  
		FROM [Order Details] AS od2
		GROUP BY od2.OrderID                                                      
		 ) AS sumpr2
	) AS decimal(10,2)) AS avg_order_price
FROM [Order Details] AS od                                                                     
GROUP BY od.OrderID                                                                -- 3. Групую по кожному замовленню 
HAVING SUM(od.UnitPrice * (1 - od.Discount) * od.Quantity)  > (                    -- 4. Порівнюю загальний чек по кожному замовленню і середнє по всіх замовленнях
	SELECT  																	   -- 2. Беру середнє по всіх замовленнях, джерело -таблиця sumpr1 із підзапита нижче 
		AVG(sumpr1.sum_price1) AS avg_price1
	FROM (                                                                         -- 1. Рахую  сумарну ціну (загальний чек) для кожного замовлення		
		SELECT  
			SUM(od1.UnitPrice * (1 - od1.Discount) * od1.Quantity)  AS sum_price1          -- в одному замовлені може бути декілька товарів
		FROM [Order Details] AS od1
		GROUP BY od1.OrderID                                                               -- сума по кожному замовленню, а не вся по базі
		 ) AS sumpr1 
	) 
ORDER BY price_with_discount DESC;

-- ВАР2. Альтернатива через CROSS JOIN
-- Логіка: Зменшити дублювання через CROSS JOIN (коли нема ключа). Бере КОЖЕН рядок із лівої таблиці та клеє до нього КОЖЕН рядок із правої таблиці
SELECT 
	sumpr1.OrderID AS order_id,
	CAST(sumpr1.sum_price1 AS decimal(10,2)) AS sum_price,
	CAST(avgpr1.avg_price1 AS decimal (10,2)) AS avg_price
FROM  	(                                                                          -- 1. Отримала таблицю: ID замовлення/сума чека	
		SELECT  
			od1.OrderID,
			SUM(od1.UnitPrice * (1 - od1.Discount) * od1.Quantity)  AS sum_price1          
		FROM [Order Details] AS od1
		GROUP BY od1.OrderID                                                               
		) AS sumpr1 
CROSS JOIN                                                                          -- 3. Приліпила 2 до 1, зовнішній запит береться з цієї таблиці(вже агрегована)
		(                    
		SELECT  																	-- 2. Отримала 1 рядок/1 стовпець: загальний середній чек по базі 
		AVG(sumpr2.sum_price2) AS avg_price1                                  
		FROM (                                                                        		
			SELECT  
				SUM(od1.UnitPrice * (1 - od1.Discount) * od1.Quantity)  AS sum_price2          
			FROM [Order Details] AS od1
			GROUP BY od1.OrderID                                                               
			) AS sumpr2 
		) AS avgpr1
WHERE sumpr1.sum_price1 > avgpr1.avg_price1                                          -- 4. Фільтр по ціні вище середнього 
ORDER BY sum_price DESC;