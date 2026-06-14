CREATE TABLE accounts
(
    account_id    SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    balance       NUMERIC(12, 2)
);

CREATE TABLE transactions
(
    trans_id   SERIAL PRIMARY KEY,
    account_id INT REFERENCES accounts (account_id),
    amount     NUMERIC(12, 2),
    trans_type VARCHAR(20), -- 'WITHDRAW' hoặc 'DEPOSIT'
    created_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO accounts (customer_name, balance)
VALUES ('Nguyen Van A', 1000),
       ('Nguyen Van B', 500);


CREATE OR REPLACE PROCEDURE trans_withdraw_money(
    p_account_id INT,
    p_amount NUMERIC(10, 2),
    p_trans_type VARCHAR(20))
    LANGUAGE plpgsql AS
$$
DECLARE
    v_balance NUMERIC(12, 2);
BEGIN
    -- Quản lý transaction
    BEGIN
        -- Hệ thống kiểm tra số dư tài khoản
        SELECT balance
        INTO v_balance
        FROM accounts
        WHERE account_id = p_account_id;

        IF v_balance < p_amount THEN
            RAISE EXCEPTION 'Số dư tài khoản không đủ';
        END IF;
        -- 2. Nếu đủ tiền, trừ số dư
        UPDATE accounts
        SET balance = balance - p_amount
        WHERE account_id = p_account_id;
        -- 3. Ghi log vào bảng transactions
        INSERT INTO transactions(account_id, amount, trans_type)
        VALUES (p_account_id, p_amount, p_trans_type);
        -- Hoàn thành --> COMMIT
        -- Xử lý khi có exception xảy ra
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
END;
$$;

CALL trans_withdraw_money(1, 10, 'WITHDRAW');
CALL trans_withdraw_money(10, 10, 'WITHDRAW');

