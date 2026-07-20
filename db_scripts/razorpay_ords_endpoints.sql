-- ============================================================================
-- ORDS ENDPOINTS: /billing/payments/initiate  and  /billing/payments/settle
-- Run in: SQL Workshop > SQL Scripts  (AFTER payment_hardening.sql)
--
-- These are called ONLY by your Vercel serverless functions, never by the
-- browser. A shared secret in the X-Api-Secret header keeps casual callers
-- out (see BILLING_CONFIG below). This is demo-grade auth — good enough
-- for a portfolio project, and be upfront about that in interviews.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Config table for the shared secret (so it isn't hardcoded in module source)
-- ----------------------------------------------------------------------------
CREATE TABLE BILLING_CONFIG (
    config_key    VARCHAR2(50) PRIMARY KEY,
    config_value  VARCHAR2(500) NOT NULL
);

-- CHANGE THIS VALUE. Generate one: any long random string (32+ chars).
-- The SAME value goes in Vercel env var ORDS_API_SECRET.
INSERT INTO BILLING_CONFIG (config_key, config_value)
VALUES ('ORDS_API_SECRET', 'G}QXML+RHKrPV7]Ewu}0m7#&A!n_kB7Ax{?m');
COMMIT;

CREATE OR REPLACE FUNCTION fn_check_api_secret (p_provided IN VARCHAR2)
RETURN BOOLEAN
IS
    v_expected VARCHAR2(500);
BEGIN
    SELECT config_value INTO v_expected
      FROM BILLING_CONFIG WHERE config_key = 'ORDS_API_SECRET';
    RETURN p_provided IS NOT NULL AND p_provided = v_expected;
EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN FALSE;
END fn_check_api_secret;
/

-- ----------------------------------------------------------------------------
-- ORDS handlers (added to your existing billing.v1 module)
-- ----------------------------------------------------------------------------
BEGIN
  ------------------------------------------------------------------
  -- POST /billing/payments/initiate
  -- body: { "invoice_id": 1, "payment_method_id": 2 }
  -- resp: { "paymentId": 55, "amount": 118, "currency": "USD" }
  ------------------------------------------------------------------
  ORDS.DEFINE_TEMPLATE(p_module_name => 'billing.v1',
                       p_pattern     => 'payments/initiate');

  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'payments/initiate',
      p_method      => 'POST',
      p_source_type => 'plsql/block',
      p_source      => q'[
DECLARE
  v_payment_id NUMBER;
  v_amount     NUMBER;
  v_currency   CHAR(3);
BEGIN
  IF NOT fn_check_api_secret(:api_secret) THEN
    :status_code := 401;
    HTP.P('{"message":"Unauthorized"}');
    RETURN;
  END IF;

  proc_initiate_payment(
      p_invoice_id        => :invoice_id,
      p_payment_method_id => :payment_method_id,
      p_gateway           => 'Razorpay',
      p_payment_id        => v_payment_id,
      p_amount            => v_amount,
      p_currency          => v_currency);

  HTP.P('{"paymentId": ' || v_payment_id ||
        ', "amount": '   || v_amount     ||
        ', "currency": "'|| TRIM(v_currency) || '"}');
EXCEPTION WHEN OTHERS THEN
  :status_code := 400;
  HTP.P('{"message": "' || REPLACE(REPLACE(SQLERRM, '"', ' '), CHR(10), ' ') || '"}');
END;]');

  ORDS.DEFINE_PARAMETER(
      p_module_name        => 'billing.v1',
      p_pattern            => 'payments/initiate',
      p_method             => 'POST',
      p_name               => 'X-Api-Secret',
      p_bind_variable_name => 'api_secret',
      p_source_type        => 'HEADER',
      p_param_type         => 'STRING',
      p_access_method      => 'IN');

  ------------------------------------------------------------------
  -- POST /billing/payments/settle
  -- body: { "payment_id": 55, "gateway_txn_ref": "pay_XXXX",
  --         "success": "Y", "failure_reason": null }
  -- resp: { "result": "SETTLED" | "FAILED" | "ALREADY_SETTLED" }
  ------------------------------------------------------------------
  ORDS.DEFINE_TEMPLATE(p_module_name => 'billing.v1',
                       p_pattern     => 'payments/settle');

  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'payments/settle',
      p_method      => 'POST',
      p_source_type => 'plsql/block',
      p_source      => q'[
DECLARE
  v_result VARCHAR2(30);
BEGIN
  IF NOT fn_check_api_secret(:api_secret) THEN
    :status_code := 401;
    HTP.P('{"message":"Unauthorized"}');
    RETURN;
  END IF;

  proc_settle_payment(
      p_payment_id      => :payment_id,
      p_gateway_txn_ref => :gateway_txn_ref,
      p_gateway_success => :success,
      p_failure_reason  => :failure_reason,
      p_result          => v_result);

  HTP.P('{"result": "' || v_result || '"}');
EXCEPTION WHEN OTHERS THEN
  :status_code := 400;
  HTP.P('{"message": "' || REPLACE(REPLACE(SQLERRM, '"', ' '), CHR(10), ' ') || '"}');
END;]');

  ORDS.DEFINE_PARAMETER(
      p_module_name        => 'billing.v1',
      p_pattern            => 'payments/settle',
      p_method             => 'POST',
      p_name               => 'X-Api-Secret',
      p_bind_variable_name => 'api_secret',
      p_source_type        => 'HEADER',
      p_param_type         => 'STRING',
      p_access_method      => 'IN');

  COMMIT;
END;
/
