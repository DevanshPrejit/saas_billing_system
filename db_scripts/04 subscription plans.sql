-- ============================================================
-- TABLE: SUBSCRIPTION_PLANS
-- No dependencies.
-- ============================================================

CREATE SEQUENCE plan_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE TABLE SUBSCRIPTION_PLANS (
    plan_id                     NUMBER          DEFAULT plan_seq.NEXTVAL,
    name                        VARCHAR2(100)   NOT NULL,
    tier                        VARCHAR2(30)    NOT NULL
                                    CHECK (tier IN ('FREE','STARTER','PROFESSIONAL','ENTERPRISE')),
    description                 VARCHAR2(500),
    price_monthly               NUMBER(10,2)    DEFAULT 0.00 NOT NULL,
    price_yearly                NUMBER(10,2)    DEFAULT 0.00 NOT NULL,
    usage_limit_api_calls       NUMBER          DEFAULT 0,   -- 0 = unlimited
    usage_limit_storage_gb      NUMBER(10,2)    DEFAULT 0,
    usage_limit_team_members    NUMBER          DEFAULT 1,
    trial_period_days           NUMBER          DEFAULT 0,
    is_active                   CHAR(1)         DEFAULT 'Y' CHECK (is_active IN ('Y','N')),
    sort_order                  NUMBER          DEFAULT 0,   -- for UI display ordering
    created_at                  TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at                  TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,

    CONSTRAINT pk_subscription_plans    PRIMARY KEY (plan_id),
    CONSTRAINT uq_plan_name             UNIQUE (name)
);

CREATE INDEX idx_plans_tier      ON SUBSCRIPTION_PLANS(tier);
CREATE INDEX idx_plans_is_active ON SUBSCRIPTION_PLANS(is_active);

COMMENT ON TABLE  SUBSCRIPTION_PLANS                    IS 'Master table of available subscription plans (e.g. Free, Pro, Enterprise)';
COMMENT ON COLUMN SUBSCRIPTION_PLANS.usage_limit_api_calls   IS '0 means unlimited API calls';
COMMENT ON COLUMN SUBSCRIPTION_PLANS.price_yearly           IS 'Annual price (usually discounted vs monthly x 12)';
COMMENT ON COLUMN SUBSCRIPTION_PLANS.sort_order             IS 'Controls display order in plan selection UI';