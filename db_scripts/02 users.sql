-- ============================================================
-- TABLE: USERS
-- No dependencies. Run after TAX_RATES.
-- ============================================================

CREATE SEQUENCE user_seq
    START WITH 1000
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE TABLE USERS (
    user_id         NUMBER          DEFAULT user_seq.NEXTVAL,
    email           VARCHAR2(255)   NOT NULL,
    full_name       VARCHAR2(200)   NOT NULL,
    company_name    VARCHAR2(200),
    phone           VARCHAR2(30),
    country         VARCHAR2(100),
    timezone        VARCHAR2(60)    DEFAULT 'UTC',
    status          VARCHAR2(20)    DEFAULT 'ACTIVE'
                        CHECK (status IN ('ACTIVE','SUSPENDED','DELETED','PENDING')),
    created_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at      TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,

    CONSTRAINT pk_users     PRIMARY KEY (user_id),
    CONSTRAINT uq_users_email UNIQUE (email)
);

-- Index for email lookups (login, search)
CREATE INDEX idx_users_email   ON USERS(email);
CREATE INDEX idx_users_status  ON USERS(status);
CREATE INDEX idx_users_country ON USERS(country);

COMMENT ON TABLE  USERS              IS 'Core user accounts for the SaaS platform';
COMMENT ON COLUMN USERS.status       IS 'ACTIVE | SUSPENDED | DELETED | PENDING';
COMMENT ON COLUMN USERS.timezone     IS 'IANA timezone string e.g. Asia/Kolkata';