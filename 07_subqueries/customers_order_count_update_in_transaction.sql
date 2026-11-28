-- На копії таблиці клієнтів додати кількість замовлень кожного клієнта (0, якщо замовлень немає)
-- Зміни виконувати у транзакції, показати, скільки рядків оновлено, і відкотити

USE Northwind;
GO

-- 1. Створення копії таблиці (з видаленням попередньої версії) та нового пустого стовпця для кількості замовлень
DROP TABLE IF EXISTS dbo.Customers_copy;
SELECT * INTO dbo.Customers_copy FROM Customers;
ALTER TABLE dbo.Customers_copy ADD order_count INT NULL;
GO
-- 2. Обгорнути зміну в транзакцію
BEGIN TRANSACTION;

-- 3.Перевірка скільки рядків зміняться (91 рядок)
SELECT COUNT(*) AS rows_old
FROM dbo.Customers_copy;

-- 4. Оновлення кількості замовлень (скалярний корельований підзапит у SET)
UPDATE cc
SET cc.order_count = (
	SELECT COUNT(*)                               -- автоматично 0, якщо замовлень немає, так як рахує рядки. Єдина агр функція, що не повертає NULL
	FROM Orders AS o
	WHERE o.CustomerID = cc.CustomerID
	)
FROM dbo.Customers_copy AS cc;

-- 5. кількість рядків, які зачіпила найостанніша інструкція! тут- крок 4
SELECT @@ROWCOUNT AS rows_changed;   
 
-- 6. де саме і що

SELECT CustomerID, order_count
FROM dbo.Customers_copy;

-- ROLLBACK TRANSACTION - відкотити зміни // COMMIT - підтвердити зміни. Без цього таблиця заблокована
ROLLBACK TRANSACTION;