-- ЛР5. 3.1. Довідник категорій | Садковий Єгор, 491
CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(60) UNIQUE NOT NULL
);

-- ЛР5. 3.2. Додавання десяти категорій | Садковий Єгор, 491
INSERT INTO categories (name) VALUES
('Покупки'), ('Зарплата'), ('Оплата рахунків'), ('Транспорт'), ('Харчування'),
('Дозвілля'), ('Інвестиції та відсотки'), ('Інші доходи'), ('Спорт'), ('Іпотека');

-- ЛР5. 3.3. Зовнішній ключ категорії | Садковий Єгор, 491
ALTER TABLE transactions ADD COLUMN category_id INTEGER REFERENCES categories(id);

-- ЛР5. 3.4. Призначення категорії кожній операції | Садковий Єгор, 491
UPDATE transactions SET category_id = CASE
    WHEN description IN ('Книги','Техніка','Одяг') THEN 1
    WHEN description = 'Зарплата' THEN 2
    WHEN description = 'Оплата рахунків' THEN 3
    WHEN description IN ('Транспорт','Подорож') THEN 4
    WHEN description IN ('Покупка продуктів','Їжа','Кава') THEN 5
    WHEN description IN ('Розваги','Кіно') THEN 6
    WHEN description IN ('Інвестиція','Відсотки') THEN 7
    WHEN description IN ('Дохід','Бонус','Повернення','Продаж','Фріланс') THEN 8
    WHEN description = 'Спорт' THEN 9
    WHEN description = 'Іпотека' THEN 10
END;

-- ЛР5. 3.5. Транзакції та назви категорій | Садковий Єгор, 491
SELECT t.id, t.description, t.amount, c.name AS category
FROM transactions t JOIN categories c ON c.id = t.category_id ORDER BY t.id;

