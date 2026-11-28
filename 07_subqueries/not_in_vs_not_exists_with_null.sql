-- На копії замовлень прибрати клієнта в замовленні 10248, побудувати звіт "клієнти без замовлень" 2 різними способами, порівняти кількість знайдених клієнтів і відкотити зміни

USE Northwind;
GO
DROP TABLE IF EXISTS dbo.Orders_copy;                           -- видаляю попередню версію, щоб не вибивало помилку при виконаанні всіх запитів разом
SELECT * INTO dbo.Orders_copy FROM Orders;                     -- створити копію таблиці Orders
BEGIN TRANSACTION;			                                   -- обгорнути в транзакцію		

-- перевірка: що видалиться та де
SELECT *
FROM Orders_copy AS oc
WHERE oc.OrderID = 10248;

-- прибрати клієнта в замовленні 10248
UPDATE oc                                                        -- DELETE тут неможна, видалить рядок замовлення повністю, а не окрему комірку 
SET oc.CustomerID = NULL
FROM Orders_copy AS oc
WHERE oc.OrderID = 10248;

-- перевірка: скільки рядків змінено (1)
SELECT @@ROWCOUNT AS rows_changed;

-- перевірка: чи видалило потрібне ID клієнта у конкретному замовлені (пусто у комірці CustomerID)
SELECT *
FROM Orders_copy AS oc
WHERE oc.OrderID = 10248;

-- Звіт ВАР1. Через NOT IN -  oc.CustomerID в замовленні 10248 тут NULL, виведе 0 рядків, а повинно 2  
-- Логіка NOT IN: x <> a AND x <> b AND x <> NULL -> TRUE AND TRUE AND UNKNOWN -> дає UNKNOWN (UNKNOWN відкидається у WHERE, бо пропускає тільки TRUE) 
SELECT c.CustomerID
FROM Customers AS c
WHERE c.CustomerID NOT IN (
	SELECT oc.CustomerID
	FROM Orders_copy AS oc
	); 

-- Як страхуватись:
SELECT c.CustomerID
FROM Customers AS c
WHERE c.CustomerID NOT IN (
	SELECT oc.CustomerID
	FROM Orders_copy AS oc
	WHERE oc.CustomerID IS NOT NULL);                             -- виключити NULL одразу


-- Звіт ВАР2. Через NOT EXISTS (Anti-Join), виведе 2 рядки. Безпечніше, стандарт!
SELECT c.CustomerID
FROM Customers AS c
WHERE NOT EXISTS (                                                -- потрібні ті, де не існує співпадінь. Тому 1 = FALSE і відкинуто в WHERE
	SELECT 1                                                      -- є хоча б один рядок в замовленнях, де ID співпадає
	FROM Orders_copy AS oc
	WHERE oc.CustomerID = c.CustomerID                            -- кореляція з зовнішнім запитом, шукає рядки в таблиці Замовлення, для кожного ID з таблиці Клієнти 
	);                                                            -- саме тут фільтр по NULL для oc.CustomerID в замовленні 10248. NULL -> дає UNKNOWN (UNKNOWN відкидається у цьому WHERE), перевірка йде далі по замовленнях
	

-- Теоретично: якщо у клієнта є єдине замовлення (10248 в Orders, яке без ID), то порівнювати підзапиту більше ні з чим, підзапит поверне 0 рядків, NOT EXISTS переведе у TRUE і WHERE його пропустить у звіт

ROLLBACK TRANSACTION;                                            -- відкат транзакції та відновлення ID