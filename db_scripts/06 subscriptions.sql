CREATE SEQUENCE subscription_seq
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE;

CREATE TABLE SUBSCRIPTIONS (
    subscription_id NUMBER DEFAULT subscription_seq.NEXTVAL NOT NULL,
    user_id         NUMBER NOT NULL,
    plan_id         NUMBER NOT NULL,

    billing_cycle   VARCHAR2(10) DEFAULT 'MONTHLY'
        CHECK (billing_cycle IN ('MONTHLY','YEARLY')),

    status          VARCHAR2(20) DEFAULT 'TRIALING'
        CHECK (status IN ('TRIALING','ACTIVE','PAST_DUE','CANCELLED','EXPIRED','PAUSED')),

    start_date      DATE NOT NULL,
    end_date        DATE,
    trial_end_date  DATE,
    next_billing_date DATE,

    auto_renew      CHAR(1) DEFAULT 'Y'
        CHECK (auto_renew IN ('Y','N')),

    cancelled_at        TIMESTAMP,
    cancellation_reason VARCHAR2(500),
    dunning_attempts    NUMBER DEFAULT 0,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,

    CONSTRAINT pk_subscriptions PRIMARY KEY (subscription_id),

    CONSTRAINT fk_sub_user FOREIGN KEY (user_id)
        REFERENCES USERS(user_id) ON DELETE CASCADE,

    CONSTRAINT fk_sub_plan FOREIGN KEY (plan_id)
        REFERENCES SUBSCRIPTION_PLANS(plan_id),

    CONSTRAINT chk_sub_dates CHECK (
        end_date IS NULL OR end_date >= start_date
    )
);

CREATE INDEX idx_sub_user_id   ON SUBSCRIPTIONS(user_id);
CREATE INDEX idx_sub_plan_id   ON SUBSCRIPTIONS(plan_id);
CREATE INDEX idx_sub_status    ON SUBSCRIPTIONS(status);
CREATE INDEX idx_sub_next_bill ON SUBSCRIPTIONS(next_billing_date);