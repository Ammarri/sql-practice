-- Які книги жодного разу не продавались?

-- Логіка: анти-джойн (рядки лівої таблиці без пари) -той самий паттерн, що і клієнти без замовлень. Через NOT EXISTS або LEFT JOIN та WHERE... IS NULL 
-- Підзапит: табличний, корельований


USE pubs;
GO
SELECT 
	t.title_id, 
	t.title
FROM titles AS t
WHERE NOT EXISTS (
	SELECT 1
	FROM sales AS s
	WHERE t.title_id = s.title_id
	);