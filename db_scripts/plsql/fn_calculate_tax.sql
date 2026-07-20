-- ============================================================
-- Function: fn_calculate_tax
-- Purpose:  Calculate tax amount for a subtotal based on country
-- Usage:    SELECT fn_calculate_tax(100, 'India') FROM DUAL;
-- Fix log:  ORDER BY moved into an inline view — Oracle applies
--           ROWNUM before ORDER BY, so the old query returned an
--           arbitrary matching row instead of the latest one.
--           Also: future-dated rates (effective_from > today) are
--           now excluded until they take effect.
-- ============================================================

CREATE OR REPLACE FUNCTION fn_calculate_tax (
    p_subtotal IN NUMBER,
    p_country  IN VARCHAR2
) RETURN NUMBER
IS
    v_rate       NUMBER(5,2) := 0;
    v_tax_amount NUMBER(12,2);
BEGIN
    -- Look up the latest active, in-effect tax rate for the country
    BEGIN
        SELECT rate_percentage
          INTO v_rate
          FROM (
                SELECT rate_percentage
                  FROM TAX_RATES
                 WHERE UPPER(country) = UPPER(p_country)
                   AND is_active = 'Y'
                   AND effective_from <= TRUNC(SYSDATE)
                 ORDER BY effective_from DESC, tax_rate_id DESC
               )
         WHERE ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            -- No tax rate found for this country — tax is 0
            v_rate := 0;
    END;

    v_tax_amount := ROUND(p_subtotal * v_rate / 100, 2);

    RETURN v_tax_amount;
END fn_calculate_tax;
/

-- ============================================================
-- TEST BLOCK (uncomment and run in SQL Workshop to verify)
-- ============================================================
/*
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- fn_calculate_tax Tests ---');

    -- India GST 18% on $100 = $18.00
    DBMS_OUTPUT.PUT_LINE('India $100:  ' || fn_calculate_tax(100, 'India'));          -- Expected: 18

    -- UK VAT 20% on $99 = $19.80
    DBMS_OUTPUT.PUT_LINE('UK $99:      ' || fn_calculate_tax(99, 'United Kingdom'));  -- Expected: 19.8

    -- US: two seed rows (CA 8.25, NY 8.00) share the same effective_from,
    -- so the tax_rate_id DESC tiebreaker picks the newer row (NY, 8.00).
    -- 29 * 8.00% = 2.32. Deterministic now — the old version could
    -- return either 2.32 or 2.39 depending on the optimizer.
    DBMS_OUTPUT.PUT_LINE('US $29:      ' || fn_calculate_tax(29, 'United States'));   -- Expected: 2.32

    -- Unknown country = 0
    DBMS_OUTPUT.PUT_LINE('Mars $100:   ' || fn_calculate_tax(100, 'Mars'));           -- Expected: 0
END;
/
*/