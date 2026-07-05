CREATE OR REPLACE PROCEDURE proc_create_subscription (
    p_user_id         IN  NUMBER,
    p_plan_id         IN  NUMBER,
    p_billing_cycle   IN  VARCHAR2,   -- 'MONTHLY' or 'YEARLY'
    p_subscription_id OUT NUMBER
)
IS
    v_user_status     VARCHAR2(20);
    v_plan_exists     NUMBER;
    v_active_sub      NUMBER;
    v_trial_days      NUMBER;
    v_start_date      DATE := SYSDATE;
    v_end_date        DATE;
    v_trial_end_date  DATE;
    v_next_billing    DATE;
    v_plan_price      NUMBER(10,2);
BEGIN
    -- Validate user exists and is ACTIVE
    BEGIN
        SELECT status
          INTO v_user_status
          FROM USERS
         WHERE user_id = p_user_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20040, 'User ID ' || p_user_id || ' not found.');
    END;

    IF v_user_status != 'ACTIVE' THEN
        RAISE_APPLICATION_ERROR(-20041, 'User ' || p_user_id || ' is not ACTIVE (current status: ' || v_user_status || ').');
    END IF;

    -- Validate plan exists and is active
    BEGIN
        SELECT trial_period_days
          INTO v_trial_days
          FROM SUBSCRIPTION_PLANS
         WHERE plan_id = p_plan_id
           AND is_active = 'Y';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20042, 'Plan ID ' || p_plan_id || ' not found or inactive.');
    END;

    -- Check no duplicate active subscription
    SELECT COUNT(*)
      INTO v_active_sub
      FROM SUBSCRIPTIONS
     WHERE user_id = p_user_id
       AND status IN ('ACTIVE', 'TRIALING');

    IF v_active_sub > 0 THEN
        RAISE_APPLICATION_ERROR(-20043, 'User ' || p_user_id || ' already has an active subscription. Cancel it first.');
    END IF;

    -- Validate billing cycle
    IF UPPER(p_billing_cycle) NOT IN ('MONTHLY', 'YEARLY') THEN
        RAISE_APPLICATION_ERROR(-20044, 'Invalid billing cycle: ' || p_billing_cycle);
    END IF;

    -- Get price to determine if Free plan
    v_plan_price := fn_get_plan_price(p_plan_id, p_billing_cycle);

    -- Calculate dates
    IF v_trial_days > 0 AND v_plan_price > 0 THEN
        -- Paid plan with trial
        v_trial_end_date := v_start_date + v_trial_days;
        v_next_billing   := v_trial_end_date;
    ELSIF v_plan_price = 0 THEN
        -- Free plan — no billing
        v_trial_end_date := NULL;
        v_next_billing   := NULL;
    ELSE
        -- Paid plan, no trial
        v_trial_end_date := NULL;
        IF UPPER(p_billing_cycle) = 'MONTHLY' THEN
            v_next_billing := ADD_MONTHS(v_start_date, 1);
        ELSE
            v_next_billing := ADD_MONTHS(v_start_date, 12);
        END IF;
    END IF;

    -- Set end_date for yearly plans
    IF UPPER(p_billing_cycle) = 'YEARLY' AND v_plan_price > 0 THEN
        v_end_date := ADD_MONTHS(v_start_date, 12);
    ELSE
        v_end_date := NULL;
    END IF;

    -- Insert subscription
    INSERT INTO SUBSCRIPTIONS (
        subscription_id, user_id, plan_id, billing_cycle, status,
        start_date, end_date, trial_end_date, next_billing_date,
        auto_renew, cancelled_at, cancellation_reason, dunning_attempts
    ) VALUES (
        subscription_seq.NEXTVAL,
        p_user_id,
        p_plan_id,
        UPPER(p_billing_cycle),
        CASE
            WHEN v_trial_days > 0 AND v_plan_price > 0 THEN 'TRIALING'
            ELSE 'ACTIVE'
        END,
        v_start_date,
        v_end_date,
        v_trial_end_date,
        v_next_billing,
        'Y',
        NULL,
        NULL,
        0
    )
    RETURNING subscription_id INTO p_subscription_id;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Subscription created. ID: ' || p_subscription_id ||
                         ' | Status: ' || CASE WHEN v_trial_days > 0 AND v_plan_price > 0 THEN 'TRIALING' ELSE 'ACTIVE' END);

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error creating subscription: ' || SQLERRM);
        RAISE;
END proc_create_subscription;
