-- ============================================================================
-- MIGRATION: Hardened payment processing
-- Run in: SQL Workshop > SQL Scripts (as WKSP_SAASBILLINGSYSTEM)
--
--   PART 1: Unique constraint on PAYMENTS.transaction_ref (idempotency backstop)
--   PART 2: proc_initiate_payment — validates + creates a PENDING payment row
--   PART 3: proc_settle_payment  — atomic settle with row locking + idempotency
--
-- The old proc_process_payment is left untouched — keep it for the dashboard's
-- simulate button / demos. The new pair is the gateway-ready flow:
--
--   1. proc_initiate_payment  -> PENDING row, returns payment_id + amount
--      (frontend creates the Razorpay order for that amount)
--   2. gateway confirms/fails -> frontend or webhook calls proc_settle_payment
--      with the gateway's payment reference
-- ============================================================================


-- ============================================================================
-- PART 1: idempotency backstop
-- Oracle unique constraints permit multiple NULLs, so historical rows with
-- NULL transaction_ref are unaffected. Check for duplicates first:
-- ============================================================================
-- Should return no rows before adding the constraint:
--   SELECT transaction_ref, COUNT(*) FROM PAYMENTS
--    WHERE transaction_ref IS NOT NULL
--    GROUP BY transaction_ref HAVING COUNT(*) > 1;

ALTER TABLE PAYMENTS ADD CONSTRAINT uq_pay_transaction_ref UNIQUE (transaction_ref);


-- ============================================================================
-- PART 2: initiate — validate everything, create the PENDING row
-- ============================================================================
CREATE OR REPLACE PROCEDURE proc_initiate_payment (
    p_invoice_id         IN  NUMBER,
    p_payment_method_id  IN  NUMBER,
    p_gateway            IN  VARCHAR2 DEFAULT 'Razorpay',
    p_payment_id         OUT NUMBER,       -- our internal payment row
    p_amount             OUT NUMBER,       -- amount to create the gateway order for
    p_currency           OUT CHAR
)
IS
    v_inv_status       VARCHAR2(20);
    v_sub_id           NUMBER;
    v_method_active    CHAR(1);
    v_method_user_id   NUMBER;
    v_inv_user_id      NUMBER;
    v_pending_count    NUMBER;
BEGIN
    SAVEPOINT sp_initiate_payment;

    -- Lock the invoice row for the duration of validation + insert.
    -- Two concurrent initiations for the same invoice serialize here.
    BEGIN
        SELECT i.total_amount, i.currency, i.status, i.subscription_id
          INTO p_amount, p_currency, v_inv_status, v_sub_id
          FROM INVOICES i
         WHERE i.invoice_id = p_invoice_id
           FOR UPDATE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20060, 'Invoice ID ' || p_invoice_id || ' not found.');
    END;

    IF v_inv_status != 'OPEN' THEN
        RAISE_APPLICATION_ERROR(-20061,
            'Invoice ' || p_invoice_id || ' is not OPEN (status: ' || v_inv_status || ').');
    END IF;

    -- Payment method must exist, be active, and belong to the invoice owner
    BEGIN
        SELECT is_active, user_id
          INTO v_method_active, v_method_user_id
          FROM PAYMENT_METHODS
         WHERE method_id = p_payment_method_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20062,
                'Payment method ID ' || p_payment_method_id || ' not found.');
    END;

    IF v_method_active != 'Y' THEN
        RAISE_APPLICATION_ERROR(-20064, 'Payment method is inactive or expired.');
    END IF;

    SELECT user_id
      INTO v_inv_user_id
      FROM SUBSCRIPTIONS
     WHERE subscription_id = v_sub_id;

    IF v_method_user_id != v_inv_user_id THEN
        RAISE_APPLICATION_ERROR(-20063, 'Payment method does not belong to the invoice owner.');
    END IF;

    -- Optional guard: one in-flight attempt per invoice at a time
    SELECT COUNT(*)
      INTO v_pending_count
      FROM PAYMENTS
     WHERE invoice_id = p_invoice_id
       AND status = 'PENDING';

    IF v_pending_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20065,
            'A payment for invoice ' || p_invoice_id || ' is already in progress.');
    END IF;

    INSERT INTO PAYMENTS (
        payment_id, invoice_id, subscription_id, payment_method_id,
        amount, currency, status, transaction_ref, gateway,
        failure_reason, refund_amount, refund_reason, paid_at, created_at
    ) VALUES (
        payment_seq.NEXTVAL, p_invoice_id, v_sub_id, p_payment_method_id,
        p_amount, p_currency, 'PENDING', NULL, p_gateway,
        NULL, 0, NULL, NULL, CURRENT_TIMESTAMP
    )
    RETURNING payment_id INTO p_payment_id;

    COMMIT;   -- releases the invoice lock

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_initiate_payment;
        RAISE;
END proc_initiate_payment;
/


-- ============================================================================
-- PART 3: settle — idempotent, locked, atomic
-- ============================================================================
CREATE OR REPLACE PROCEDURE proc_settle_payment (
    p_payment_id       IN  NUMBER,         -- from proc_initiate_payment
    p_gateway_txn_ref  IN  VARCHAR2,       -- gateway's payment id (e.g. pay_XXXX)
    p_gateway_success  IN  CHAR,           -- 'Y' = gateway confirmed, 'N' = declined
    p_failure_reason   IN  VARCHAR2 DEFAULT NULL,
    p_result           OUT VARCHAR2        -- SETTLED | FAILED | ALREADY_SETTLED
)
IS
    v_invoice_id       NUMBER;
    v_sub_id           NUMBER;
    v_pay_status       VARCHAR2(20);
    v_pay_amount       NUMBER(12,2);
    v_inv_status       VARCHAR2(20);
    v_inv_amount       NUMBER(12,2);
    v_billing_cycle    VARCHAR2(10);
    v_dunning          NUMBER;
    v_existing_status  VARCHAR2(20);
BEGIN
    SAVEPOINT sp_settle_payment;

    -- ------------------------------------------------------------------
    -- IDEMPOTENCY CHECK: has this gateway transaction been recorded?
    -- Webhooks fire more than once in the real world; retries must be
    -- safe. If we've seen this ref, report the prior outcome, change
    -- nothing.
    -- ------------------------------------------------------------------
    BEGIN
        SELECT status
          INTO v_existing_status
          FROM PAYMENTS
         WHERE transaction_ref = p_gateway_txn_ref;

        p_result := 'ALREADY_SETTLED';   -- (prior status: v_existing_status)
        RETURN;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- not seen before — proceed
    END;

    -- Find our PENDING payment row
    BEGIN
        SELECT invoice_id, subscription_id, status, amount
          INTO v_invoice_id, v_sub_id, v_pay_status, v_pay_amount
          FROM PAYMENTS
         WHERE payment_id = p_payment_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20070, 'Payment ID ' || p_payment_id || ' not found.');
    END;

    IF v_pay_status != 'PENDING' THEN
        RAISE_APPLICATION_ERROR(-20071,
            'Payment ' || p_payment_id || ' is not PENDING (status: ' || v_pay_status || ').');
    END IF;

    -- ------------------------------------------------------------------
    -- LOCK the invoice row. From here to COMMIT, no other session can
    -- read-then-update this invoice: the double-settle race is closed.
    -- ------------------------------------------------------------------
    SELECT status, total_amount
      INTO v_inv_status, v_inv_amount
      FROM INVOICES
     WHERE invoice_id = v_invoice_id
       FOR UPDATE;

    IF p_gateway_success = 'Y' THEN

        -- Amount sanity check: what the gateway charged (recorded at
        -- initiation) must equal what the invoice demands NOW.
        IF v_pay_amount != v_inv_amount THEN
            RAISE_APPLICATION_ERROR(-20072,
                'Amount mismatch: payment ' || v_pay_amount ||
                ' vs invoice ' || v_inv_amount || '. Manual review required.');
        END IF;

        IF v_inv_status != 'OPEN' THEN
            -- Money was taken for a non-open invoice — do NOT silently
            -- succeed; this needs eyes on it.
            RAISE_APPLICATION_ERROR(-20073,
                'Gateway confirmed payment but invoice ' || v_invoice_id ||
                ' is ' || v_inv_status || '. Manual review required.');
        END IF;

        UPDATE PAYMENTS
           SET status          = 'SUCCESS',
               transaction_ref = p_gateway_txn_ref,
               paid_at         = CURRENT_TIMESTAMP
         WHERE payment_id = p_payment_id;

        UPDATE INVOICES
           SET status  = 'PAID',
               paid_at = CURRENT_TIMESTAMP
         WHERE invoice_id = v_invoice_id;

        SELECT billing_cycle
          INTO v_billing_cycle
          FROM SUBSCRIPTIONS
         WHERE subscription_id = v_sub_id;

        UPDATE SUBSCRIPTIONS
           SET dunning_attempts  = 0,
               status            = 'ACTIVE',
               next_billing_date = CASE
                   WHEN UPPER(v_billing_cycle) = 'MONTHLY' THEN ADD_MONTHS(SYSDATE, 1)
                   WHEN UPPER(v_billing_cycle) = 'YEARLY'  THEN ADD_MONTHS(SYSDATE, 12)
                   ELSE next_billing_date
               END
         WHERE subscription_id = v_sub_id;

        p_result := 'SETTLED';

    ELSE  -- gateway declined

        UPDATE PAYMENTS
           SET status          = 'FAILED',
               transaction_ref = p_gateway_txn_ref,
               failure_reason  = NVL(p_failure_reason, 'Declined by gateway')
         WHERE payment_id = p_payment_id;

        UPDATE SUBSCRIPTIONS
           SET dunning_attempts = dunning_attempts + 1
         WHERE subscription_id = v_sub_id
        RETURNING dunning_attempts INTO v_dunning;

        IF v_dunning >= 3 THEN
            UPDATE SUBSCRIPTIONS
               SET status = 'PAST_DUE'
             WHERE subscription_id = v_sub_id;
        END IF;

        p_result := 'FAILED';

    END IF;

    COMMIT;

EXCEPTION
    -- Unique constraint backstop: two sessions passed the idempotency
    -- check simultaneously; the second insert/update of the same
    -- transaction_ref lands here. Treat as already settled.
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO sp_settle_payment;
        p_result := 'ALREADY_SETTLED';
    WHEN OTHERS THEN
        ROLLBACK TO sp_settle_payment;
        RAISE;
END proc_settle_payment;
/


-- ============================================================================
-- VERIFICATION TESTS (SQL Workshop, DBMS Output on)
-- Uses an OPEN invoice from your seed data — adjust IDs to match:
--   SELECT i.invoice_id, i.total_amount, s.user_id, pm.method_id
--     FROM invoices i
--     JOIN subscriptions s    ON s.subscription_id = i.subscription_id
--     JOIN payment_methods pm ON pm.user_id = s.user_id AND pm.is_active='Y'
--    WHERE i.status = 'OPEN' AND ROWNUM = 1;
-- ============================================================================
/*
DECLARE
    v_payment_id NUMBER;
    v_amount     NUMBER;
    v_currency   CHAR(3);
    v_result     VARCHAR2(30);
BEGIN
    -- 1) Initiate
    proc_initiate_payment(
        p_invoice_id        => :INVOICE_ID,
        p_payment_method_id => :METHOD_ID,
        p_gateway           => 'Razorpay',
        p_payment_id        => v_payment_id,
        p_amount            => v_amount,
        p_currency          => v_currency);
    DBMS_OUTPUT.PUT_LINE('Initiated payment ' || v_payment_id || ' for ' || v_currency || v_amount);

    -- 2) Double-initiate should fail with -20065 (one in-flight attempt rule)
    BEGIN
        proc_initiate_payment(:INVOICE_ID, :METHOD_ID, 'Razorpay',
                              v_payment_id, v_amount, v_currency);
        DBMS_OUTPUT.PUT_LINE('FAIL: double-initiate was allowed');
    EXCEPTION WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('OK: double-initiate blocked -> ' || SQLERRM);
    END;

    -- 3) Settle (simulating gateway success)
    proc_settle_payment(v_payment_id, 'pay_TEST0001', 'Y', NULL, v_result);
    DBMS_OUTPUT.PUT_LINE('Settle #1: ' || v_result);          -- SETTLED

    -- 4) Replay the same webhook — must be a no-op
    proc_settle_payment(v_payment_id, 'pay_TEST0001', 'Y', NULL, v_result);
    DBMS_OUTPUT.PUT_LINE('Settle #2 (replay): ' || v_result); -- ALREADY_SETTLED

    ROLLBACK;  -- NOTE: procs COMMIT internally, so this only clears leftovers.
               -- Re-run your seed/reset scripts if you want pristine data.
END;
/
*/
