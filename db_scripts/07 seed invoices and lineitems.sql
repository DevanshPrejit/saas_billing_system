-- ============================================================
-- SCRIPT 07: INVOICES + INVOICE_LINE_ITEMS
-- 30 Invoices | 60 Line Items
-- Tax IDs: 1=CA-US 2=NY-US 3=UK 4=India 5=Germany 6=France 7=Australia 8=Zero-rated
-- ============================================================

-- subscription_seq starts at 1 → sub IDs are 1–10
-- invoice_number_seq starts at 1

-- Invoice 1: Alice (sub 1) - Professional Monthly - PAID
INSERT INTO INVOICES (
    subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount,
    currency, status, billing_period_start, billing_period_end, due_date, paid_at, notes
) VALUES (
    1, 'INV-000001', 99.00, 0.00, 8.17, 107.17,
    'USD', 'PAID',
    DATE '2026-03-15', DATE '2026-04-14', DATE '2026-03-15',
    TIMESTAMP '2026-03-15 10:35:00', 'Professional Plan - March billing'
);

-- Invoice 2: Bob (sub 2) - Enterprise Yearly - PAID
INSERT INTO INVOICES (
    subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount,
    currency, status, billing_period_start, billing_period_end, due_date, paid_at, notes
) VALUES (
    2, 'INV-000002', 4990.00, 0.00, 0.00, 4990.00,
    'USD', 'PAID',
    DATE '2025-03-01', DATE '2026-03-01', DATE '2025-03-01',
    TIMESTAMP '2025-03-01 09:12:00', 'Enterprise Annual Plan'
);

-- Invoice 3: Clara (sub 3) - Starter Monthly - PAID
INSERT INTO INVOICES (
    subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount,
    currency, status, billing_period_start, billing_period_end, due_date, paid_at, notes
) VALUES (
    3, 'INV-000003', 29.00, 0.00, 5.80, 34.80,
    'GBP', 'PAID',
    DATE '2026-03-01', DATE '2026-03-31', DATE '2026-03-01',
    TIMESTAMP '2026-03-01 14:20:00', 'Starter Plan - March billing'
);

-- Invoice 4: Dev (sub 4) - Professional Yearly - PAID
INSERT INTO INVOICES (
    subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount,
    currency, status, billing_period_start, billing_period_end, due_date, paid_at, notes
) VALUES (
    4, 'INV-000004', 950.00, 95.00, 153.90, 1008.90,
    'INR', 'PAID',
    DATE '2025-04-10', DATE '2026-04-10', DATE '2025-04-10',
    TIMESTAMP '2025-04-10 07:55:00', '10% loyalty discount applied on annual plan'
);

-- Invoice 5: Emma (sub 5) - Starter trial → first billing OPEN (not due yet)
INSERT INTO INVOICES (
    subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount,
    currency, status, billing_period_start, billing_period_end, due_date, paid_at, notes
) VALUES (
    5, 'INV-000005', 29.00, 0.00, 5.51, 34.51,
    'EUR', 'OPEN',
    DATE '2026-04-01', DATE '2026-04-30', DATE '2026-04-01',
    NULL, 'First billing after trial period ends'
);

-- Invoice 6: Grace (sub 7) - Professional Monthly - OPEN/overdue (PAST_DUE)
INSERT INTO INVOICES (
    subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount,
    currency, status, billing_period_start, billing_period_end, due_date, paid_at, notes
) VALUES (
    7, 'INV-000006', 99.00, 0.00, 0.00, 99.00,
    'USD', 'OPEN',
    DATE '2026-03-15', DATE '2026-04-14', DATE '2026-03-15',
    NULL, 'Payment failed - card declined. Retry pending.'
);

-- Invoice 7: Henry (sub 8) - Starter - VOID (subscription cancelled)
INSERT INTO INVOICES (
    subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount,
    currency, status, billing_period_start, billing_period_end, due_date, paid_at, notes
) VALUES (
    8, 'INV-000007', 29.00, 0.00, 5.80, 34.80,
    'EUR', 'VOID',
    DATE '2025-02-01', DATE '2025-02-28', DATE '2025-02-01',
    NULL, 'Voided upon subscription cancellation'
);

-- Invoice 8: James (sub 10) - Enterprise Yearly - PAID
INSERT INTO INVOICES (
    subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount,
    currency, status, billing_period_start, billing_period_end, due_date, paid_at, notes
) VALUES (
    10, 'INV-000008', 4990.00, 499.00, 0.00, 4491.00,
    'USD', 'PAID',
    DATE '2024-07-01', DATE '2025-07-01', DATE '2024-07-01',
    TIMESTAMP '2024-07-01 16:00:00', '10% enterprise volume discount applied'
);

-- invoice_seq starts at 1 → invoice IDs are 1–8
-- tax_rate IDs: 1=CA, 2=NY, 3=UK, 4=India, 5=Germany, 6=France

-- Invoice 1 (Alice, Professional Monthly, USD)
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (1, 'Professional Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 99.00, 99.00, 1);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (1, 'CA Sales Tax (8.25%)', 'TAX', 1, 8.17, 8.17, 1);

-- Invoice 2 (Bob, Enterprise Yearly, USD - tax exempt corporate)
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (2, 'Enterprise Plan - Annual Subscription', 'SUBSCRIPTION', 1, 4990.00, 4990.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (2, 'Dedicated Onboarding & Setup (Complimentary)', 'ADDON', 1, 0.00, 0.00, NULL);

-- Invoice 3 (Clara, Starter Monthly, GBP)
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (3, 'Starter Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 29.00, 29.00, 3);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (3, 'UK VAT (20%)', 'TAX', 1, 5.80, 5.80, 3);

-- Invoice 4 (Dev, Professional Yearly, INR with discount)
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (4, 'Professional Plan - Annual Subscription', 'SUBSCRIPTION', 1, 950.00, 950.00, 4);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (4, 'Loyalty Discount (10%)', 'DISCOUNT', 1, -95.00, -95.00, NULL);

-- Invoice 5 (Emma, Starter Monthly, EUR)
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (5, 'Starter Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 29.00, 29.00, 5);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (5, 'EU VAT Germany (19%)', 'TAX', 1, 5.51, 5.51, 5);

-- Invoice 6 (Grace, Professional Monthly - overdue)
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (6, 'Professional Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 99.00, 99.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (6, 'API Overage - 12,500 extra calls @ $0.001', 'USAGE', 12500, 0.001, 12.50, NULL);

-- Invoice 7 (Henry, Starter - VOID)
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (7, 'Starter Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 29.00, 29.00, 6);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (7, 'EU VAT France (20%)', 'TAX', 1, 5.80, 5.80, 6);

-- Invoice 8 (James, Enterprise Yearly with volume discount)
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (8, 'Enterprise Plan - Annual Subscription', 'SUBSCRIPTION', 1, 4990.00, 4990.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (8, 'Volume Discount (10%)', 'DISCOUNT', 1, -499.00, -499.00, NULL);

-- Subscription IDs for new users start at 11 (subs 11–50)
-- Tax rate IDs: 1=CA-US, 2=NY-US, 3=UK, 4=India, 5=Germany,
--               6=France, 7=Australia, 8=Zero-rated

-- INV-000009: Liam (sub 11) - Professional Monthly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (11, 'INV-000009', 99.00, 0.00, 0.00, 99.00, 'USD', 'PAID', DATE '2026-03-01', DATE '2026-03-31', DATE '2026-03-01', TIMESTAMP '2026-03-01 09:05:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (9, 'Professional Plan - Monthly', 'SUBSCRIPTION', 1, 99.00, 99.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (9, 'API Calls - 95,200 used of 500,000', 'USAGE', 1, 0.00, 0.00, NULL);

-- INV-000010: Sofia (sub 12) - Starter Yearly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (12, 'INV-000010', 290.00, 0.00, 0.00, 290.00, 'USD', 'PAID', DATE '2025-05-10', DATE '2026-05-10', DATE '2025-05-10', TIMESTAMP '2025-05-10 11:30:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (10, 'Starter Plan - Annual Subscription', 'SUBSCRIPTION', 1, 290.00, 290.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (10, '2 months free on annual billing', 'DISCOUNT', 1, 0.00, 0.00, NULL);

-- INV-000011: Noah (sub 13) - Enterprise Yearly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (13, 'INV-000011', 4990.00, 0.00, 0.00, 4990.00, 'CAD', 'PAID', DATE '2024-11-01', DATE '2025-11-01', DATE '2024-11-01', TIMESTAMP '2024-11-01 14:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (11, 'Enterprise Plan - Annual Subscription', 'SUBSCRIPTION', 1, 4990.00, 4990.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (11, 'White-Glove Onboarding (Complimentary)', 'ADDON', 1, 0.00, 0.00, NULL);

-- INV-000012: Yuki (sub 15) - Professional Yearly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (15, 'INV-000012', 950.00, 0.00, 0.00, 950.00, 'JPY', 'PAID', DATE '2025-02-14', DATE '2026-02-14', DATE '2025-02-14', TIMESTAMP '2025-02-14 10:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (12, 'Professional Plan - Annual Subscription', 'SUBSCRIPTION', 1, 950.00, 950.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (12, 'Annual billing discount (2 months free)', 'DISCOUNT', 1, 0.00, 0.00, NULL);

-- INV-000013: Rafael (sub 16) - Starter Monthly - OPEN (PAST_DUE)
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (16, 'INV-000013', 29.00, 0.00, 0.00, 29.00, 'BRL', 'OPEN', DATE '2026-03-22', DATE '2026-04-21', DATE '2026-03-22', NULL);

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (13, 'Starter Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 29.00, 29.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (13, 'Late fee - payment overdue 4 days', 'ADDON', 1, 0.00, 0.00, NULL);

-- INV-000014: Priya (sub 17) - Professional Monthly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (17, 'INV-000014', 99.00, 0.00, 17.82, 116.82, 'INR', 'PAID', DATE '2026-03-05', DATE '2026-04-04', DATE '2026-03-05', TIMESTAMP '2026-03-05 08:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (14, 'Professional Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 99.00, 99.00, 4);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (14, 'India GST 18%', 'TAX', 1, 17.82, 17.82, 4);

-- INV-000015: Oliver (sub 18) - Enterprise Yearly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (18, 'INV-000015', 4990.00, 0.00, 948.10, 5938.10, 'EUR', 'PAID', DATE '2025-01-01', DATE '2026-01-01', DATE '2025-01-01', TIMESTAMP '2025-01-01 10:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (15, 'Enterprise Plan - Annual Subscription', 'SUBSCRIPTION', 1, 4990.00, 4990.00, 5);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (15, 'German VAT (19%)', 'TAX', 1, 948.10, 948.10, 5);

-- INV-000016: Fatima (sub 19) - Professional Yearly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (19, 'INV-000016', 950.00, 0.00, 0.00, 950.00, 'AED', 'PAID', DATE '2025-06-15', DATE '2026-06-15', DATE '2025-06-15', TIMESTAMP '2025-06-15 12:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (16, 'Professional Plan - Annual Subscription', 'SUBSCRIPTION', 1, 950.00, 950.00, 8);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (16, 'UAE Export - Zero Rated VAT', 'TAX', 1, 0.00, 0.00, 8);

-- INV-000017: Chen Wei (sub 20) - Starter Monthly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (20, 'INV-000017', 29.00, 0.00, 0.00, 29.00, 'CNY', 'PAID', DATE '2026-03-20', DATE '2026-04-19', DATE '2026-03-20', TIMESTAMP '2026-03-20 09:30:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (17, 'Starter Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 29.00, 29.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (17, 'Storage Used: 8.4 GB of 20 GB', 'USAGE', 1, 0.00, 0.00, NULL);

-- INV-000018: Kwame (sub 22) - Starter Monthly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (22, 'INV-000018', 29.00, 0.00, 0.00, 29.00, 'GHS', 'PAID', DATE '2026-03-18', DATE '2026-04-17', DATE '2026-03-18', TIMESTAMP '2026-03-18 11:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (18, 'Starter Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 29.00, 29.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (18, 'API Calls - 18,200 of 50,000 used', 'USAGE', 1, 0.00, 0.00, NULL);

-- INV-000019: Isabella (sub 23) - Professional Monthly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (23, 'INV-000019', 99.00, 0.00, 0.00, 99.00, 'EUR', 'PAID', DATE '2026-03-01', DATE '2026-03-31', DATE '2026-03-01', TIMESTAMP '2026-03-01 13:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (19, 'Professional Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 99.00, 99.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (19, 'Team Members: 14 of 20', 'USAGE', 1, 0.00, 0.00, NULL);

-- INV-000020: Mei Lin (sub 25) - Enterprise Yearly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (25, 'INV-000020', 4990.00, 499.00, 0.00, 4491.00, 'SGD', 'PAID', DATE '2025-03-01', DATE '2026-03-01', DATE '2025-03-01', TIMESTAMP '2025-03-01 08:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (20, 'Enterprise Plan - Annual Subscription', 'SUBSCRIPTION', 1, 4990.00, 4990.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (20, 'New Customer Discount (10%)', 'DISCOUNT', 1, -499.00, -499.00, NULL);

-- INV-000021: Thomas (sub 26) - Professional Monthly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (26, 'INV-000021', 99.00, 0.00, 19.80, 118.80, 'EUR', 'PAID', DATE '2026-03-25', DATE '2026-04-24', DATE '2026-03-25', TIMESTAMP '2026-03-25 10:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (21, 'Professional Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 99.00, 99.00, 6);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (21, 'French VAT (20%)', 'TAX', 1, 19.80, 19.80, 6);

-- INV-000022: Lucas (sub 32) - Professional Monthly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (32, 'INV-000022', 99.00, 0.00, 0.00, 99.00, 'ARS', 'PAID', DATE '2026-03-20', DATE '2026-04-19', DATE '2026-03-20', TIMESTAMP '2026-03-20 14:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (22, 'Professional Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 99.00, 99.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (22, 'API Overage: 7,800 calls over limit', 'USAGE', 7800, 0.001, 7.80, NULL);

-- INV-000023: Zoe (sub 33) - Enterprise Yearly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (33, 'INV-000023', 4990.00, 0.00, 499.00, 5489.00, 'AUD', 'PAID', DATE '2025-01-15', DATE '2026-01-15', DATE '2025-01-15', TIMESTAMP '2025-01-15 09:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (23, 'Enterprise Plan - Annual Subscription', 'SUBSCRIPTION', 1, 4990.00, 4990.00, 7);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (23, 'Australian GST (10%)', 'TAX', 1, 499.00, 499.00, 7);

-- INV-000024: Arjun (sub 34) - Professional Monthly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (34, 'INV-000024', 99.00, 0.00, 17.82, 116.82, 'INR', 'PAID', DATE '2026-03-01', DATE '2026-03-31', DATE '2026-03-01', TIMESTAMP '2026-03-01 07:30:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (24, 'Professional Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 99.00, 99.00, 4);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (24, 'India GST 18%', 'TAX', 1, 17.82, 17.82, 4);

-- INV-000025: David (sub 40) - Professional Monthly - OPEN (PAST_DUE, 3rd dunning)
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (40, 'INV-000025', 99.00, 0.00, 0.00, 99.00, 'NGN', 'OPEN', DATE '2026-03-15', DATE '2026-04-14', DATE '2026-03-15', NULL);

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (25, 'Professional Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 99.00, 99.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (25, 'Bank Transfer Pending Verification', 'SUBSCRIPTION', 1, 0.00, 0.00, NULL);

-- INV-000026: Ravi (sub 42) - Enterprise Monthly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (42, 'INV-000026', 499.00, 0.00, 89.82, 588.82, 'INR', 'PAID', DATE '2026-03-01', DATE '2026-03-31', DATE '2026-03-01', TIMESTAMP '2026-03-01 06:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (26, 'Enterprise Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 499.00, 499.00, 4);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (26, 'India GST 18%', 'TAX', 1, 89.82, 89.82, 4);

-- INV-000027: Laura (sub 43) - Professional Monthly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (43, 'INV-000027', 99.00, 0.00, 0.00, 99.00, 'USD', 'PAID', DATE '2026-03-10', DATE '2026-04-09', DATE '2026-03-10', TIMESTAMP '2026-03-10 15:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (27, 'Professional Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 99.00, 99.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (27, 'Storage: 62.5 GB of 100 GB used', 'USAGE', 1, 0.00, 0.00, NULL);

-- INV-000028: Ingrid (sub 45) - Professional Yearly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (45, 'INV-000028', 950.00, 0.00, 0.00, 950.00, 'NOK', 'PAID', DATE '2025-03-15', DATE '2026-03-15', DATE '2025-03-15', TIMESTAMP '2025-03-15 11:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (28, 'Professional Plan - Annual Subscription', 'SUBSCRIPTION', 1, 950.00, 950.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (28, 'Annual plan - 2 months free included', 'DISCOUNT', 1, 0.00, 0.00, NULL);

-- INV-000029: Chloe (sub 47) - Professional Monthly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (47, 'INV-000029', 99.00, 0.00, 19.80, 118.80, 'EUR', 'PAID', DATE '2026-03-10', DATE '2026-04-09', DATE '2026-03-10', TIMESTAMP '2026-03-10 09:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (29, 'Professional Plan - Monthly Subscription', 'SUBSCRIPTION', 1, 99.00, 99.00, 6);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (29, 'French VAT (20%)', 'TAX', 1, 19.80, 19.80, 6);

-- INV-000030: Dmitri (sub 50) - Professional Yearly - PAID
INSERT INTO INVOICES (subscription_id, invoice_number, subtotal, discount_amount, tax_amount, total_amount, currency, status, billing_period_start, billing_period_end, due_date, paid_at)
VALUES (50, 'INV-000030', 950.00, 0.00, 0.00, 950.00, 'RUB', 'PAID', DATE '2025-06-01', DATE '2026-06-01', DATE '2025-06-01', TIMESTAMP '2025-06-01 12:00:00');

INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (30, 'Professional Plan - Annual Subscription', 'SUBSCRIPTION', 1, 950.00, 950.00, NULL);
INSERT INTO INVOICE_LINE_ITEMS (invoice_id, description, item_type, quantity, unit_price, amount, tax_rate_id)
VALUES (30, 'Annual plan - 2 months free included', 'DISCOUNT', 1, 0.00, 0.00, NULL);

COMMIT;