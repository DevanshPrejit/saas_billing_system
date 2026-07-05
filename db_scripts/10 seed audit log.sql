-- ============================================================
-- SEED DATA: AUDIT_LOG
-- In production these rows are auto-inserted by PL/SQL triggers.
-- This seed data simulates what triggers would have recorded.
-- ============================================================

-- User account creation
INSERT INTO AUDIT_LOG (table_name, record_id, action, old_values, new_values, performed_by, ip_address, performed_at)
VALUES ('USERS', '1000', 'INSERT', NULL,
    '{"user_id":1000,"email":"alice.morgan@gmail.com","status":"ACTIVE"}',
    'alice.morgan@gmail.com', '203.0.113.45', TIMESTAMP '2025-01-15 10:20:00');

INSERT INTO AUDIT_LOG (table_name, record_id, action, old_values, new_values, performed_by, ip_address, performed_at)
VALUES ('USERS', '1009', 'INSERT', NULL,
    '{"user_id":1009,"email":"james.wilson@bigenterprise.com","status":"ACTIVE"}',
    'james.wilson@bigenterprise.com', '198.51.100.12', TIMESTAMP '2024-07-01 15:45:00');

-- Subscription created
INSERT INTO AUDIT_LOG (table_name, record_id, action, old_values, new_values, performed_by, ip_address, performed_at)
VALUES ('SUBSCRIPTIONS', '1', 'INSERT', NULL,
    '{"subscription_id":1,"user_id":1000,"plan_id":2,"status":"TRIALING"}',
    'alice.morgan@gmail.com', '203.0.113.45', TIMESTAMP '2025-01-15 10:22:00');

-- Plan upgrade
INSERT INTO AUDIT_LOG (table_name, record_id, action, old_values, new_values, performed_by, ip_address, performed_at)
VALUES ('SUBSCRIPTIONS', '1', 'UPDATE',
    '{"plan_id":2,"status":"ACTIVE"}',
    '{"plan_id":3,"status":"ACTIVE","updated_at":"2025-02-10T14:05:00"}',
    'alice.morgan@gmail.com', '203.0.113.45', TIMESTAMP '2025-02-10 14:05:00');

-- Payment success
INSERT INTO AUDIT_LOG (table_name, record_id, action, old_values, new_values, performed_by, ip_address, performed_at)
VALUES ('PAYMENTS', '1', 'INSERT', NULL,
    '{"payment_id":1,"invoice_id":1,"amount":107.17,"status":"SUCCESS","gateway":"Stripe"}',
    'SYSTEM', NULL, TIMESTAMP '2026-03-15 10:35:00');

-- Payment failed (Grace)
INSERT INTO AUDIT_LOG (table_name, record_id, action, old_values, new_values, performed_by, ip_address, performed_at)
VALUES ('PAYMENTS', '5', 'INSERT', NULL,
    '{"payment_id":5,"invoice_id":6,"amount":99.00,"status":"FAILED","failure_reason":"Card declined"}',
    'SYSTEM', NULL, TIMESTAMP '2026-03-15 00:05:00');

-- Subscription status changed to PAST_DUE
INSERT INTO AUDIT_LOG (table_name, record_id, action, old_values, new_values, performed_by, ip_address, performed_at)
VALUES ('SUBSCRIPTIONS', '7', 'UPDATE',
    '{"status":"ACTIVE","dunning_attempts":0}',
    '{"status":"PAST_DUE","dunning_attempts":1,"updated_at":"2026-03-15T00:06:00"}',
    'SYSTEM', NULL, TIMESTAMP '2026-03-15 00:06:00');

-- Henry account suspended
INSERT INTO AUDIT_LOG (table_name, record_id, action, old_values, new_values, performed_by, ip_address, performed_at)
VALUES ('USERS', '1007', 'UPDATE',
    '{"status":"ACTIVE"}',
    '{"status":"SUSPENDED","updated_at":"2025-02-01T09:00:00"}',
    'SYSTEM', NULL, TIMESTAMP '2025-02-01 09:00:00');

-- Refund issued to Alice
INSERT INTO AUDIT_LOG (table_name, record_id, action, old_values, new_values, performed_by, ip_address, performed_at)
VALUES ('PAYMENTS', '8', 'UPDATE',
    '{"status":"SUCCESS","refund_amount":0}',
    '{"status":"PARTIALLY_REFUNDED","refund_amount":9.99,"refund_reason":"Service credit: outage"}',
    'SYSTEM', NULL, TIMESTAMP '2026-03-20 08:00:00');

-- Invoice voided for Henry
INSERT INTO AUDIT_LOG (table_name, record_id, action, old_values, new_values, performed_by, ip_address, performed_at)
VALUES ('INVOICES', '7', 'UPDATE',
    '{"status":"OPEN"}',
    '{"status":"VOID","updated_at":"2025-02-01T09:00:00"}',
    'SYSTEM', NULL, TIMESTAMP '2025-02-01 09:01:00');

COMMIT;