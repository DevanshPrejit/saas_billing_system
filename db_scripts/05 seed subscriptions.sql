-- ============================================================
-- SCRIPT 05: SUBSCRIPTIONS (50 records — IDs 1–50)
-- Plans: 1=Free, 2=Starter, 3=Professional, 4=Enterprise
-- ============================================================

-- Sub 1: Alice (1000) - Professional Monthly ACTIVE (upgraded from Starter)
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, trial_end_date, next_billing_date, auto_renew)
VALUES (1000, 3, 'MONTHLY', 'ACTIVE', DATE '2025-01-15', DATE '2025-01-29', DATE '2026-04-15', 'Y');
-- Sub 2: Bob (1001) - Enterprise Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1001, 4, 'YEARLY', 'ACTIVE', DATE '2025-03-01', DATE '2026-03-01', DATE '2026-03-01', 'Y');
-- Sub 3: Clara (1002) - Starter Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, trial_end_date, next_billing_date, auto_renew)
VALUES (1002, 2, 'MONTHLY', 'ACTIVE', DATE '2025-06-01', DATE '2025-06-15', DATE '2026-04-01', 'Y');
-- Sub 4: Dev (1003) - Professional Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1003, 3, 'YEARLY', 'ACTIVE', DATE '2025-04-10', DATE '2026-04-10', DATE '2026-04-10', 'Y');
-- Sub 5: Emma (1004) - Starter Monthly TRIALING
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, trial_end_date, next_billing_date, auto_renew)
VALUES (1004, 2, 'MONTHLY', 'TRIALING', DATE '2026-03-18', DATE '2026-04-01', DATE '2026-04-01', 'Y');
-- Sub 6: Felix (1005) - Free ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1005, 1, 'MONTHLY', 'ACTIVE', DATE '2025-09-01', NULL, 'N');
-- Sub 7: Grace (1006) - Professional Monthly PAST_DUE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew, dunning_attempts)
VALUES (1006, 3, 'MONTHLY', 'PAST_DUE', DATE '2024-11-15', DATE '2026-03-15', 'Y', 2);
-- Sub 8: Henry (1007) - Starter Monthly CANCELLED
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew, cancelled_at, cancellation_reason)
VALUES (1007, 2, 'MONTHLY', 'CANCELLED', DATE '2024-08-01', DATE '2025-02-01', NULL, 'N', TIMESTAMP '2025-02-01 09:00:00', 'Payment method expired - failed to update');
-- Sub 9: Isla (1008) - Starter Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1008, 2, 'MONTHLY', 'ACTIVE', DATE '2025-10-05', DATE '2026-04-05', 'Y');
-- Sub 10: James (1009) - Enterprise Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1009, 4, 'YEARLY', 'ACTIVE', DATE '2024-07-01', DATE '2025-07-01', DATE '2026-07-01', 'Y');
-- Sub 11: Liam (1010) - Professional Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1010, 3, 'MONTHLY', 'ACTIVE', DATE '2025-08-01', DATE '2026-04-01', 'Y');
-- Sub 12: Sofia (1011) - Starter Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1011, 2, 'YEARLY', 'ACTIVE', DATE '2025-05-10', DATE '2026-05-10', DATE '2026-05-10', 'Y');
-- Sub 13: Noah (1012) - Enterprise Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1012, 4, 'YEARLY', 'ACTIVE', DATE '2024-11-01', DATE '2025-11-01', DATE '2026-11-01', 'Y');
-- Sub 14: Amara (1013) - Free ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1013, 1, 'MONTHLY', 'ACTIVE', DATE '2025-12-01', NULL, 'N');
-- Sub 15: Yuki (1014) - Professional Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1014, 3, 'YEARLY', 'ACTIVE', DATE '2025-02-14', DATE '2026-02-14', DATE '2027-02-14', 'Y');
-- Sub 16: Rafael (1015) - Starter Monthly PAST_DUE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew, dunning_attempts)
VALUES (1015, 2, 'MONTHLY', 'PAST_DUE', DATE '2025-07-22', DATE '2026-03-22', 'Y', 1);
-- Sub 17: Priya (1016) - Professional Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1016, 3, 'MONTHLY', 'ACTIVE', DATE '2025-09-05', DATE '2026-04-05', 'Y');
-- Sub 18: Oliver (1017) - Enterprise Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1017, 4, 'YEARLY', 'ACTIVE', DATE '2025-01-01', DATE '2026-01-01', DATE '2027-01-01', 'Y');
-- Sub 19: Fatima (1018) - Professional Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1018, 3, 'YEARLY', 'ACTIVE', DATE '2025-06-15', DATE '2026-06-15', DATE '2026-06-15', 'Y');
-- Sub 20: Chen Wei (1019) - Starter Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1019, 2, 'MONTHLY', 'ACTIVE', DATE '2025-10-20', DATE '2026-04-20', 'Y');
-- Sub 21: Anya (1020) - Free ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1020, 1, 'MONTHLY', 'ACTIVE', DATE '2026-01-10', NULL, 'N');
-- Sub 22: Kwame (1021) - Starter Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1021, 2, 'MONTHLY', 'ACTIVE', DATE '2025-11-18', DATE '2026-04-18', 'Y');
-- Sub 23: Isabella (1022) - Professional Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1022, 3, 'MONTHLY', 'ACTIVE', DATE '2025-04-01', DATE '2026-04-01', 'Y');
-- Sub 24: Ethan (1023) - Starter Monthly TRIALING
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, trial_end_date, next_billing_date, auto_renew)
VALUES (1023, 2, 'MONTHLY', 'TRIALING', DATE '2026-03-20', DATE '2026-04-03', DATE '2026-04-03', 'Y');
-- Sub 25: Mei Lin (1024) - Enterprise Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1024, 4, 'YEARLY', 'ACTIVE', DATE '2025-03-01', DATE '2026-03-01', DATE '2027-03-01', 'Y');
-- Sub 26: Thomas (1025) - Professional Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1025, 3, 'MONTHLY', 'ACTIVE', DATE '2025-08-25', DATE '2026-04-25', 'Y');
-- Sub 27: Sara (1026) - Starter Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1026, 2, 'YEARLY', 'ACTIVE', DATE '2025-07-01', DATE '2026-07-01', DATE '2026-07-01', 'Y');
-- Sub 28: Carlos (1027) - Free ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1027, 1, 'MONTHLY', 'ACTIVE', DATE '2026-02-01', NULL, 'N');
-- Sub 29: Nadia (1028) - Starter Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1028, 2, 'MONTHLY', 'ACTIVE', DATE '2025-12-12', DATE '2026-04-12', 'Y');
-- Sub 30: Jack (1029) - Professional Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1029, 3, 'YEARLY', 'ACTIVE', DATE '2025-05-01', DATE '2026-05-01', DATE '2026-05-01', 'Y');
-- Sub 31: Ayesha (1030) - Starter Monthly CANCELLED
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew, cancelled_at, cancellation_reason)
VALUES (1030, 2, 'MONTHLY', 'CANCELLED', DATE '2025-03-10', DATE '2025-09-10', NULL, 'N', TIMESTAMP '2025-09-10 12:00:00', 'Switched to a competitor platform');
-- Sub 32: Lucas (1031) - Professional Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1031, 3, 'MONTHLY', 'ACTIVE', DATE '2025-06-20', DATE '2026-04-20', 'Y');
-- Sub 33: Zoe (1032) - Enterprise Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1032, 4, 'YEARLY', 'ACTIVE', DATE '2025-01-15', DATE '2026-01-15', DATE '2027-01-15', 'Y');
-- Sub 34: Arjun (1033) - Professional Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1033, 3, 'MONTHLY', 'ACTIVE', DATE '2025-09-01', DATE '2026-04-01', 'Y');
-- Sub 35: Elena (1034) - Starter Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1034, 2, 'MONTHLY', 'ACTIVE', DATE '2025-10-01', DATE '2026-04-01', 'Y');
-- Sub 36: Kevin (1035) - Free ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1035, 1, 'MONTHLY', 'ACTIVE', DATE '2026-01-05', NULL, 'N');
-- Sub 37: Hana (1036) - Professional Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1036, 3, 'YEARLY', 'ACTIVE', DATE '2025-04-10', DATE '2026-04-10', DATE '2026-04-10', 'Y');
-- Sub 38: Miguel (1037) - Starter Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1037, 2, 'MONTHLY', 'ACTIVE', DATE '2025-11-01', DATE '2026-04-01', 'Y');
-- Sub 39: Anna (1038) - Starter Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1038, 2, 'YEARLY', 'ACTIVE', DATE '2025-08-01', DATE '2026-08-01', DATE '2026-08-01', 'Y');
-- Sub 40: David (1039) - Professional Monthly PAST_DUE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew, dunning_attempts)
VALUES (1039, 3, 'MONTHLY', 'PAST_DUE', DATE '2025-05-15', DATE '2026-03-15', 'Y', 3);
-- Sub 41: Nina (1040) - Starter Monthly CANCELLED
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, auto_renew, cancelled_at, cancellation_reason)
VALUES (1040, 2, 'MONTHLY', 'CANCELLED', DATE '2024-09-01', DATE '2025-03-01', 'N', TIMESTAMP '2025-03-01 08:00:00', 'Non-payment after 3 dunning attempts');
-- Sub 42: Ravi (1041) - Enterprise Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1041, 4, 'MONTHLY', 'ACTIVE', DATE '2025-02-01', DATE '2026-04-01', 'Y');
-- Sub 43: Laura (1042) - Professional Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1042, 3, 'MONTHLY', 'ACTIVE', DATE '2025-07-10', DATE '2026-04-10', 'Y');
-- Sub 44: Pablo (1043) - Starter Monthly TRIALING
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, trial_end_date, next_billing_date, auto_renew)
VALUES (1043, 2, 'MONTHLY', 'TRIALING', DATE '2026-03-22', DATE '2026-04-05', DATE '2026-04-05', 'Y');
-- Sub 45: Ingrid (1044) - Professional Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1044, 3, 'YEARLY', 'ACTIVE', DATE '2025-03-15', DATE '2026-03-15', DATE '2026-03-15', 'Y');
-- Sub 46: Mo (1045) - Starter Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1045, 2, 'MONTHLY', 'ACTIVE', DATE '2025-12-01', DATE '2026-04-01', 'Y');
-- Sub 47: Chloe (1046) - Professional Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1046, 3, 'MONTHLY', 'ACTIVE', DATE '2025-10-10', DATE '2026-04-10', 'Y');
-- Sub 48: Samuel (1047) - Free ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1047, 1, 'MONTHLY', 'ACTIVE', DATE '2026-02-15', NULL, 'N');
-- Sub 49: Victoria (1048) - Starter Monthly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, next_billing_date, auto_renew)
VALUES (1048, 2, 'MONTHLY', 'ACTIVE', DATE '2025-11-25', DATE '2026-04-25', 'Y');
-- Sub 50: Dmitri (1049) - Professional Yearly ACTIVE
INSERT INTO SUBSCRIPTIONS (user_id, plan_id, billing_cycle, status, start_date, end_date, next_billing_date, auto_renew)
VALUES (1049, 3, 'YEARLY', 'ACTIVE', DATE '2025-06-01', DATE '2026-06-01', DATE '2026-06-01', 'Y');

COMMIT;