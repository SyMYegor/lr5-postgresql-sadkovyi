-- Садковий Єгор, 491. ЛР5. Завдання 5.
-- Виділяю окремо кожний блок від A до H і натискаю F5.
-- A. Перевіряю рахунки, категорію і тригер.
SELECT current_database() AS db, a.id, a.account_number, a.account_type,
       a.balance, u.name, u.is_active,
       (SELECT name FROM public.categories WHERE id = 1) AS category_1,
       (SELECT tgenabled FROM pg_trigger
        WHERE tgrelid = 'public.transactions'::regclass
          AND tgname = 'balance_trigger') AS trigger_state
FROM public.accounts a JOIN public.users u ON u.id = a.user_id
WHERE a.id IN (1, 4, 19) ORDER BY a.id;

-- B. Садковий Єгор. Створюю процедуру. Виділяю весь блок до $$;
CREATE OR REPLACE PROCEDURE public.transfer_funds(
    p_from_account_id INT, p_to_account_id INT,
    p_amount DECIMAL, p_category_id INT
)
LANGUAGE plpgsql AS $$
DECLARE
    src public.accounts%ROWTYPE;
    dst public.accounts%ROWTYPE;
    v_limit NUMERIC;
    v_pair TEXT := 'LR5-' || gen_random_uuid()::text;
BEGIN
    IF p_from_account_id IS NULL OR p_to_account_id IS NULL
       OR p_from_account_id = p_to_account_id THEN
        RAISE EXCEPTION 'Потрібні два різні рахунки';
    END IF;
    IF p_amount IS NULL OR NOT (p_amount BETWEEN 0.01 AND 99999999.99)
       OR p_amount <> round(p_amount, 2) THEN
        RAISE EXCEPTION 'Некоректна сума переказу';
    END IF;

    -- Садковий Єгор. Блокую рахунки за id незалежно від напряму.
    PERFORM id FROM public.accounts
    WHERE id IN (p_from_account_id, p_to_account_id)
    ORDER BY id FOR UPDATE;
    SELECT * INTO src FROM public.accounts WHERE id = p_from_account_id;
    SELECT * INTO dst FROM public.accounts WHERE id = p_to_account_id;
    IF src.id IS NULL OR dst.id IS NULL THEN
        RAISE EXCEPTION 'Рахунок не знайдено';
    END IF;
    PERFORM id FROM public.users WHERE id IN (src.user_id, dst.user_id)
    ORDER BY id FOR SHARE;
    IF NOT EXISTS (SELECT 1 FROM public.users WHERE id = src.user_id AND is_active)
       OR NOT EXISTS (SELECT 1 FROM public.users WHERE id = dst.user_id AND is_active) THEN
        RAISE EXCEPTION 'Один із власників неактивний або відсутній';
    END IF;
    PERFORM id FROM public.categories WHERE id = p_category_id FOR KEY SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Категорію не знайдено';
    END IF;

    -- Садковий Єгор. Навчальне припущення: кредитний ліміт 1000.
    CASE src.account_type
        WHEN 'credit' THEN v_limit := 1000.00;
        WHEN 'checking', 'savings' THEN v_limit := 0;
        ELSE RAISE EXCEPTION 'Невідомий тип рахунку';
    END CASE;
    IF src.balance IS NULL OR dst.balance IS NULL THEN
        RAISE EXCEPTION 'Не задано баланс';
    END IF;
    IF src.balance + v_limit < p_amount THEN
        RAISE EXCEPTION 'Недостатньо коштів на рахунку %', src.account_number;
    END IF;

    -- Садковий Єгор. Баланси змінює наявний тригер balance_trigger.
    INSERT INTO public.transactions (account_id, amount, type, description, category_id)
    VALUES (src.id, p_amount, 'debit', v_pair, p_category_id),
           (dst.id, p_amount, 'credit', v_pair, p_category_id);
    IF (SELECT balance FROM public.accounts WHERE id = src.id)
           IS DISTINCT FROM src.balance - p_amount
       OR (SELECT balance FROM public.accounts WHERE id = dst.id)
           IS DISTINCT FROM dst.balance + p_amount THEN
        RAISE EXCEPTION 'Перевірте balance_trigger. Переказ скасовано';
    END IF;
    RAISE NOTICE 'Переказ % на суму % виконано', v_pair, p_amount;
END;
$$;

-- C. Садковий Єгор. Проводжу пробний переказ і перевіряю баланс.
BEGIN;
CALL public.transfer_funds(1, 4, 100.00, 1);
SELECT id, account_number, balance FROM public.accounts
WHERE id IN (1, 4) ORDER BY id;

-- D. Перевіряю пов'язані записи в межах тієї самої транзакції.
SELECT id, account_id, type, amount, category_id, description
FROM public.transactions
WHERE description LIKE 'LR5-%' ORDER BY id DESC LIMIT 2;

-- E. Повертаю вихідні баланси після демонстрації.
ROLLBACK;
SELECT id, account_number, balance FROM public.accounts
WHERE id IN (1, 4) ORDER BY id;

-- F. Перевіряю відмову через брак коштів. Очікую ERROR.
CALL public.transfer_funds(1, 4, 99999999.99, 1);

-- G. Перевіряю неактивного власника ACC019. Очікую ERROR.
CALL public.transfer_funds(1, 19, 100.00, 1);

-- H. Перевіряю, чи не залишилися часткові зміни.
SELECT id, account_number, balance,
       (SELECT count(*) FROM public.transactions
        WHERE description LIKE 'LR5-%') AS transfer_rows
FROM public.accounts WHERE id IN (1, 4, 19) ORDER BY id;
