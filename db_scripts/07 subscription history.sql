-- ============================================================
-- TABLE: SUBSCRIPTION_HISTORY
-- Depends on: SUBSCRIPTIONS, SUBSCRIPTION_PLANS
-- ============================================================

CREATE SEQUENCE sub_history_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE TABLE SUBSCRIPTION_HISTORY (
    history_id          NUMBER          DEFAULT sub_history_seq.NEXTVAL,
    subscription_id     NUMBER          NOT NULL,
    action              VARCHAR2(50)    NOT NULL
                            CHECK (action IN (
                                'CREATED','UPGRADED','DOWNGRADED','RENEWED',
                                'CANCELLED','PAUSED','RESUMED','EXPIRED','REACTIVATED'
                            )),
    old_plan_id         NUMBER,         -- NULL on first creation
    new_plan_id         NUMBER,
    old_status          VARCHAR2(20),
    new_status          VARCHAR2(20),
    notes               VARCHAR2(1000),
    performed_by        VARCHAR2(100),  -- user email or 'SYSTEM' for automated actions
    performed_at        TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,

    CONSTRAINT pk_sub_history           PRIMARY KEY (history_id),
    CONSTRAINT fk_sh_subscription       FOREIGN KEY (subscription_id)
                                            REFERENCES SUBSCRIPTIONS(subscription_id) ON DELETE CASCADE,
    CONSTRAINT fk_sh_old_plan           FOREIGN KEY (old_plan_id)
                                            REFERENCES SUBSCRIPTION_PLANS(plan_id),
    CONSTRAINT fk_sh_new_plan           FOREIGN KEY (new_plan_id)
                                            REFERENCES SUBSCRIPTION_PLANS(plan_id)
);

CREATE INDEX idx_sh_subscription_id ON SUBSCRIPTION_HISTORY(subscription_id);
CREATE INDEX idx_sh_action          ON SUBSCRIPTION_HISTORY(action);
CREATE INDEX idx_sh_performed_at    ON SUBSCRIPTION_HISTORY(performed_at);

COMMENT ON TABLE  SUBSCRIPTION_HISTORY              IS 'Full audit trail of all changes made to a subscription over its lifetime';
COMMENT ON COLUMN SUBSCRIPTION_HISTORY.performed_by IS 'Email of user who made the change, or SYSTEM for automated processes';