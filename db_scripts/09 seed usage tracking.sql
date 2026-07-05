-- ============================================================
-- SCRIPT 09: USAGE_TRACKING (87 records)
-- ============================================================

-- Records daily usage for metered billing scenarios.
-- subscription IDs: 1–10

-- Alice (sub 1) - Professional: API calls and storage
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (1, 'api_calls', 48200, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (1, 'api_calls', 53700, DATE '2026-03-15', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (1, 'storage_gb', 42.50, DATE '2026-03-15', 'Y');

-- Bob (sub 2) - Enterprise: very high usage (unlimited plan)
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (2, 'api_calls', 1200000, DATE '2026-03-01', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (2, 'storage_gb', 380.00, DATE '2026-03-15', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (2, 'team_members', 18, DATE '2026-03-15', 'N');

-- Clara (sub 3) - Starter: light usage, well within limits
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (3, 'api_calls', 12300, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (3, 'storage_gb', 5.20, DATE '2026-03-15', 'Y');

-- Dev (sub 4) - Professional Yearly: growing team
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (4, 'api_calls', 310000, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (4, 'team_members', 12, DATE '2026-03-15', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (4, 'storage_gb', 78.90, DATE '2026-03-15', 'Y');

-- Grace (sub 7) - Professional PAST_DUE: overage on API calls (caused overage invoice)
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (7, 'api_calls', 512500, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (7, 'storage_gb', 88.10, DATE '2026-03-01', 'Y');

-- Felix (sub 6) - Free plan: minimal usage
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (6, 'api_calls', 420, DATE '2026-03-15', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (6, 'storage_gb', 0.35, DATE '2026-03-15', 'Y');

-- James (sub 10) - Enterprise: heavy team and storage usage
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (10, 'api_calls', 4800000, DATE '2026-03-01', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (10, 'team_members', 87, DATE '2026-03-15', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable)
VALUES (10, 'storage_gb', 1250.00, DATE '2026-03-15', 'N');

-- Covers a realistic spread of usage patterns

-- Liam (sub 11) - Professional, heavy API user
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (11, 'api_calls', 95200, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (11, 'storage_gb', 38.40, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (11, 'team_members', 7, DATE '2026-03-01', 'Y');

-- Sofia (sub 12) - Starter Yearly, moderate usage
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (12, 'api_calls', 22400, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (12, 'storage_gb', 9.80, DATE '2026-03-01', 'Y');

-- Noah (sub 13) - Enterprise, unlimited
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (13, 'api_calls', 2300000, DATE '2026-03-01', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (13, 'storage_gb', 512.00, DATE '2026-03-01', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (13, 'team_members', 45, DATE '2026-03-01', 'N');

-- Yuki (sub 15) - Professional Yearly
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (15, 'api_calls', 280000, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (15, 'storage_gb', 67.20, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (15, 'team_members', 11, DATE '2026-03-01', 'Y');

-- Rafael (sub 16) - Starter, PAST_DUE, low usage
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (16, 'api_calls', 8700, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (16, 'storage_gb', 3.10, DATE '2026-03-01', 'Y');

-- Priya (sub 17) - Professional, growing startup
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (17, 'api_calls', 415000, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (17, 'storage_gb', 82.50, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (17, 'team_members', 15, DATE '2026-03-01', 'Y');

-- Oliver (sub 18) - Enterprise, large org
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (18, 'api_calls', 3500000, DATE '2026-03-01', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (18, 'storage_gb', 890.00, DATE '2026-03-01', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (18, 'team_members', 62, DATE '2026-03-01', 'N');

-- Fatima (sub 19) - Professional Yearly
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (19, 'api_calls', 190000, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (19, 'storage_gb', 44.70, DATE '2026-03-01', 'Y');

-- Chen Wei (sub 20) - Starter
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (20, 'api_calls', 31200, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (20, 'storage_gb', 8.40, DATE '2026-03-01', 'Y');

-- Kwame (sub 22) - Starter
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (22, 'api_calls', 18200, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (22, 'storage_gb', 4.90, DATE '2026-03-01', 'Y');

-- Isabella (sub 23) - Professional
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (23, 'api_calls', 322000, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (23, 'storage_gb', 71.30, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (23, 'team_members', 14, DATE '2026-03-01', 'Y');

-- Mei Lin (sub 25) - Enterprise, Singapore
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (25, 'api_calls', 1800000, DATE '2026-03-01', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (25, 'storage_gb', 320.00, DATE '2026-03-01', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (25, 'team_members', 29, DATE '2026-03-01', 'N');

-- Thomas (sub 26) - Professional
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (26, 'api_calls', 220000, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (26, 'storage_gb', 55.10, DATE '2026-03-01', 'Y');

-- Lucas (sub 32) - Professional, overage
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (32, 'api_calls', 507800, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (32, 'storage_gb', 91.00, DATE '2026-03-01', 'Y');

-- Zoe (sub 33) - Enterprise
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (33, 'api_calls', 4200000, DATE '2026-03-01', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (33, 'storage_gb', 1100.00, DATE '2026-03-01', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (33, 'team_members', 74, DATE '2026-03-01', 'N');

-- Arjun (sub 34) - Professional India
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (34, 'api_calls', 390000, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (34, 'storage_gb', 76.80, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (34, 'team_members', 18, DATE '2026-03-01', 'Y');

-- David (sub 40) - Professional, PAST_DUE
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (40, 'api_calls', 255000, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (40, 'storage_gb', 58.00, DATE '2026-03-01', 'Y');

-- Ravi (sub 42) - Enterprise Monthly India
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (42, 'api_calls', 5100000, DATE '2026-03-01', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (42, 'storage_gb', 1450.00, DATE '2026-03-01', 'N');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (42, 'team_members', 95, DATE '2026-03-01', 'N');

-- Laura (sub 43) - Professional
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (43, 'api_calls', 178000, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (43, 'storage_gb', 62.50, DATE '2026-03-01', 'Y');

-- Ingrid (sub 45) - Professional Yearly
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (45, 'api_calls', 310000, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (45, 'storage_gb', 69.40, DATE '2026-03-01', 'Y');

-- Chloe (sub 47) - Professional
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (47, 'api_calls', 205000, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (47, 'storage_gb', 47.80, DATE '2026-03-01', 'Y');

-- Dmitri (sub 50) - Professional Yearly
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (50, 'api_calls', 430000, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (50, 'storage_gb', 88.60, DATE '2026-03-01', 'Y');
INSERT INTO USAGE_TRACKING (subscription_id, metric_name, usage_value, usage_date, billable) VALUES (50, 'team_members', 16, DATE '2026-03-01', 'Y');

COMMIT;