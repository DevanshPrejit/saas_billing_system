-- ============================================================
-- TABLE: PAYMENT_METHODS
-- Depends on: USERS
-- ============================================================

CREATE SEQUENCE payment_method_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE TABLE PAYMENT_METHODS (
    method_id           NUMBER          DEFAULT payment_method_seq.NEXTVAL,
    user_id             NUMBER          NOT NULL,
    type                VARCHAR2(30)    NOT NULL
                            CHECK (type IN ('CREDIT_CARD','DEBIT_CARD','PAYPAL','BANK_TRANSFER','UPI','WALLET')),
    provider            VARCHAR2(50),                -- e.g. Visa, Mastercard, PayPal
    last_four_digits    CHAR(4),
    expiry_month        NUMBER(2)       CHECK (expiry_month BETWEEN 1 AND 12),
    expiry_year         NUMBER(4),
    is_default          CHAR(1)         DEFAULT 'N' CHECK (is_default IN ('Y','N')),
    is_active           CHAR(1)         DEFAULT 'Y' CHECK (is_active IN ('Y','N')),
    created_at          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,

    CONSTRAINT pk_payment_methods       PRIMARY KEY (method_id),
    CONSTRAINT fk_pm_user               FOREIGN KEY (user_id)
                                            REFERENCES USERS(user_id) ON DELETE CASCADE
);

-- Index for fetching all methods belonging to a user
CREATE INDEX idx_pm_user_id    ON PAYMENT_METHODS(user_id);
CREATE INDEX idx_pm_is_default ON PAYMENT_METHODS(user_id, is_default);

COMMENT ON TABLE  PAYMENT_METHODS               IS 'Stored payment methods linked to user accounts';
COMMENT ON COLUMN PAYMENT_METHODS.is_default    IS 'Y = this is the users preferred payment method';
COMMENT ON COLUMN PAYMENT_METHODS.last_four_digits IS 'Last 4 digits of card; NULL for non-card types';