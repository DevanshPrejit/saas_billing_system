-- ============================================================================
-- SaaS Billing System — ORDS REST API Setup (fresh)
-- Run in: SQL Workshop > SQL Scripts (as WKSP_SAASBILLINGSYSTEM)
--
-- What this does:
--   PART 1: Recreates the 3 reporting views with the exact columns the
--           frontend (billing-admin.js) expects.
--   PART 2: Best-effort deletion of the old modules (api, v1_api, sample hr).
--   PART 3: Defines a fresh module  billing.v1  at base path /billing/
--           with handlers matched 1:1 to js/api.js.
--   PART 4: CORS - allows localhost dev origins to call the API.
--
-- Frontend base URL after this runs:
--   https://oracleapex.com/ords/saas_billing_system/billing
-- ============================================================================


-- ============================================================================
-- PART 1: VIEWS (columns match frontend field names exactly)
-- ============================================================================

CREATE OR REPLACE VIEW vw_dashboard_summary AS
SELECT
    (SELECT COUNT(*) FROM users)                                    AS total_users,
    (SELECT COUNT(*) FROM users WHERE status = 'ACTIVE')            AS total_active_users,
    (SELECT COUNT(*) FROM subscriptions WHERE status = 'ACTIVE')    AS active_subscriptions,
    (SELECT COUNT(*) FROM subscriptions WHERE status = 'TRIALING')  AS trialing_subscriptions,
    (SELECT COUNT(*) FROM subscriptions WHERE status = 'PAST_DUE')  AS past_due_subscriptions,
    (SELECT COUNT(*) FROM subscriptions WHERE status = 'CANCELLED') AS cancelled_subscriptions,
    (SELECT NVL(SUM(amount - NVL(refund_amount, 0)), 0)
       FROM payments WHERE status = 'SUCCESS')                      AS total_revenue,
    (SELECT NVL(SUM(amount - NVL(refund_amount, 0)), 0)
       FROM payments
      WHERE status = 'SUCCESS'
        AND paid_at >= TRUNC(SYSDATE, 'MM'))                        AS revenue_this_month,
    (SELECT COUNT(*) FROM invoices WHERE status = 'OPEN')           AS pending_invoices,
    (SELECT NVL(SUM(total_amount), 0)
       FROM invoices WHERE status = 'OPEN')                         AS pending_amount,
    (SELECT COUNT(*) FROM payments WHERE status = 'SUCCESS')        AS successful_payments,
    (SELECT COUNT(*) FROM payments WHERE status = 'FAILED')         AS failed_payments
FROM dual;

CREATE OR REPLACE VIEW vw_active_subscriptions AS
SELECT
    s.subscription_id,
    s.user_id,
    u.full_name,
    u.email,
    p.name              AS plan_name,
    s.billing_cycle,
    s.status            AS subscription_status,
    s.start_date,
    s.next_billing_date
FROM subscriptions s
JOIN users              u ON u.user_id = s.user_id
JOIN subscription_plans p ON p.plan_id = s.plan_id
WHERE s.status IN ('ACTIVE', 'TRIALING');

CREATE OR REPLACE VIEW vw_pending_invoices AS
SELECT
    i.invoice_id,
    i.invoice_number,
    i.subscription_id,
    s.user_id,
    u.full_name,
    p.name              AS plan_name,
    i.total_amount,
    i.currency,
    i.due_date,
    CASE WHEN i.due_date < TRUNC(SYSDATE) THEN 'OVERDUE' ELSE 'OPEN' END
                        AS payment_status,
    GREATEST(TRUNC(SYSDATE) - TRUNC(i.due_date), 0)
                        AS days_overdue
FROM invoices i
JOIN subscriptions      s ON s.subscription_id = i.subscription_id
JOIN users              u ON u.user_id = s.user_id
JOIN subscription_plans p ON p.plan_id = s.plan_id
WHERE i.status = 'OPEN';


-- ============================================================================
-- PART 2 + 3 + 4: ORDS MODULE
-- ============================================================================

BEGIN
  ---------------------------------------------------------------------------
  -- PART 2: best-effort cleanup of old modules (ignore errors / deadlocks)
  ---------------------------------------------------------------------------
  FOR m IN (SELECT column_value AS name
              FROM TABLE(sys.odcivarchar2list('api', 'v1_api', 'oracle.example.hr', 'billing.v1'))) LOOP
    BEGIN
      ORDS.DELETE_MODULE(p_module_name => m.name);
    EXCEPTION WHEN OTHERS THEN NULL;  -- module absent or locked; continue
    END;
  END LOOP;

  ---------------------------------------------------------------------------
  -- PART 3: fresh module
  ---------------------------------------------------------------------------
  ORDS.DEFINE_MODULE(
      p_module_name    => 'billing.v1',
      p_base_path      => '/billing/',
      p_items_per_page => 25,
      p_status         => 'PUBLISHED',
      p_comments       => 'SaaS Billing API v1 - matched to billing-admin frontend');

  ----------------------------------------------------------------- USERS ----
  ORDS.DEFINE_TEMPLATE(p_module_name => 'billing.v1', p_pattern => 'users');

  -- GET /billing/users            (frontend: getAllUsers)
  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'users',
      p_method      => 'GET',
      p_source_type => 'json/collection',
      p_source      => q'[
        SELECT user_id, full_name, email, country, status, created_at
          FROM users
         WHERE status != 'DELETED'
         ORDER BY user_id]');

  -- POST /billing/users           (frontend: createUser -> proc_create_user)
  -- body: { name, email, phone, country, timezone }
  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'users',
      p_method      => 'POST',
      p_source_type => 'plsql/block',
      p_source      => q'[
DECLARE
  v_user_id NUMBER;
BEGIN
  proc_create_user(
      p_email     => :email,
      p_full_name => :name,
      p_phone     => :phone,
      p_country   => :country,
      p_timezone  => NVL(:timezone, 'UTC'),
      p_user_id   => v_user_id);
  HTP.P('{"userId": ' || v_user_id || '}');
EXCEPTION WHEN OTHERS THEN
  :status_code := 400;
  HTP.P('{"message": "' || REPLACE(REPLACE(SQLERRM, '"', ' '), CHR(10), ' ') || '"}');
END;]');

  ORDS.DEFINE_TEMPLATE(p_module_name => 'billing.v1', p_pattern => 'users/:id/status');

  -- PUT /billing/users/:id/status (frontend: updateUserStatus)
  -- body: { status }
  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'users/:id/status',
      p_method      => 'PUT',
      p_source_type => 'plsql/block',
      p_source      => q'[
BEGIN
  proc_update_user_status(
      p_user_id    => :id,
      p_new_status => :status);
  HTP.P('{"userId": ' || :id || ', "status": "' || :status || '"}');
EXCEPTION WHEN OTHERS THEN
  :status_code := 400;
  HTP.P('{"message": "' || REPLACE(REPLACE(SQLERRM, '"', ' '), CHR(10), ' ') || '"}');
END;]');

  --------------------------------------------------------- SUBSCRIPTIONS ----
  ORDS.DEFINE_TEMPLATE(p_module_name => 'billing.v1', p_pattern => 'subscriptions');

  -- POST /billing/subscriptions   (frontend: createSubscription)
  -- body: { userid, planid [, billingcycle] }
  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'subscriptions',
      p_method      => 'POST',
      p_source_type => 'plsql/block',
      p_source      => q'[
DECLARE
  v_sub_id NUMBER;
BEGIN
  proc_create_subscription(
      p_user_id         => :userid,
      p_plan_id         => :planid,
      p_billing_cycle   => NVL(UPPER(:billingcycle), 'MONTHLY'),
      p_subscription_id => v_sub_id);
  HTP.P('{"subscriptionId": ' || v_sub_id || '}');
EXCEPTION WHEN OTHERS THEN
  :status_code := 400;
  HTP.P('{"message": "' || REPLACE(REPLACE(SQLERRM, '"', ' '), CHR(10), ' ') || '"}');
END;]');

  ORDS.DEFINE_TEMPLATE(p_module_name => 'billing.v1', p_pattern => 'subscriptions/active');

  -- GET /billing/subscriptions/active
  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'subscriptions/active',
      p_method      => 'GET',
      p_source_type => 'json/collection',
      p_source      => 'SELECT * FROM vw_active_subscriptions ORDER BY subscription_id');

  ORDS.DEFINE_TEMPLATE(p_module_name => 'billing.v1', p_pattern => 'subscriptions/:id/cancel');

  -- POST /billing/subscriptions/:id/cancel
  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'subscriptions/:id/cancel',
      p_method      => 'POST',
      p_source_type => 'plsql/block',
      p_source      => q'[
BEGIN
  proc_cancel_subscription(
      p_subscription_id => :id,
      p_reason          => :reason,
      p_performed_by    => 'ADMIN_UI');
  HTP.P('{"subscriptionId": ' || :id || ', "status": "CANCELLED"}');
EXCEPTION WHEN OTHERS THEN
  :status_code := 400;
  HTP.P('{"message": "' || REPLACE(REPLACE(SQLERRM, '"', ' '), CHR(10), ' ') || '"}');
END;]');

  -------------------------------------------------------------- INVOICES ----
  ORDS.DEFINE_TEMPLATE(p_module_name => 'billing.v1', p_pattern => 'invoices/generate');

  -- POST /billing/invoices/generate   body: { subscriptionid }
  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'invoices/generate',
      p_method      => 'POST',
      p_source_type => 'plsql/block',
      p_source      => q'[
DECLARE
  v_invoice_id NUMBER;
BEGIN
  proc_generate_invoice(
      p_subscription_id => :subscriptionid,
      p_invoice_id      => v_invoice_id);
  HTP.P('{"invoiceId": ' || v_invoice_id || '}');
EXCEPTION WHEN OTHERS THEN
  :status_code := 400;
  HTP.P('{"message": "' || REPLACE(REPLACE(SQLERRM, '"', ' '), CHR(10), ' ') || '"}');
END;]');

  ORDS.DEFINE_TEMPLATE(p_module_name => 'billing.v1', p_pattern => 'invoices/pending');

  -- GET /billing/invoices/pending
  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'invoices/pending',
      p_method      => 'GET',
      p_source_type => 'json/collection',
      p_source      => 'SELECT * FROM vw_pending_invoices ORDER BY due_date');

  -------------------------------------------------------------- PAYMENTS ----
  ORDS.DEFINE_TEMPLATE(p_module_name => 'billing.v1', p_pattern => 'payments/process');

  -- POST /billing/payments/process    body: { invoiceid, paymentmethodid }
  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'payments/process',
      p_method      => 'POST',
      p_source_type => 'plsql/block',
      p_source      => q'[
DECLARE
  v_success CHAR(1);
BEGIN
  proc_process_payment(
      p_invoice_id        => :invoiceid,
      p_payment_method_id => :paymentmethodid,
      p_success           => v_success);
  IF v_success = 'Y' THEN
    HTP.P('{"invoiceId": ' || :invoiceid || ', "result": "SUCCESS"}');
  ELSE
    :status_code := 402;
    HTP.P('{"message": "Payment failed - gateway declined (dunning attempt recorded)"}');
  END IF;
EXCEPTION WHEN OTHERS THEN
  :status_code := 400;
  HTP.P('{"message": "' || REPLACE(REPLACE(SQLERRM, '"', ' '), CHR(10), ' ') || '"}');
END;]');

  ------------------------------------------------------- PAYMENT METHODS ----
  ORDS.DEFINE_TEMPLATE(p_module_name => 'billing.v1', p_pattern => 'payment-methods');

  -- POST /billing/payment-methods   body: { userid, cardtype, provider, lastfour }
  -- Frontend sends cardtype='Visa'; table TYPE column needs CREDIT_CARD etc.,
  -- so cardtype maps to provider and type defaults to CREDIT_CARD.
  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'payment-methods',
      p_method      => 'POST',
      p_source_type => 'plsql/block',
      p_source      => q'[
DECLARE
  v_method_id NUMBER;
  v_type      VARCHAR2(30);
BEGIN
  v_type := CASE
              WHEN UPPER(:cardtype) IN ('CREDIT_CARD','DEBIT_CARD','PAYPAL','BANK_TRANSFER','UPI','WALLET')
              THEN UPPER(:cardtype)
              ELSE 'CREDIT_CARD'
            END;
  proc_add_payment_method(
      p_user_id          => :userid,
      p_type             => v_type,
      p_provider         => NVL(:cardtype, :provider),
      p_last_four_digits => :lastfour,
      p_expiry_month     => 12,
      p_expiry_year      => EXTRACT(YEAR FROM SYSDATE) + 3,
      p_is_default       => 'Y',
      p_method_id        => v_method_id);
  HTP.P('{"paymentMethodId": ' || v_method_id || '}');
EXCEPTION WHEN OTHERS THEN
  :status_code := 400;
  HTP.P('{"message": "' || REPLACE(REPLACE(SQLERRM, '"', ' '), CHR(10), ' ') || '"}');
END;]');

  ------------------------------------------------------------- DASHBOARD ----
  ORDS.DEFINE_TEMPLATE(p_module_name => 'billing.v1', p_pattern => 'dashboard');

  -- GET /billing/dashboard
  ORDS.DEFINE_HANDLER(
      p_module_name => 'billing.v1',
      p_pattern     => 'dashboard',
      p_method      => 'GET',
      p_source_type => 'json/collection',
      p_source      => 'SELECT * FROM vw_dashboard_summary');

  ---------------------------------------------------------------------------
  -- PART 4: CORS - dev origins allowed to call this module from a browser
  ---------------------------------------------------------------------------
  BEGIN
    ORDS.SET_MODULE_ORIGINS_ALLOWED(
        p_module_name     => 'billing.v1',
        p_origins_allowed => 'http://localhost:3000,http://localhost:5500,' ||
                             'http://127.0.0.1:5500,http://localhost:8000,http://127.0.0.1:8000');
  EXCEPTION WHEN OTHERS THEN
    NULL; -- older ORDS API name; set "Origins Allowed" manually on the module page instead
  END;

  COMMIT;
END;
/
