-- SQL-00-006
-- Моё решение
WITH avg_by_category AS (
    SELECT products.category, AVG(price) as price
    FROM public.products as products
    GROUP BY products.category
)
SELECT products.id, products.price
FROM public.products as products
JOIN avg_by_category ON avg_by_category.category = products.category
WHERE products.price > avg_by_category.price
ORDER BY products.id