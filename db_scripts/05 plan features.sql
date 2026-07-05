-- ============================================================
-- TABLE: PLAN_FEATURES
-- Depends on: SUBSCRIPTION_PLANS
-- ============================================================

CREATE SEQUENCE feature_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE TABLE PLAN_FEATURES (
    feature_id      NUMBER          DEFAULT feature_seq.NEXTVAL,
    plan_id         NUMBER          NOT NULL,
    feature_name    VARCHAR2(200)   NOT NULL,   -- e.g. 'Priority Support', 'SSO Login'
    feature_value   VARCHAR2(200),              -- e.g. '24/7', 'Included', 'Up to 10 users'
    is_highlighted  CHAR(1)         DEFAULT 'N' CHECK (is_highlighted IN ('Y','N')),

    CONSTRAINT pk_plan_features     PRIMARY KEY (feature_id),
    CONSTRAINT fk_pf_plan           FOREIGN KEY (plan_id)
                                        REFERENCES SUBSCRIPTION_PLANS(plan_id) ON DELETE CASCADE
);

CREATE INDEX idx_pf_plan_id ON PLAN_FEATURES(plan_id);

COMMENT ON TABLE  PLAN_FEATURES                 IS 'Feature bullet points associated with each subscription plan';
COMMENT ON COLUMN PLAN_FEATURES.is_highlighted  IS 'Y = show this feature as a key selling point in UI';
COMMENT ON COLUMN PLAN_FEATURES.feature_value   IS 'Human-readable value or limit for the feature';