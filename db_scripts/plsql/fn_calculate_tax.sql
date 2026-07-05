CREATE OR REPLACE FUNCTION fn_calculate_tax (
    p_subtotal IN NUMBER,
    p_country  IN VARCHAR2
) RETURN NUMBER
IS
    v_rate       NUMBER(5,2) := 0;
    v_tax_amount NUMBER(12,2);
BEGIN
    -- Look up the active tax rate for the given country
    BEGIN
        SELECT rate_percentage
          INTO v_rate
          FROM TAX_RATES
         WHERE UPPER(country) = UPPER(p_country)
           AND is_active = 'Y'
           AND ROWNUM = 1
         ORDER BY effective_from DESC;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            -- No tax rate found for this country — tax is 0
            v_rate := 0;
    END;

    v_tax_amount := ROUND(p_subtotal * v_rate / 100, 2);

    RETURN v_tax_amount;

EXCEPTION
    WHEN OTHERS THEN
        RAISE;
END fn_calculate_tax;
