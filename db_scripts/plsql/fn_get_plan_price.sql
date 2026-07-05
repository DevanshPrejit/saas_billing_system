CREATE OR REPLACE FUNCTION fn_get_plan_price ( 
    p_plan_id       IN NUMBER, 
    p_billing_cycle IN VARCHAR2   -- 'MONTHLY' or 'YEARLY' 
) RETURN NUMBER 
IS 
    v_price NUMBER(10,2); 
BEGIN 
    IF UPPER(p_billing_cycle) = 'MONTHLY' THEN 
        SELECT price_monthly 
          INTO v_price 
          FROM SUBSCRIPTION_PLANS 
         WHERE plan_id = p_plan_id; 
 
    ELSIF UPPER(p_billing_cycle) = 'YEARLY' THEN 
        SELECT price_yearly 
          INTO v_price 
          FROM SUBSCRIPTION_PLANS 
         WHERE plan_id = p_plan_id; 
 
    ELSE 
        RAISE_APPLICATION_ERROR(-20001, 'Invalid billing cycle: ' || p_billing_cycle || '. Must be MONTHLY or YEARLY.'); 
    END IF; 
 
    RETURN v_price; 
 
EXCEPTION 
    WHEN NO_DATA_FOUND THEN 
        RAISE_APPLICATION_ERROR(-20002, 'Plan ID ' || p_plan_id || ' not found.'); 
    WHEN OTHERS THEN 
        RAISE; 
END fn_get_plan_price;
