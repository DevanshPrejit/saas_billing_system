-- ============================================================
-- SCRIPT 06: SUBSCRIPTION_HISTORY (20 records)
-- ============================================================

-- Alice (sub 1): created on Starter → upgraded to Professional
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (1, 'CREATED', NULL, 2, NULL, 'TRIALING', 'Subscription created via website signup', 'alice.morgan@gmail.com', TIMESTAMP '2025-01-15 10:22:00');
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (1, 'UPGRADED', 2, 3, 'ACTIVE', 'ACTIVE', 'Upgraded from Starter to Professional for advanced analytics', 'alice.morgan@gmail.com', TIMESTAMP '2025-02-10 14:05:00');

-- Bob (sub 2): created directly on Enterprise via sales
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (2, 'CREATED', NULL, 4, NULL, 'ACTIVE', 'Enterprise plan onboarding via sales team', 'SYSTEM', TIMESTAMP '2025-03-01 09:00:00');

-- Dev (sub 4): Starter trial → upgraded to Professional
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (4, 'CREATED', NULL, 2, NULL, 'TRIALING', 'Started with Starter trial', 'dev.patel@startupx.in', TIMESTAMP '2025-03-27 06:15:00');
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (4, 'UPGRADED', 2, 3, 'ACTIVE', 'ACTIVE', 'Upgraded to Professional after team expansion', 'dev.patel@startupx.in', TIMESTAMP '2025-04-10 08:00:00');

-- Grace (sub 7): created then went PAST_DUE
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (7, 'CREATED', NULL, 3, NULL, 'ACTIVE', 'Subscription created', 'grace.park@designstudio.kr', TIMESTAMP '2024-11-15 08:30:00');
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (7, 'RENEWED', 3, 3, 'ACTIVE', 'PAST_DUE', 'Auto-renewal failed: card declined. Dunning initiated.', 'SYSTEM', TIMESTAMP '2026-03-15 00:05:00');

-- Henry (sub 8): created then cancelled
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (8, 'CREATED', NULL, 2, NULL, 'ACTIVE', 'Subscription created', 'henry.dubois@agence.fr', TIMESTAMP '2024-08-01 11:00:00');
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (8, 'CANCELLED', 2, NULL, 'ACTIVE', 'CANCELLED', 'Cancelled: expired payment method, non-response to dunning', 'SYSTEM', TIMESTAMP '2025-02-01 09:00:00');

-- James (sub 10): large enterprise, renewed
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (10, 'CREATED', NULL, 4, NULL, 'ACTIVE', 'Enterprise account created via account manager', 'SYSTEM', TIMESTAMP '2024-07-01 15:00:00');
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (10, 'RENEWED', 4, 4, 'ACTIVE', 'ACTIVE', 'Annual contract renewed with 10% volume discount', 'SYSTEM', TIMESTAMP '2025-07-01 00:01:00');

-- Rafael (sub 16): PAST_DUE after payment failed
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (16, 'CREATED', NULL, 2, NULL, 'ACTIVE', 'Subscription created', 'rafael.costa@nexusdigital.br', TIMESTAMP '2025-07-22 14:00:00');
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (16, 'RENEWED', 2, 2, 'ACTIVE', 'PAST_DUE', 'Card declined on renewal. Dunning attempt 1.', 'SYSTEM', TIMESTAMP '2026-03-22 00:05:00');

-- Ayesha (sub 31): cancelled after 6 months
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (31, 'CREATED', NULL, 2, NULL, 'ACTIVE', 'Subscription created via web', 'ayesha.khan@techpk.pk', TIMESTAMP '2025-03-10 10:00:00');
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (31, 'CANCELLED', 2, NULL, 'ACTIVE', 'CANCELLED', 'User voluntarily cancelled: switched to competitor', 'ayesha.khan@techpk.pk', TIMESTAMP '2025-09-10 12:00:00');

-- David (sub 40): PAST_DUE with 3 dunning attempts
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (40, 'CREATED', NULL, 3, NULL, 'ACTIVE', 'Subscription created', 'david.okonkwo@lagostack.ng', TIMESTAMP '2025-05-15 09:30:00');
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (40, 'RENEWED', 3, 3, 'ACTIVE', 'PAST_DUE', 'Payment failed on 3rd dunning attempt. Account at risk.', 'SYSTEM', TIMESTAMP '2026-03-15 00:06:00');

-- Nina (sub 41): cancelled after non-payment
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (41, 'CREATED', NULL, 2, NULL, 'ACTIVE', 'Subscription created', 'nina.bergstrom@cloudswe.se', TIMESTAMP '2024-09-01 08:00:00');
INSERT INTO SUBSCRIPTION_HISTORY (subscription_id, action, old_plan_id, new_plan_id, old_status, new_status, notes, performed_by, performed_at)
VALUES (41, 'CANCELLED', 2, NULL, 'PAST_DUE', 'CANCELLED', 'Cancelled after 3 failed payment retries', 'SYSTEM', TIMESTAMP '2025-03-01 08:00:00');

COMMIT;