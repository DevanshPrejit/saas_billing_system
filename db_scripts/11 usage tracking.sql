-- ============================================================
-- TABLE: USAGE_TRACKING
-- Depends on: SUBSCRIPTIONS
-- ============================================================

CREATE SEQUENCE usage_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE TABLE USAGE_TRACKING (
    usage_id            NUMBER          DEFAULT usage_seq.NEXTVAL,
    subscription_id     NUMBER          NOT NULL,
    metric_name         VARCHAR2(100)   NOT NULL,   -- e.g. 'api_calls', 'storage_gb', 'team_members'
    usage_value         NUMBER(18,4)    NOT NULL,   -- e.g. 1500.00 (calls), 2.75 (GB)
    usage_date          DATE            NOT NULL,
    billable            CHAR(1)         DEFAULT 'Y' CHECK (billable IN ('Y','N')),
    recorded_at         TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,

    CONSTRAINT pk_usage_tracking        PRIMARY KEY (usage_id),
    CONSTRAINT fk_ut_subscription       FOREIGN KEY (subscription_id)
                                            REFERENCES SUBSCRIPTIONS(subscription_id) ON DELETE CASCADE
);

CREATE INDEX idx_ut_subscription_id ON USAGE_TRACKING(subscription_id);
CREATE INDEX idx_ut_metric_name     ON USAGE_TRACKING(metric_name);
CREATE INDEX idx_ut_usage_date      ON USAGE_TRACKING(usage_date);
-- Composite index for the most common query: usage per sub per metric per period
CREATE INDEX idx_ut_sub_metric_date ON USAGE_TRACKING(subscription_id, metric_name, usage_date);

COMMENT ON TABLE  USAGE_TRACKING                IS 'Daily usage records per subscription for metered billing';
COMMENT ON COLUMN USAGE_TRACKING.metric_name    IS 'Type of usage: api_calls | storage_gb | team_members | etc.';
COMMENT ON COLUMN USAGE_TRACKING.billable       IS 'Y = counts toward overage charges, N = free/included usage';