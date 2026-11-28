-- Останнє замовлення кожного торгового представника, по одному рядку на представника. Замовлення без представника не враховуємо 
-- Якщо в один день їх кілька, беремо те, що оформлене пізніше

-- Логіка: або топ1 по представнику, або через NOT EXISTS пізнішого замовлення для кожного представника. Стандарт: віконні функції (ROW_NUMBER) 
-- Ключі: [Person].[Person] [BusinessEntityID] = [Sales].[SalesOrderHeader] [SalesPersonID]

-- 1. Перевірка: NULL на новій базі
USE AdventureWorks2025;
GO
SELECT 
    COUNT(*) AS [Всього замовлень],
    COUNT(SalesPersonID) AS [Замовлення з представником],
    COUNT(*) - COUNT(SalesPersonID) AS [Замовлення без представника]
FROM [Sales].[SalesOrderHeader];


-- 2. Перевірка: групування замовлень по представникам, які не NULL // 17 ID має бути і в ітоговому запиті 
SELECT 
       SalesPersonID,
       COUNT(*) AS [Всі замовлення представника]         -- можна *, пусті SalesPersonID на WHERE відфільрує вже
FROM Sales.SalesOrderHeader
WHERE SalesPersonID IS NOT NULL                          -- прибрати одразу рядки, де ID пусті. В WHERE оптимальніше,ніж потім групувати та відсікати в HAVING
GROUP BY SalesPersonID;

-- 3. Підзапит: скалярний, корельований
SELECT 
    soh.SalesPersonID,
    pp.FirstName,
    pp.LastName,
    soh.SalesOrderID,
    CAST(soh.OrderDate AS date) AS OrderDate_yyyy_mm_dd,  -- для читабельності datetime в date, час все одно пустий тут
    CAST(soh.TotalDue AS decimal(10,2)) AS Total
FROM Sales.SalesOrderHeader AS soh
INNER JOIN Person.Person AS pp                            -- оптимальніше, одразу відсікаються рядки з пустим SalesPersonID, потім  WHERE все одно не пропустив би   
        ON pp.BusinessEntityID = soh.SalesPersonID
WHERE  soh.SalesOrderID = (
    SELECT TOP 1 soh1.SalesOrderID
    FROM Sales.SalesOrderHeader AS soh1
    WHERE soh1.SalesPersonID = soh.SalesPersonID
    ORDER BY 
        soh1.OrderDate DESC, 
        soh1.SalesOrderID DESC
    )
ORDER BY Total DESC;