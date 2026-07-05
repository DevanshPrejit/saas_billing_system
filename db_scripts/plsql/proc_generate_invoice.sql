CREATE OR REPLACE PROCEDURE proc_generate_invoice ( 
    p_subscription_id IN  NUMBER, 
    p_invoice_id      OUT NUMBER 
) 
IS 
    v_plan_id         NUMBER; 
    v_billing_cycle   VARCHAR2(10); 
    v_user_id         NUMBER; 
    v_country         VARCHAR2(100); 
    v_sub_status      VARCHAR2(20); 
 
    v_subtotal        NUMBER(12,2); 
    v_tax_amount      NUMBER(12,2); 
    v_total           NUMBER(12,2); 
    v_currency        CHAR(3) := 'USD'; 
 
    v_invoice_num     VARCHAR2(30); 
    v_period_start    DATE; 
    v_period_end      DATE; 
    v_due_date        DATE; 
    v_plan_name       VARCHAR2(100); 
BEGIN 
    SAVEPOINT sp_generate_invoice; 
    -- Get subscription details 
    BEGIN 
        SELECT s.plan_id, s.billing_cycle, s.user_id, s.status 
          INTO v_plan_id, v_billing_cycle, v_user_id, v_sub_status 
          FROM SUBSCRIPTIONS s 
         WHERE s.subscription_id = p_subscription_id; 
    EXCEPTION 
        WHEN NO_DATA_FOUND THEN 
            RAISE_APPLICATION_ERROR(-20050, 'Subscription ID ' || p_subscription_id || ' not found.'); 
    END; 
 
    -- Only generate for ACTIVE or TRIALING subscriptions 
    IF v_sub_status NOT IN ('ACTIVE', 'TRIALING') THEN 
        RAISE_APPLICATION_ERROR(-20051, 'Cannot generate invoice. Subscription status is ' || v_sub_status); 
    END IF; 
 
    -- Get user country for tax 
    SELECT country 
      INTO v_country 
      FROM USERS 
     WHERE user_id = v_user_id; 
 
    -- Get plan name 
    SELECT name 
      INTO v_plan_name 
      FROM SUBSCRIPTION_PLANS 
     WHERE plan_id = v_plan_id; 
 
    -- Calculate pricing 
    v_subtotal := fn_get_plan_price(v_plan_id, v_billing_cycle); 
 
    -- Free plan — no invoice needed 
    IF v_subtotal = 0 THEN 
        RAISE_APPLICATION_ERROR(-20052, 'Cannot generate invoice for free plan (amount = $0).'); 
    END IF; 
 
    v_tax_amount := fn_calculate_tax(v_subtotal, v_country); 
    v_total      := v_subtotal + v_tax_amount; 
 
    -- Calculate billing period 
    v_period_start := SYSDATE; 
    IF UPPER(v_billing_cycle) = 'MONTHLY' THEN 
        v_period_end := ADD_MONTHS(v_period_start, 1); 
    ELSE 
        v_period_end := ADD_MONTHS(v_period_start, 12); 
    END IF; 
    v_due_date := v_period_start + 15;  -- 15 days to pay 
 
    -- Generate invoice number 
    v_invoice_num := 'INV-' || LPAD(invoice_number_seq.NEXTVAL, 6, '0'); 
 
    -- Insert invoice 
    INSERT INTO INVOICES ( 
        invoice_id, subscription_id, invoice_number, 
        subtotal, discount_amount, tax_amount, total_amount, 
        currency, status, billing_period_start, billing_period_end, 
        due_date, paid_at, notes, coupon_id, generated_at 
    ) VALUES ( 
        invoice_seq.NEXTVAL, 
        p_subscription_id, 
        v_invoice_num, 
        v_subtotal, 
        0,              -- no discount in MVP 
        v_tax_amount, 
        v_total, 
        v_currency, 
        'OPEN', 
        v_period_start, 
        v_period_end, 
        v_due_date, 
        NULL,           -- not paid yet 
        'Auto-generated invoice for ' || v_plan_name || ' (' || v_billing_cycle || ')', 
        NULL, 
        CURRENT_TIMESTAMP 
    ) 
    RETURNING invoice_id INTO p_invoice_id; 
 
    -- Insert SUBSCRIPTION line item 
    INSERT INTO INVOICE_LINE_ITEMS ( 
        line_item_id, invoice_id, description, item_type, 
        quantity, unit_price, amount, tax_rate_id 
    ) VALUES ( 
        line_item_seq.NEXTVAL, 
        p_invoice_id, 
        v_plan_name || ' Plan — ' || v_billing_cycle || ' Subscription', 
        'SUBSCRIPTION', 
        1, 
        v_subtotal, 
        v_subtotal, 
        NULL 
    ); 
 
    -- Insert TAX line item (if applicable) 
    IF v_tax_amount > 0 THEN 
        INSERT INTO INVOICE_LINE_ITEMS ( 
            line_item_id, invoice_id, description, item_type, 
            quantity, unit_price, amount, tax_rate_id 
        ) VALUES ( 
            line_item_seq.NEXTVAL, 
            p_invoice_id, 
            'Tax (' || v_country || ')', 
            'TAX', 
            1, 
            v_tax_amount, 
            v_tax_amount, 
            NULL 
        ); 
    END IF; 
 
    COMMIT; 
 
    DBMS_OUTPUT.PUT_LINE('Invoice generated. ID: ' || p_invoice_id || 
                         ' | Number: ' || v_invoice_num || 
                         ' | Total: $' || v_total); 
 
EXCEPTION 
    WHEN OTHERS THEN 
        ROLLBACK TO sp_generate_invoice; 
        DBMS_OUTPUT.PUT_LINE('Error generating invoice: ' || SQLERRM); 
        RAISE; 
END proc_generate_invoice;
