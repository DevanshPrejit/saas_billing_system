-- ============================================================
-- SCRIPT 08: PAYMENTS (34 records)
-- ============================================================

-- invoice IDs: 1–8
-- subscription IDs: 1–10
-- payment_method IDs follow payment_method_seq (starts at 1)
--   Alice(1000)=1, Bob(1001)=2, Bob PayPal=3, Clara(1002)=4,
--   Dev(1003)=5,   Emma(1004)=6, Felix(1005)=7, Grace(1006)=8,
--   Henry(1007)=9, James(1009)=10

-- Payment 1: Alice - Invoice 1 - SUCCESS
INSERT INTO PAYMENTS (
    invoice_id, subscription_id, payment_method_id,
    amount, currency, status, transaction_ref, gateway, paid_at
) VALUES (
    1, 1, 1,
    107.17, 'USD', 'SUCCESS', 'ch_stripe_3Xp9mNk2vL8qR', 'Stripe',
    TIMESTAMP '2026-03-15 10:35:00'
);

-- Payment 2: Bob - Invoice 2 - SUCCESS (Enterprise yearly)
INSERT INTO PAYMENTS (
    invoice_id, subscription_id, payment_method_id,
    amount, currency, status, transaction_ref, gateway, paid_at
) VALUES (
    2, 2, 2,
    4990.00, 'USD', 'SUCCESS', 'ch_stripe_7Yq1zTm4wP2sK', 'Stripe',
    TIMESTAMP '2025-03-01 09:12:00'
);

-- Payment 3: Clara - Invoice 3 - SUCCESS
INSERT INTO PAYMENTS (
    invoice_id, subscription_id, payment_method_id,
    amount, currency, status, transaction_ref, gateway, paid_at
) VALUES (
    3, 3, 4,
    34.80, 'GBP', 'SUCCESS', 'pi_stripe_9Ar3uVn6xQ4tM', 'Stripe',
    TIMESTAMP '2026-03-01 14:20:00'
);

-- Payment 4: Dev - Invoice 4 - SUCCESS (via UPI/Razorpay)
INSERT INTO PAYMENTS (
    invoice_id, subscription_id, payment_method_id,
    amount, currency, status, transaction_ref, gateway, paid_at
) VALUES (
    4, 4, 5,
    1008.90, 'INR', 'SUCCESS', 'rzp_pay_Bv2wXo8yR5uN', 'Razorpay',
    TIMESTAMP '2025-04-10 07:55:00'
);

-- Payment 5: Grace - Invoice 6 - FAILED (first attempt, card declined)
INSERT INTO PAYMENTS (
    invoice_id, subscription_id, payment_method_id,
    amount, currency, status, transaction_ref, gateway,
    failure_reason, paid_at
) VALUES (
    6, 7, 8,
    99.00, 'USD', 'FAILED', 'ch_stripe_fail_1Cx4yWp7', 'Stripe',
    'Your card was declined. Please check your card details or contact your bank.',
    NULL
);

-- Payment 6: Grace - Invoice 6 - FAILED (second dunning attempt)
INSERT INTO PAYMENTS (
    invoice_id, subscription_id, payment_method_id,
    amount, currency, status, transaction_ref, gateway,
    failure_reason, paid_at
) VALUES (
    6, 7, 8,
    99.00, 'USD', 'FAILED', 'ch_stripe_fail_2Dx5zXq8', 'Stripe',
    'Insufficient funds.',
    NULL
);

-- Payment 7: James - Invoice 8 - SUCCESS (large enterprise)
INSERT INTO PAYMENTS (
    invoice_id, subscription_id, payment_method_id,
    amount, currency, status, transaction_ref, gateway, paid_at
) VALUES (
    8, 10, 10,
    4491.00, 'USD', 'SUCCESS', 'ch_stripe_Ew6aYr9zS0vO', 'Stripe',
    TIMESTAMP '2024-07-01 16:00:00'
);

-- Payment 8: Alice - partial refund on Invoice 1 (service credit for downtime)
INSERT INTO PAYMENTS (
    invoice_id, subscription_id, payment_method_id,
    amount, currency, status, transaction_ref, gateway,
    refund_amount, refund_reason, paid_at
) VALUES (
    1, 1, 1,
    107.17, 'USD', 'PARTIALLY_REFUNDED', 'ch_stripe_refund_Fx7bZs0aT1', 'Stripe',
    9.99, 'Service credit: 2-hour outage on 2026-03-18 affecting Professional tier',
    TIMESTAMP '2026-03-20 08:00:00'
);

-- Maps invoices to their payment attempts
-- payment_method IDs for new users start from where the
-- original 10 left off. Since original had 10 methods,
-- new methods start at 11 (Liam=11, Sofia=12, ...).

-- Invoice 9: Liam (sub 11) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (9, 11, 11, 99.00, 'USD', 'SUCCESS', 'ch_stripe_Gx8cAu1bU2wP', 'Stripe', TIMESTAMP '2026-03-01 09:05:00');

-- Invoice 10: Sofia (sub 12) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (10, 12, 12, 290.00, 'USD', 'SUCCESS', 'ch_stripe_Hy9dBv2cV3xQ', 'Stripe', TIMESTAMP '2025-05-10 11:30:00');

-- Invoice 11: Noah (sub 13) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (11, 13, 13, 4990.00, 'CAD', 'SUCCESS', 'ch_stripe_Iz0eCw3dW4yR', 'Stripe', TIMESTAMP '2024-11-01 14:00:00');

-- Invoice 12: Yuki (sub 15) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (12, 15, 15, 950.00, 'JPY', 'SUCCESS', 'ch_stripe_Ja1fDx4eX5zS', 'Stripe', TIMESTAMP '2025-02-14 10:00:00');

-- Invoice 13: Rafael (sub 16) - FAILED (PAST_DUE)
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, failure_reason, paid_at)
VALUES (13, 16, 16, 29.00, 'BRL', 'FAILED', 'ch_stripe_fail_Kb2gEy5fY6', 'Stripe', 'Insufficient funds on card.', NULL);

-- Invoice 14: Priya (sub 17) - SUCCESS via Razorpay
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (14, 17, 17, 116.82, 'INR', 'SUCCESS', 'rzp_pay_Lc3hFz6gZ7aT', 'Razorpay', TIMESTAMP '2026-03-05 08:00:00');

-- Invoice 15: Oliver (sub 18) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (15, 18, 18, 5938.10, 'EUR', 'SUCCESS', 'ch_stripe_Md4iGa7hA8bU', 'Stripe', TIMESTAMP '2025-01-01 10:00:00');

-- Invoice 16: Fatima (sub 19) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (16, 19, 19, 950.00, 'AED', 'SUCCESS', 'ch_stripe_Ne5jHb8iB9cV', 'Stripe', TIMESTAMP '2025-06-15 12:00:00');

-- Invoice 17: Chen Wei (sub 20) - SUCCESS via Alipay
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (17, 20, 20, 29.00, 'CNY', 'SUCCESS', 'ali_pay_Of6kIc9jC0dW', 'Alipay', TIMESTAMP '2026-03-20 09:30:00');

-- Invoice 18: Kwame (sub 22) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (18, 22, 22, 29.00, 'GHS', 'SUCCESS', 'ch_stripe_Pg7lJd0kD1eX', 'Stripe', TIMESTAMP '2026-03-18 11:00:00');

-- Invoice 19: Isabella (sub 23) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (19, 23, 23, 99.00, 'EUR', 'SUCCESS', 'ch_stripe_Qh8mKe1lE2fY', 'Stripe', TIMESTAMP '2026-03-01 13:00:00');

-- Invoice 20: Mei Lin (sub 25) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (20, 25, 25, 4491.00, 'SGD', 'SUCCESS', 'ch_stripe_Ri9nLf2mF3gZ', 'Stripe', TIMESTAMP '2025-03-01 08:00:00');

-- Invoice 21: Thomas (sub 26) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (21, 26, 26, 118.80, 'EUR', 'SUCCESS', 'ch_stripe_Sj0oMg3nG4hA', 'Stripe', TIMESTAMP '2026-03-25 10:00:00');

-- Invoice 22: Lucas (sub 32) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (22, 32, 32, 99.00, 'ARS', 'SUCCESS', 'ch_stripe_Tk1pNh4oH5iB', 'Stripe', TIMESTAMP '2026-03-20 14:00:00');

-- Invoice 23: Zoe (sub 33) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (23, 33, 33, 5489.00, 'AUD', 'SUCCESS', 'ch_stripe_Ul2qOi5pH6jC', 'Stripe', TIMESTAMP '2025-01-15 09:00:00');

-- Invoice 24: Arjun (sub 34) - SUCCESS via Razorpay
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (24, 34, 34, 116.82, 'INR', 'SUCCESS', 'rzp_pay_Vm3rPj6qI7kD', 'Razorpay', TIMESTAMP '2026-03-01 07:30:00');

-- Invoice 25: David (sub 40) - FAILED x3 (dunning count = 3)
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, failure_reason, paid_at)
VALUES (25, 40, 40, 99.00, 'NGN', 'FAILED', 'ch_stripe_fail_Wn4sQk7rJ8', 'Stripe', 'Card issuer declined transaction.', NULL);

INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, failure_reason, paid_at)
VALUES (25, 40, 40, 99.00, 'NGN', 'FAILED', 'ch_stripe_fail_Xo5tRl8sK9', 'Stripe', 'Do not honour.', NULL);

INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, failure_reason, paid_at)
VALUES (25, 40, 40, 99.00, 'NGN', 'FAILED', 'ch_stripe_fail_Yp6uSm9tL0', 'Stripe', 'Card expired.', NULL);

-- Invoice 26: Ravi (sub 42) - SUCCESS via UPI
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (26, 42, 42, 588.82, 'INR', 'SUCCESS', 'rzp_pay_Zq7vTn0uM1aE', 'Razorpay', TIMESTAMP '2026-03-01 06:00:00');

-- Invoice 27: Laura (sub 43) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (27, 43, 43, 99.00, 'USD', 'SUCCESS', 'ch_stripe_Ar8wUo1vN2bF', 'Stripe', TIMESTAMP '2026-03-10 15:00:00');

-- Invoice 28: Ingrid (sub 45) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (28, 45, 45, 950.00, 'NOK', 'SUCCESS', 'ch_stripe_Bs9xVp2wO3cG', 'Stripe', TIMESTAMP '2025-03-15 11:00:00');

-- Invoice 29: Chloe (sub 47) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (29, 47, 47, 118.80, 'EUR', 'SUCCESS', 'ch_stripe_Ct0yWq3xP4dH', 'Stripe', TIMESTAMP '2026-03-10 09:00:00');

-- Invoice 30: Dmitri (sub 50) - SUCCESS
INSERT INTO PAYMENTS (invoice_id, subscription_id, payment_method_id, amount, currency, status, transaction_ref, gateway, paid_at)
VALUES (30, 50, 50, 950.00, 'RUB', 'SUCCESS', 'ch_stripe_Du1zXr4yQ5eI', 'Stripe', TIMESTAMP '2025-06-01 12:00:00');

COMMIT;