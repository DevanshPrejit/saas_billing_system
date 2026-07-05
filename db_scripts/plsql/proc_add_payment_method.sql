CREATE OR REPLACE PROCEDURE proc_add_payment_method (
    p_user_id          IN  NUMBER,
    p_type             IN  VARCHAR2,   -- CREDIT_CARD / DEBIT_CARD / PAYPAL / BANK_TRANSFER / UPI / WALLET
    p_provider         IN  VARCHAR2,   -- e.g. Visa, Mastercard, PayPal
    p_last_four_digits IN  CHAR     DEFAULT NULL,
    p_expiry_month     IN  NUMBER   DEFAULT NULL,
    p_expiry_year      IN  NUMBER   DEFAULT NULL,
    p_is_default       IN  CHAR     DEFAULT 'N',
    p_method_id        OUT NUMBER
)
IS
    v_user_exists    NUMBER;
    v_active_count   NUMBER;
    v_set_as_default CHAR(1);
BEGIN
    -- Validate user exists
    SELECT COUNT(*)
      INTO v_user_exists
      FROM USERS
     WHERE user_id = p_user_id;

    IF v_user_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20030, 'User ID ' || p_user_id || ' not found.');
    END IF;

    -- Validate payment type
    IF UPPER(p_type) NOT IN ('CREDIT_CARD', 'DEBIT_CARD', 'PAYPAL', 'BANK_TRANSFER', 'UPI', 'WALLET') THEN
        RAISE_APPLICATION_ERROR(-20031, 'Invalid payment type: ' || p_type);
    END IF;

    -- If user has no active methods, auto-set this as default
    SELECT COUNT(*)
      INTO v_active_count
      FROM PAYMENT_METHODS
     WHERE user_id = p_user_id
       AND is_active = 'Y';

    IF v_active_count = 0 THEN
        v_set_as_default := 'Y';
    ELSE
        v_set_as_default := UPPER(NVL(p_is_default, 'N'));
    END IF;

    -- If setting as default, unset previous default first
    IF v_set_as_default = 'Y' THEN
        UPDATE PAYMENT_METHODS
           SET is_default = 'N'
         WHERE user_id = p_user_id
           AND is_default = 'Y';
    END IF;

    -- Insert payment method
    INSERT INTO PAYMENT_METHODS (
        method_id, user_id, type, provider, last_four_digits,
        expiry_month, expiry_year, is_default, is_active, created_at
    ) VALUES (
        payment_method_seq.NEXTVAL,
        p_user_id,
        UPPER(TRIM(p_type)),
        TRIM(p_provider),
        p_last_four_digits,
        p_expiry_month,
        p_expiry_year,
        v_set_as_default,
        'Y',
        CURRENT_TIMESTAMP
    )
    RETURNING method_id INTO p_method_id;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Payment method added. Method ID: ' || p_method_id || ' | Default: ' || v_set_as_default);

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error adding payment method: ' || SQLERRM);
        RAISE;
END proc_add_payment_method;
