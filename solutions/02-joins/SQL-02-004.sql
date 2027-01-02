-- SQL-02-004
-- Моё решение
WITH tableA(id) AS (
	VALUES (1), (2), (4)
),
	tableB(id) AS (
		VALUES (2), (3), (4)
	)
SELECT tableA.id as a, tableB.id as b
FROM tableA
FULL OUTER JOIN tableB ON tableA.id = tableB.id
ORDER BY a, b