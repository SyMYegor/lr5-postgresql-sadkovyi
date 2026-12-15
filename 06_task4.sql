-- ЛР5. 4. Категорії з сумою понад 100 - корельований підзапит | Садковий Єгор, 491
SELECT c.id, c.name
FROM categories c
WHERE (
    SELECT SUM(t.amount) FROM transactions t
    WHERE t.category_id = c.id
) > 100 ORDER BY c.id;

