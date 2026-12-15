-- ЛР5. 2.1а. Транзакції рахунку 1 | Садковий Єгор, 491
SELECT * FROM transactions WHERE account_id = 1 ORDER BY id;

-- ЛР5. 2.1б. Транзакції рахунку 9 | Садковий Єгор, 491
SELECT * FROM transactions WHERE account_id = 9 ORDER BY id;

-- ЛР5. 2.1в. Транзакції мого рахунку 20 | Садковий Єгор, 491
SELECT * FROM transactions WHERE account_id = 20 ORDER BY id;

-- ЛР5. 2.2а. Найновіші операції першими | Садковий Єгор, 491
SELECT * FROM transactions ORDER BY transaction_date DESC, id;

-- ЛР5. 2.2б. Найбільші суми першими | Садковий Єгор, 491
SELECT * FROM transactions ORDER BY amount DESC, id;

-- ЛР5. 2.3. INNER JOIN - оборот кожного рахунку з операціями | Садковий Єгор, 491
SELECT u.name, a.account_number, SUM(t.amount) AS turnover
FROM users u INNER JOIN accounts a ON u.id = a.user_id
INNER JOIN transactions t ON a.id = t.account_id
GROUP BY u.id, u.name, a.account_number ORDER BY a.account_number;

-- ЛР5. 2.4. LEFT JOIN - лише рахунки без операцій | Садковий Єгор, 491
SELECT a.id, a.account_number FROM accounts a
LEFT JOIN transactions t ON t.account_id = a.id WHERE t.id IS NULL ORDER BY a.id;

-- ЛР5. 2.5. CROSS JOIN - 12 пар користувачів і транзакцій | Садковий Єгор, 491
SELECT u.name, t.id AS transaction_id, t.amount
FROM users u CROSS JOIN transactions t ORDER BY t.id, u.id LIMIT 12;

-- ЛР5. 2.6. FULL OUTER JOIN - рахунки та транзакції | Садковий Єгор, 491
SELECT a.account_number, t.id AS transaction_id, t.type, t.amount
FROM accounts a FULL OUTER JOIN transactions t ON a.id = t.account_id
ORDER BY a.id, t.id;

-- ЛР5. 2.7.1. SUM - рахунки за типом | Садковий Єгор, 491
SELECT account_type, SUM(balance) AS result
FROM accounts GROUP BY account_type ORDER BY account_type;

-- ЛР5. 2.7.2. SUM - операції за типом | Садковий Єгор, 491
SELECT type, SUM(amount) AS result
FROM transactions GROUP BY type ORDER BY type;

-- ЛР5. 2.7.3. SUM - операції за рахунком | Садковий Єгор, 491
SELECT account_id, SUM(amount) AS result
FROM transactions GROUP BY account_id ORDER BY account_id;

-- ЛР5. 2.7.4. AVG - рахунки за типом | Садковий Єгор, 491
SELECT account_type, AVG(balance) AS result
FROM accounts GROUP BY account_type ORDER BY account_type;

-- ЛР5. 2.7.5. AVG - операції за типом | Садковий Єгор, 491
SELECT type, AVG(amount) AS result
FROM transactions GROUP BY type ORDER BY type;

-- ЛР5. 2.7.6. AVG - операції за рахунком | Садковий Єгор, 491
SELECT account_id, AVG(amount) AS result
FROM transactions GROUP BY account_id ORDER BY account_id;

-- ЛР5. 2.7.7. COUNT - рахунки за типом | Садковий Єгор, 491
SELECT account_type, COUNT(*) AS result
FROM accounts GROUP BY account_type ORDER BY account_type;

-- ЛР5. 2.7.8. COUNT - операції за типом | Садковий Єгор, 491
SELECT type, COUNT(*) AS result
FROM transactions GROUP BY type ORDER BY type;

-- ЛР5. 2.7.9. COUNT - операції за рахунком | Садковий Єгор, 491
SELECT account_id, COUNT(*) AS result
FROM transactions GROUP BY account_id ORDER BY account_id;

-- ЛР5. 2.8. Початок перевірки змін | Садковий Єгор, 491
BEGIN;

-- ЛР5. 2.8а. Збільшення балансу на 1000 | Садковий Єгор, 491
UPDATE accounts SET balance = balance + 1000
WHERE account_type = 'checking' AND account_number = 'ACC001';

-- ЛР5. 2.8б. Перевірка балансу | Садковий Єгор, 491
SELECT account_number, balance FROM accounts WHERE id = 1;

-- ЛР5. 2.9а. Збільшення балансів активних користувачів | Садковий Єгор, 491
UPDATE accounts a SET balance = a.balance + 50 FROM users u
WHERE a.user_id = u.id AND u.is_active = TRUE;

-- ЛР5. 2.9б. Перевірка балансів активного і неактивного клієнтів | Садковий Єгор, 491
SELECT u.name, u.is_active, a.account_number, a.balance
FROM users u JOIN accounts a ON a.user_id = u.id
WHERE u.id IN (1,9) ORDER BY a.id;

-- ЛР5. 2.9. Повернення балансів | Садковий Єгор, 491
ROLLBACK;

-- ЛР5. 2.10. Початок перевірки давності | Садковий Єгор, 491
BEGIN;

-- ЛР5. 2.10а. Видалення операцій старше 60 днів | Садковий Єгор, 491
DELETE FROM transactions WHERE transaction_date < CURRENT_DATE - INTERVAL '60 days';

-- ЛР5. 2.10б. Перевірка кількості старих операцій | Садковий Єгор, 491
SELECT COUNT(*) AS old_remaining FROM transactions
WHERE transaction_date < CURRENT_DATE - INTERVAL '60 days';

-- ЛР5. 2.10. Повернення операцій і балансів | Садковий Єгор, 491
ROLLBACK;

-- ЛР5. 2.11а. Видалення за від’ємним балансом | Садковий Єгор, 491
DELETE FROM transactions t USING accounts a
WHERE t.account_id = a.id AND a.balance < 0;

-- ЛР5. 2.11б. Перевірка операцій за від’ємними балансами | Садковий Єгор, 491
SELECT COUNT(*) AS remaining FROM transactions t
JOIN accounts a ON a.id = t.account_id WHERE a.balance < 0;

-- ЛР5. 2.12. Рахунок з найбільшою сумою операцій | Садковий Єгор, 491
SELECT a.account_number, SUM(t.amount) AS total_amount
FROM accounts a JOIN transactions t ON a.id = t.account_id
GROUP BY a.account_number ORDER BY total_amount DESC, a.account_number LIMIT 1;

-- ЛР5. 2.13. Користувачі з оборотом понад 200 | Садковий Єгор, 491
SELECT u.id, u.name, SUM(t.amount) AS total_amount
FROM users u JOIN accounts a ON a.user_id = u.id
JOIN transactions t ON t.account_id = a.id
GROUP BY u.id, u.name HAVING SUM(t.amount) > 200 ORDER BY total_amount DESC;

