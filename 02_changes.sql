-- ЛР5. 32б. Початок блоку змін | Садковий Єгор, 491
BEGIN;

-- ЛР5. 32б. Додавання 100 до поточного рахунку | Садковий Єгор, 491
UPDATE accounts SET balance = balance + 100
WHERE user_id = 1 AND account_type = 'checking' RETURNING id, balance;

-- ЛР5. 33б. Додавання 50 активним користувачам | Садковий Єгор, 491
UPDATE accounts a SET balance = a.balance + 50 FROM users u
WHERE a.user_id = u.id AND u.is_active = TRUE RETURNING a.id, a.balance;

-- ЛР5. 34. Видалення транзакцій старше 60 днів | Садковий Єгор, 491
DELETE FROM transactions WHERE transaction_date < CURRENT_DATE - INTERVAL '60 days';

-- ЛР5. 35. Видалення транзакцій рахунків з від’ємним балансом | Садковий Єгор, 491
DELETE FROM transactions t USING accounts a
WHERE t.account_id = a.id AND a.balance < 0;

-- ЛР5. 36а. Процедура розрахунку за транзакціями | Садковий Єгор, 491
CREATE OR REPLACE PROCEDURE calculate_balance_proc(account_id INT, OUT balance DECIMAL)
LANGUAGE plpgsql AS $$
BEGIN
    SELECT COALESCE(SUM(CASE WHEN t.type = 'credit' THEN t.amount ELSE -t.amount END), 0)
    INTO balance FROM transactions t
    WHERE t.account_id = calculate_balance_proc.account_id;
END;
$$;

-- ЛР5. 36б. Виклик процедури | Садковий Єгор, 491
CALL calculate_balance_proc(1, NULL);

-- ЛР5. 36в. Виведення результату через NOTICE | Садковий Єгор, 491
DO $$
DECLARE bal DECIMAL;
BEGIN
    CALL calculate_balance_proc(1, bal);
    RAISE NOTICE 'Balance = %', bal;
END;
$$;

-- ЛР5. 37а. Функція коригування балансу | Садковий Єгор, 491
CREATE OR REPLACE FUNCTION update_balance() RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP IN ('UPDATE','DELETE') THEN
        UPDATE accounts SET balance = balance -
            (CASE WHEN OLD.type = 'credit' THEN OLD.amount ELSE -OLD.amount END)
        WHERE id = OLD.account_id;
    END IF;
    IF TG_OP IN ('INSERT','UPDATE') THEN
        UPDATE accounts SET balance = balance +
            (CASE WHEN NEW.type = 'credit' THEN NEW.amount ELSE -NEW.amount END)
        WHERE id = NEW.account_id;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- ЛР5. 37б. Тригер після зміни транзакцій | Садковий Єгор, 491
CREATE TRIGGER balance_trigger
AFTER INSERT OR UPDATE OR DELETE ON transactions
FOR EACH ROW EXECUTE FUNCTION update_balance();

-- ЛР5. 37в. Баланс до зарахування | Садковий Єгор, 491
SELECT balance FROM accounts WHERE id = 1;

-- ЛР5. 37г. Новий дохід | Садковий Єгор, 491
INSERT INTO transactions (account_id, amount, type, description)
VALUES (1, 200.00, 'credit', 'Новий дохід');

-- ЛР5. 37д. Баланс після зарахування | Садковий Єгор, 491
SELECT balance FROM accounts WHERE id = 1;

-- ЛР5. 38. Збереження змін для перегляду в окремих вкладках | Садковий Єгор, 491
COMMIT;

