CREATE OR REPLACE PROCEDURE proc_update_user_status (
    p_user_id    IN NUMBER,
    p_new_status IN VARCHAR2   -- ACTIVE, SUSPENDED, DELETED, PENDING
)
IS
    v_current_status VARCHAR2(20);
BEGIN
    -- Validate status value
    IF UPPER(p_new_status) NOT IN ('ACTIVE', 'SUSPENDED', 'DELETED', 'PENDING') THEN
        RAISE_APPLICATION_ERROR(-20020, 'Invalid status: ' || p_new_status || '. Must be ACTIVE, SUSPENDED, DELETED, or PENDING.');
    END IF;

    -- Check user exists and get current status
    BEGIN
        SELECT status
          INTO v_current_status
          FROM USERS
         WHERE user_id = p_user_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20021, 'User ID ' || p_user_id || ' not found.');
    END;

    -- Prevent no-op updates
    IF UPPER(v_current_status) = UPPER(p_new_status) THEN
        DBMS_OUTPUT.PUT_LINE('User ' || p_user_id || ' is already ' || p_new_status || '. No change made.');
        RETURN;
    END IF;

    -- Update status
    UPDATE USERS
       SET status     = UPPER(p_new_status),
           updated_at = CURRENT_TIMESTAMP
     WHERE user_id = p_user_id;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('User ' || p_user_id || ' status changed: ' || v_current_status || ' ¿ ' || UPPER(p_new_status));

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error updating user status: ' || SQLERRM);
        RAISE;
END proc_update_user_status;
