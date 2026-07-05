-- ============================================================
-- SCRIPT 04: SUBSCRIPTION_PLANS + PLAN_FEATURES
-- Plans: 1=Free, 2=Starter, 3=Professional, 4=Enterprise
-- ============================================================

INSERT INTO SUBSCRIPTION_PLANS (name, tier, description, price_monthly, price_yearly, usage_limit_api_calls, usage_limit_storage_gb, usage_limit_team_members, trial_period_days, is_active, sort_order)
VALUES ('Free', 'FREE', 'Get started at no cost. Perfect for hobbyists and solo developers exploring the platform.', 0.00, 0.00, 1000, 1, 1, 0, 'Y', 1);

INSERT INTO SUBSCRIPTION_PLANS (name, tier, description, price_monthly, price_yearly, usage_limit_api_calls, usage_limit_storage_gb, usage_limit_team_members, trial_period_days, is_active, sort_order)
VALUES ('Starter', 'STARTER', 'For small teams and early-stage startups that need more power without enterprise cost.', 29.00, 290.00, 50000, 20, 5, 14, 'Y', 2);

INSERT INTO SUBSCRIPTION_PLANS (name, tier, description, price_monthly, price_yearly, usage_limit_api_calls, usage_limit_storage_gb, usage_limit_team_members, trial_period_days, is_active, sort_order)
VALUES ('Professional', 'PROFESSIONAL', 'For growing businesses that need advanced features, higher limits, and priority support.', 99.00, 950.00, 500000, 100, 20, 14, 'Y', 3);

INSERT INTO SUBSCRIPTION_PLANS (name, tier, description, price_monthly, price_yearly, usage_limit_api_calls, usage_limit_storage_gb, usage_limit_team_members, trial_period_days, is_active, sort_order)
VALUES ('Enterprise', 'ENTERPRISE', 'Unlimited scale with dedicated infrastructure, SLA guarantees, and a dedicated account manager.', 499.00, 4990.00, 0, 0, 0, 30, 'Y', 4);

COMMIT;

-- Free Plan
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (1, 'API Calls per Month', '1,000', 'N');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (1, 'Storage', '1 GB', 'N');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (1, 'Team Members', '1 (Solo only)', 'N');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (1, 'Community Support', 'Included', 'N');

-- Starter Plan
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (2, 'API Calls per Month', '50,000', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (2, 'Storage', '20 GB', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (2, 'Team Members', 'Up to 5', 'N');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (2, 'Email Support', '48-hour response', 'N');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (2, 'Free Trial', '14 Days', 'Y');

-- Professional Plan
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (3, 'API Calls per Month', '500,000', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (3, 'Storage', '100 GB', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (3, 'Team Members', 'Up to 20', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (3, 'Priority Support', '24-hour response', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (3, 'Advanced Analytics', 'Included', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (3, 'Custom Integrations', 'Included', 'N');

-- Enterprise Plan
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (4, 'API Calls per Month', 'Unlimited', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (4, 'Storage', 'Unlimited', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (4, 'Team Members', 'Unlimited', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (4, 'Dedicated Account Manager', 'Included', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (4, '99.99% SLA Uptime Guarantee', 'Included', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (4, 'SSO & SAML Support', 'Included', 'Y');
INSERT INTO PLAN_FEATURES (plan_id, feature_name, feature_value, is_highlighted) VALUES (4, 'Custom Contracts & Invoicing', 'Included', 'N');

COMMIT;