-- Які магазини продали більше книг (у штуках), ніж у середньому продає магазин, що мав продажі?

-- Логіка: спочатку отримати суму проданих книг по кожному магазину, від неї порахувати середнє. Можна без крос джойн та середнього у звіті, тоді GROUP BY та HAVING
-- Підзапити: некорельовані, 1. похідна таблиця у FROM (багато рядків/1 стовпець),  2. скалярний підзапит для середнього (1 рядок, 1 стовпець), 3.похідна таблиця у FROM (багато рядків/2 стовпці) 
USE pubs;
GO
SELECT 
	 sum_books.store_id,
	 sum_books.sum_qty,
	 CAST(avg_books.avg_qty AS decimal(10,2)) AS average_qty         -- вивела для наочності, округлено до 2 знаків   
FROM (			                                               -- 3.
		SELECT 
			s2.stor_id AS store_id,
			SUM(s2.qty) AS sum_qty
		FROM sales AS s2                                             -- В таблиці sales тільки магазини з продажами, умова виконана      
		GROUP BY s2.stor_id
		) AS sum_books
CROSS JOIN (                                                   -- 2. підзапит скалярний, але з джойном технічно як таблиця
	SELECT AVG(sum_books1.sum_qty1*1.0) AS avg_qty                   -- можна і тут 1.0, щоб перевести у точне десяткове середнє
	FROM (			                                           -- 1.
		SELECT SUM(s1.qty) AS sum_qty1 
		FROM sales AS s1
		GROUP BY s1.stor_id
		) AS sum_books1 
	) AS avg_books
WHERE sum_books.sum_qty > avg_books.avg_qty;