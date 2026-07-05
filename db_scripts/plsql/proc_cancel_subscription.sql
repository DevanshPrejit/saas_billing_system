CREATE OR REPLACE PROCEDURE proc_cancel_subscription ( 
    p_subscription_id IN NUMBER, 
    p_reason          IN VARCHAR2 DEFAULT NULL, 
    p_performed_by    IN VARCHAR2 DEFAULT 'SYSTEM' 
) 
IS 
    v_current_status VARCHAR2(20); 
    v_voided_count   NUMBER := 0; 
BEGIN 
    SAVEPOINT sp_cancel_subscription; 
    -- Get current status 
    BEGIN 
        SELECT status 
          INTO v_current_status 
          FROM SUBSCRIPTIONS 
         WHERE subscription_id = p_subscription_id; 
    EXCEPTION 
        WHEN NO_DATA_FOUND THEN 
            RAISE_APPLICATION_ERROR(-20070, 'Subscription ID ' || p_subscription_id || ' not found.'); 
    END; 
 
    -- Can't cancel if already cancelled or expired 
    IF v_current_status IN ('CANCELLED', 'EXPIRED') THEN 
        RAISE_APPLICATION_ERROR(-20071, 'Subscription ' || p_subscription_id || 
                                ' is already ' || v_current_status || '.'); 
    END IF; 
 
    -- Update subscription 
    UPDATE SUBSCRIPTIONS 
       SET status              = 'CANCELLED', 
           cancelled_at        = CURRENT_TIMESTAMP, 
           cancellation_reason = NVL(p_reason, 'No reason provided'), 
           auto_renew          = 'N' 
     WHERE subscription_id = p_subscription_id; 
 
    -- Void any OPEN invoices for this subscription 
    UPDATE INVOICES 
       SET status = 'VOID', 
           notes  = notes || ' | Voided due to subscription cancellation' 
     WHERE subscription_id = p_subscription_id 
       AND status = 'OPEN'; 
 
    v_voided_count := SQL%ROWCOUNT; 
 
    COMMIT; 
 
    DBMS_OUTPUT.PUT_LINE('Subscription ' || p_subscription_id || ' cancelled.' || 
                         ' | Previous status: ' || v_current_status || 
                         ' | Invoices voided: ' || v_voided_count || 
                         ' | Reason: ' || NVL(p_reason, 'No reason provided')); 
 
EXCEPTION 
    WHEN OTHERS THEN 
        ROLLBACK TO sp_cancel_subscription; 
        DBMS_OUTPUT.PUT_LINE('Error cancelling subscription: ' || SQLERRM); 
        RAISE; 
END proc_cancel_subscription;
