CREATE OR REPLACE PROCEDURE proc_create_user (
    p_email        IN  VARCHAR2,
    p_full_name    IN  VARCHAR2,
    p_company_name IN  VARCHAR2 DEFAULT NULL,
    p_phone        IN  VARCHAR2,
    p_country      IN  VARCHAR2,
    p_timezone     IN  VARCHAR2 DEFAULT 'UTC',
    p_user_id      OUT NUMBER
)
IS
    v_email_count NUMBER;
BEGIN
    -- Validate required fields
    IF p_email IS NULL OR p_full_name IS NULL OR p_phone IS NULL OR p_country IS NULL THEN
        RAISE_APPLICATION_ERROR(-20010, 'Required fields missing: email, full_name, phone, and country are mandatory.');
    END IF;

    -- Check email uniqueness
    SELECT COUNT(*)
      INTO v_email_count
      FROM USERS
     WHERE LOWER(email) = LOWER(p_email);

    IF v_email_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20011, 'Email already exists: ' || p_email);
    END IF;

    -- Insert user
    INSERT INTO USERS (
        user_id, email, full_name, company_name, phone,
        country, timezone, status, created_at, updated_at
    ) VALUES (
        user_seq.NEXTVAL,
        LOWER(TRIM(p_email)),
        TRIM(p_full_name),
        TRIM(p_company_name),
        TRIM(p_phone),
        TRIM(p_country),
        NVL(TRIM(p_timezone), 'UTC'),
        'ACTIVE',
        CURRENT_TIMESTAMP,
        CURRENT_TIMESTAMP
    )
    RETURNING user_id INTO p_user_id;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('User created successfully. User ID: ' || p_user_id);

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error creating user: ' || SQLERRM);
        RAISE;
END proc_create_user;
