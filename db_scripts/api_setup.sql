BEGIN
  -- 1. Create the API Module
  ORDS.DEFINE_MODULE(
      p_module_name    => 'api',
      p_base_path      => '/api/',
      p_items_per_page => 25,
      p_status         => 'PUBLISHED',
      p_comments       => 'SaaS Billing System API Route'
  );

  -------------------------------------------------------------
  -- USER ENDPOINTS
  -------------------------------------------------------------
  ORDS.DEFINE_TEMPLATE(
      p_module_name    => 'api',
      p_pattern        => 'users'
  );

  -- POST /api/users (Create User)
  ORDS.DEFINE_HANDLER(
      p_module_name    => 'api',
      p_pattern        => 'users',
      p_method         => 'POST',
      p_source_type    => 'plsql/block',
      p_source         => '
DECLARE
  v_user_id NUMBER;
BEGIN
  proc_create_user(
    p_name => :name,
    p_email => :email,
    p_password_hash => :password,
    p_user_id => v_user_id
  );
  -- Return the output
  HTP.P(''{ "userId": '' || v_user_id || '' }'');
END;'
  );

  ORDS.DEFINE_TEMPLATE(
      p_module_name    => 'api',
      p_pattern        => 'users/:id/status'
  );

  -- PATCH /api/users/:id/status
  ORDS.DEFINE_HANDLER(
      p_module_name    => 'api',
      p_pattern        => 'users/:id/status',
      p_method         => 'PUT', -- Using PUT in APEX for PATCH equivalent
      p_source_type    => 'plsql/block',
      p_source         => '
BEGIN
  proc_update_user_status(
    p_user_id => :id,
    p_status => :status
  );
  HTP.P(''{ "status": "success" }'');
END;'
  );

  -------------------------------------------------------------
  -- SUBSCRIPTION ENDPOINTS
  -------------------------------------------------------------
  ORDS.DEFINE_TEMPLATE(
      p_module_name    => 'api',
      p_pattern        => 'subscriptions'
  );

  -- POST /api/subscriptions
  ORDS.DEFINE_HANDLER(
      p_module_name    => 'api',
      p_pattern        => 'subscriptions',
      p_method         => 'POST',
      p_source_type    => 'plsql/block',
      p_source         => '
DECLARE
  v_sub_id NUMBER;
BEGIN
  proc_create_subscription(
    p_user_id => :userId,
    p_plan_id => :planId,
    p_subscription_id => v_sub_id
  );
  HTP.P(''{ "subscriptionId": '' || v_sub_id || '' }'');
END;'
  );

  ORDS.DEFINE_TEMPLATE(p_module_name => 'api', p_pattern => 'subscriptions/active');
  
  -- GET /api/subscriptions/active
  ORDS.DEFINE_HANDLER(
      p_module_name    => 'api',
      p_pattern        => 'subscriptions/active',
      p_method         => 'GET',
      p_source_type    => 'json/collection',
      p_source         => 'SELECT * FROM vw_active_subscriptions'
  );

  ORDS.DEFINE_TEMPLATE(p_module_name => 'api', p_pattern => 'subscriptions/:id/cancel');

  -- POST /api/subscriptions/:id/cancel
  ORDS.DEFINE_HANDLER(
      p_module_name    => 'api',
      p_pattern        => 'subscriptions/:id/cancel',
      p_method         => 'POST',
      p_source_type    => 'plsql/block',
      p_source         => '
BEGIN
  proc_cancel_subscription(p_subscription_id => :id);
  HTP.P(''{ "status": "canceled" }'');
END;'
  );

  -------------------------------------------------------------
  -- PAYMENT METHOD ENDPOINTS
  -------------------------------------------------------------
  ORDS.DEFINE_TEMPLATE(p_module_name => 'api', p_pattern => 'payment-methods');

  -- POST /api/payment-methods
  ORDS.DEFINE_HANDLER(
      p_module_name    => 'api',
      p_pattern        => 'payment-methods',
      p_method         => 'POST',
      p_source_type    => 'plsql/block',
      p_source         => '
DECLARE
  v_pm_id NUMBER;
BEGIN
  proc_add_payment_method(
    p_user_id => :userId,
    p_card_type => :cardType,
    p_last_four => :lastFour,
    p_expiry_date => TO_DATE(:expiryDate, ''YYYY-MM''),
    p_stripe_token => :stripeToken,
    p_payment_method_id => v_pm_id
  );
  HTP.P(''{ "paymentMethodId": '' || v_pm_id || '' }'');
END;'

  );

  -------------------------------------------------------------
  -- INVOICE ENDPOINTS
  -------------------------------------------------------------
  ORDS.DEFINE_TEMPLATE(p_module_name => 'api', p_pattern => 'invoices/generate');

  -- POST /api/invoices/generate
  ORDS.DEFINE_HANDLER(
      p_module_name    => 'api',
      p_pattern        => 'invoices/generate',
      p_method         => 'POST',
      p_source_type    => 'plsql/block',
      p_source         => '
DECLARE
  v_invoice_id NUMBER;
BEGIN
  proc_generate_invoice(
    p_subscription_id => :subscriptionId,
    p_invoice_id => v_invoice_id
  );
  HTP.P(''{ "invoiceId": '' || v_invoice_id || '' }'');
END;'
  );

  ORDS.DEFINE_TEMPLATE(p_module_name => 'api', p_pattern => 'invoices/pending');

  -- GET /api/invoices/pending
  ORDS.DEFINE_HANDLER(
      p_module_name    => 'api',
      p_pattern        => 'invoices/pending',
      p_method         => 'GET',
      p_source_type    => 'json/collection',
      p_source         => 'SELECT * FROM vw_pending_invoices'
  );

  -------------------------------------------------------------
  -- PAYMENT ENDPOINTS
  -------------------------------------------------------------
  ORDS.DEFINE_TEMPLATE(p_module_name => 'api', p_pattern => 'payments/process');

  -- POST /api/payments/process
  ORDS.DEFINE_HANDLER(
      p_module_name    => 'api',
      p_pattern        => 'payments/process',
      p_method         => 'POST',
      p_source_type    => 'plsql/block',
      p_source         => '
DECLARE
  v_payment_id NUMBER;
BEGIN
  proc_process_payment(
    p_invoice_id => :invoiceId,
    p_payment_method_id => :paymentMethodId,
    p_amount => :amount,
    p_payment_id => v_payment_id
  );
  HTP.P(''{ "paymentId": '' || v_payment_id || '' }'');
END;'
  );

  -------------------------------------------------------------
  -- DASHBOARD ENDPOINTS
  -------------------------------------------------------------
  ORDS.DEFINE_TEMPLATE(p_module_name => 'api', p_pattern => 'dashboard');

  -- GET /api/dashboard
  ORDS.DEFINE_HANDLER(
      p_module_name    => 'api',
      p_pattern        => 'dashboard',
      p_method         => 'GET',
      p_source_type    => 'json/collection',
      p_source         => 'SELECT * FROM vw_dashboard_summary'
  );

  COMMIT;
END;
/
-- empty line
-- empty line
-- empty line
------------------------------------------------------------------