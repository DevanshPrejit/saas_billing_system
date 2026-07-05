CREATE OR REPLACE PROCEDURE proc_process_payment ( 
    p_invoice_id         IN  NUMBER, 
    p_payment_method_id  IN  NUMBER, 
    p_gateway            IN  VARCHAR2 DEFAULT 'Stripe', 
    p_simulate_success   IN  CHAR     DEFAULT 'Y',   -- 'Y' = success, 'N' = simulate failure 
    p_success            OUT CHAR                     -- returns 'Y' or 'N' 
) 
IS 
    v_inv_amount       NUMBER(12,2); 
    v_inv_currency     CHAR(3); 
    v_inv_status       VARCHAR2(20); 
    v_sub_id           NUMBER; 
    v_method_active    CHAR(1); 
    v_method_user_id   NUMBER; 
    v_inv_user_id      NUMBER; 
    v_billing_cycle    VARCHAR2(10); 
    v_dunning          NUMBER; 
    v_txn_ref          VARCHAR2(200); 
BEGIN 
    SAVEPOINT sp_process_payment; 
    -- Get invoice details 
    BEGIN 
        SELECT i.total_amount, i.currency, i.status, i.subscription_id 
          INTO v_inv_amount, v_inv_currency, v_inv_status, v_sub_id 
          FROM INVOICES i 
         WHERE i.invoice_id = p_invoice_id; 
    EXCEPTION 
        WHEN NO_DATA_FOUND THEN 
            RAISE_APPLICATION_ERROR(-20060, 'Invoice ID ' || p_invoice_id || ' not found.'); 
    END; 
 
    -- Only pay OPEN invoices 
    IF v_inv_status != 'OPEN' THEN 
        RAISE_APPLICATION_ERROR(-20061, 'Invoice ' || p_invoice_id || ' is not OPEN (status: ' || v_inv_status || ').'); 
    END IF; 
 
    -- Validate payment method exists, is active, and belongs to the right user 
    BEGIN 
        SELECT is_active, user_id 
          INTO v_method_active, v_method_user_id 
          FROM PAYMENT_METHODS 
         WHERE method_id = p_payment_method_id; 
    EXCEPTION 
        WHEN NO_DATA_FOUND THEN 
            RAISE_APPLICATION_ERROR(-20062, 'Payment method ID ' || p_payment_method_id || ' not found.'); 
    END; 
 
    -- Get invoice's user (through subscription) 
    SELECT user_id 
      INTO v_inv_user_id 
      FROM SUBSCRIPTIONS 
     WHERE subscription_id = v_sub_id; 
 
    IF v_method_user_id != v_inv_user_id THEN 
        RAISE_APPLICATION_ERROR(-20063, 'Payment method does not belong to the invoice owner.'); 
    END IF; 
 
    -- Generate a fake transaction reference 
    v_txn_ref := 'TXN-' || TO_CHAR(SYSDATE, 'YYYYMMDD') || '-' || p_invoice_id || '-' || DBMS_RANDOM.STRING('U', 6); 
 
    -- ---- SUCCESS PATH ---- 
    IF p_simulate_success = 'Y' AND v_method_active = 'Y' THEN 
 
        -- Insert successful payment 
        INSERT INTO PAYMENTS ( 
            payment_id, invoice_id, subscription_id, payment_method_id, 
            amount, currency, status, transaction_ref, gateway, 
            failure_reason, refund_amount, refund_reason, paid_at, created_at 
        ) VALUES ( 
            payment_seq.NEXTVAL, 
            p_invoice_id, 
            v_sub_id, 
            p_payment_method_id, 
            v_inv_amount, 
            v_inv_currency, 
            'SUCCESS', 
            v_txn_ref, 
            p_gateway, 
            NULL, 
            0, 
            NULL, 
            CURRENT_TIMESTAMP, 
            CURRENT_TIMESTAMP 
        ); 
 
        -- Update invoice status 
        UPDATE INVOICES 
           SET status  = 'PAID', 
               paid_at = CURRENT_TIMESTAMP 
         WHERE invoice_id = p_invoice_id; 
 
        -- Reset dunning and update next billing date 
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
 
        p_success := 'Y'; 
 
        DBMS_OUTPUT.PUT_LINE('Payment SUCCESS. TXN: ' || v_txn_ref || ' | Amount: ' || v_inv_currency || ' ' || v_inv_amount); 
 
    -- ---- FAILURE PATH ---- 
    ELSE 
 
        -- Insert failed payment 
        INSERT INTO PAYMENTS ( 
            payment_id, invoice_id, subscription_id, payment_method_id, 
            amount, currency, status, transaction_ref, gateway, 
            failure_reason, refund_amount, refund_reason, paid_at, created_at 
        ) VALUES ( 
            payment_seq.NEXTVAL, 
            p_invoice_id, 
            v_sub_id, 
            p_payment_method_id, 
            v_inv_amount, 
            v_inv_currency, 
            'FAILED', 
            v_txn_ref, 
            p_gateway, 
            CASE 
                WHEN v_method_active = 'N' THEN 'Payment method is inactive or expired' 
                ELSE 'Payment declined by gateway (simulated failure)' 
            END, 
            0, 
            NULL, 
            NULL, 
            CURRENT_TIMESTAMP 
        ); 
 
        -- Increment dunning 
        UPDATE SUBSCRIPTIONS 
           SET dunning_attempts = dunning_attempts + 1 
         WHERE subscription_id = v_sub_id 
        RETURNING dunning_attempts INTO v_dunning; 
 
        -- Auto-mark PAST_DUE if dunning >= 3 
        IF v_dunning >= 3 THEN 
            UPDATE SUBSCRIPTIONS 
               SET status = 'PAST_DUE' 
             WHERE subscription_id = v_sub_id; 
 
            DBMS_OUTPUT.PUT_LINE('¿ Subscription ' || v_sub_id || ' marked PAST_DUE (dunning attempts: ' || v_dunning || ')'); 
        END IF; 
 
        p_success := 'N'; 
 
        DBMS_OUTPUT.PUT_LINE('Payment FAILED. TXN: ' || v_txn_ref || ' | Dunning: ' || v_dunning); 
 
    END IF; 
 
    COMMIT; 
 
EXCEPTION 
    WHEN OTHERS THEN 
        ROLLBACK TO sp_process_payment; 
        p_success := 'N'; 
        DBMS_OUTPUT.PUT_LINE('Error processing payment: ' || SQLERRM); 
        RAISE; 
END proc_process_payment;
