-- Які співробітники мають рівень вищий за середній рівень серед тих, хто обіймає таку саму посаду?

-- Підзапит: cкалярні, корельовані підзапити-дублі у SELECT та WHERE
USE pubs;
GO
SELECT 
	e.emp_id,
	e.fname,
	e.lname,
	e.job_lvl,
	(
	SELECT CAST(AVG(e3.job_lvl*1.0) AS decimal(10,2))                      -- тип даних tinyint-ціле число, перевод через 1.0 у десяткове, округлення до 2 знаків через каст 
	FROM employee AS e3
	WHERE e.job_id = e3.job_id
	) AS avg_level_per_job,
	e.job_id,
	j.job_desc
FROM employee AS e
LEFT JOIN jobs AS j                                                        -- для отримання поля назви посади 
	   ON j.job_id = e.job_id
WHERE e.job_lvl > (
	SELECT AVG(e2.job_lvl*1.0)                                             -- отримано середній рівень у межах однієї посади // тип даних tinyint-ціле число, перевод через 1.0 у десяткове (щоб не округлювало не туди)
	FROM employee AS e2
	WHERE e.job_id = e2.job_id                                             -- кореляція з зовнішнім запитом, фільтр по ID посади
	)
ORDER BY e.job_id;