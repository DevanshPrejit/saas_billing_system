-- ============================================================
-- SCRIPT 03: PAYMENT_METHODS (52 records)
-- user_seq starts at 1000, so first user = 1000
-- ============================================================

-- Alice (1000)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1000, 'CREDIT_CARD', 'Visa', '4242', 12, 2027, 'Y', 'Y');
-- Bob (1001) - card + PayPal
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1001, 'CREDIT_CARD', 'Mastercard', '5555', 8, 2026, 'Y', 'Y');
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1001, 'PAYPAL', 'PayPal', NULL, NULL, NULL, 'N', 'Y');
-- Clara (1002)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1002, 'DEBIT_CARD', 'Visa', '1234', 3, 2028, 'Y', 'Y');
-- Dev (1003)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1003, 'UPI', 'PhonePe', NULL, NULL, NULL, 'Y', 'Y');
-- Emma (1004)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1004, 'CREDIT_CARD', 'Mastercard', '9876', 6, 2026, 'Y', 'Y');
-- Felix (1005)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1005, 'BANK_TRANSFER', 'GTBank', NULL, NULL, NULL, 'Y', 'Y');
-- Grace (1006)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1006, 'CREDIT_CARD', 'Visa', '3737', 11, 2025, 'Y', 'Y');
-- Henry (1007) - expired/inactive
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1007, 'CREDIT_CARD', 'Visa', '0000', 1, 2024, 'Y', 'N');
-- Isla (1008) - no payment method (free/new user, no billing yet)
-- James (1009)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1009, 'CREDIT_CARD', 'American Express', '3782', 9, 2029, 'Y', 'Y');
-- Liam (1010)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1010, 'CREDIT_CARD', 'Visa', '4111', 5, 2027, 'Y', 'Y');
-- Sofia (1011)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1011, 'CREDIT_CARD', 'Mastercard', '5100', 9, 2026, 'Y', 'Y');
-- Noah (1012)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1012, 'CREDIT_CARD', 'Visa', '4012', 11, 2028, 'Y', 'Y');
-- Amara (1013)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1013, 'BANK_TRANSFER', 'Ecobank', NULL, NULL, NULL, 'Y', 'Y');
-- Yuki (1014)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1014, 'CREDIT_CARD', 'JCB', '3566', 7, 2027, 'Y', 'Y');
-- Rafael (1015)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1015, 'CREDIT_CARD', 'Mastercard', '5410', 2, 2026, 'Y', 'Y');
-- Priya (1016)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1016, 'UPI', 'GPay', NULL, NULL, NULL, 'Y', 'Y');
-- Oliver (1017)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1017, 'CREDIT_CARD', 'Visa', '4532', 4, 2029, 'Y', 'Y');
-- Fatima (1018)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1018, 'CREDIT_CARD', 'American Express', '3714', 10, 2027, 'Y', 'Y');
-- Chen Wei (1019)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1019, 'WALLET', 'Alipay', NULL, NULL, NULL, 'Y', 'Y');
-- Anya (1020)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1020, 'CREDIT_CARD', 'Mastercard', '5204', 6, 2027, 'Y', 'Y');
-- Kwame (1021)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1021, 'BANK_TRANSFER', 'Stanbic Bank', NULL, NULL, NULL, 'Y', 'Y');
-- Isabella (1022)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1022, 'CREDIT_CARD', 'Visa', '4916', 1, 2028, 'Y', 'Y');
-- Ethan (1023)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1023, 'PAYPAL', 'PayPal', NULL, NULL, NULL, 'Y', 'Y');
-- Mei Lin (1024)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1024, 'CREDIT_CARD', 'Visa', '4485', 3, 2027, 'Y', 'Y');
-- Thomas (1025)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1025, 'CREDIT_CARD', 'Mastercard', '5301', 8, 2026, 'Y', 'Y');
-- Sara (1026)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1026, 'DEBIT_CARD', 'Visa', '4917', 12, 2027, 'Y', 'Y');
-- Carlos (1027)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1027, 'CREDIT_CARD', 'Visa', '4024', 5, 2028, 'Y', 'Y');
-- Nadia (1028)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1028, 'BANK_TRANSFER', 'CIB Egypt', NULL, NULL, NULL, 'Y', 'Y');
-- Jack (1029)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1029, 'CREDIT_CARD', 'Mastercard', '5454', 9, 2027, 'Y', 'Y');
-- Ayesha (1030)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1030, 'CREDIT_CARD', 'Visa', '4276', 7, 2026, 'Y', 'Y');
-- Lucas (1031)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1031, 'CREDIT_CARD', 'Mastercard', '5167', 11, 2028, 'Y', 'Y');
-- Zoe (1032)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1032, 'CREDIT_CARD', 'Visa', '4539', 4, 2027, 'Y', 'Y');
-- Arjun (1033) - UPI default + Visa backup
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1033, 'UPI', 'Paytm', NULL, NULL, NULL, 'Y', 'Y');
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1033, 'CREDIT_CARD', 'Visa', '4716', 6, 2029, 'N', 'Y');
-- Elena (1034)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1034, 'CREDIT_CARD', 'Mastercard', '5278', 2, 2027, 'Y', 'Y');
-- Kevin (1035)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1035, 'WALLET', 'MTN MoMo', NULL, NULL, NULL, 'Y', 'Y');
-- Hana (1036)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1036, 'CREDIT_CARD', 'Visa', '4929', 10, 2028, 'Y', 'Y');
-- Miguel (1037)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1037, 'DEBIT_CARD', 'Mastercard', '5234', 3, 2026, 'Y', 'Y');
-- Anna (1038)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1038, 'CREDIT_CARD', 'Visa', '4111', 8, 2027, 'Y', 'Y');
-- David (1039)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1039, 'BANK_TRANSFER', 'Zenith Bank', NULL, NULL, NULL, 'Y', 'Y');
-- Nina (1040) - expired/inactive
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1040, 'CREDIT_CARD', 'Visa', '4000', 1, 2025, 'Y', 'N');
-- Ravi (1041)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1041, 'UPI', 'BHIM', NULL, NULL, NULL, 'Y', 'Y');
-- Laura (1042)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1042, 'CREDIT_CARD', 'American Express', '3782', 5, 2028, 'Y', 'Y');
-- Pablo (1043)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1043, 'CREDIT_CARD', 'Visa', '4388', 7, 2027, 'Y', 'Y');
-- Ingrid (1044)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1044, 'DEBIT_CARD', 'Mastercard', '5490', 12, 2026, 'Y', 'Y');
-- Mo (1045)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1045, 'CREDIT_CARD', 'Mastercard', '5362', 9, 2029, 'Y', 'Y');
-- Chloe (1046)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1046, 'CREDIT_CARD', 'Visa', '4563', 4, 2027, 'Y', 'Y');
-- Samuel (1047)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1047, 'WALLET', 'M-Pesa', NULL, NULL, NULL, 'Y', 'Y');
-- Victoria (1048)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1048, 'CREDIT_CARD', 'Visa', '4147', 6, 2028, 'Y', 'Y');
-- Dmitri (1049)
INSERT INTO PAYMENT_METHODS (user_id, type, provider, last_four_digits, expiry_month, expiry_year, is_default, is_active)
VALUES (1049, 'CREDIT_CARD', 'Mastercard', '5188', 11, 2027, 'Y', 'Y');

COMMIT;