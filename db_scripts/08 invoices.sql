-- ============================================================
-- TABLE: INVOICES
-- Depends on: SUBSCRIPTIONS
-- ============================================================

CREATE SEQUENCE invoice_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- Sequence for generating human-readable invoice numbers: INV-000001
CREATE SEQUENCE invoice_number_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE TABLE INVOICES (
    invoice_id              NUMBER          DEFAULT invoice_seq.NEXTVAL,
    subscription_id         NUMBER          NOT NULL,
    invoice_number          VARCHAR2(30)    NOT NULL,   -- e.g. INV-000001
    subtotal                NUMBER(12,2)    DEFAULT 0.00 NOT NULL,
    discount_amount         NUMBER(12,2)    DEFAULT 0.00,
    tax_amount              NUMBER(12,2)    DEFAULT 0.00,
    total_amount            NUMBER(12,2)    DEFAULT 0.00 NOT NULL,
    currency                CHAR(3)         DEFAULT 'USD' NOT NULL,  -- ISO 4217
    status                  VARCHAR2(20)    DEFAULT 'DRAFT'
                                CHECK (status IN ('DRAFT','OPEN','PAID','VOID','UNCOLLECTIBLE')),
    billing_period_start    DATE            NOT NULL,
    billing_period_end      DATE            NOT NULL,
    due_date                DATE,
    paid_at                 TIMESTAMP,
    notes                   VARCHAR2(1000),
    coupon_id               VARCHAR2(50),   -- coupon/promo code applied, if any
    generated_at            TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,

    CONSTRAINT pk_invoices              PRIMARY KEY (invoice_id),
    CONSTRAINT uq_invoice_number        UNIQUE (invoice_number),
    CONSTRAINT fk_inv_subscription      FOREIGN KEY (subscription_id)
                                            REFERENCES SUBSCRIPTIONS(subscription_id),
    CONSTRAINT chk_inv_total            CHECK (total_amount >= 0)
);

CREATE INDEX idx_inv_subscription_id    ON INVOICES(subscription_id);
CREATE INDEX idx_inv_status             ON INVOICES(status);
CREATE INDEX idx_inv_due_date           ON INVOICES(due_date);
CREATE INDEX idx_inv_generated_at       ON INVOICES(generated_at);

COMMENT ON TABLE  INVOICES                  IS 'Invoices generated for each billing period of a subscription';
COMMENT ON COLUMN INVOICES.invoice_number   IS 'Human-readable invoice number e.g. INV-000042';
COMMENT ON COLUMN INVOICES.coupon_id        IS 'Promo or coupon code applied to this invoice';
COMMENT ON COLUMN INVOICES.currency         IS 'ISO 4217 currency code e.g. USD, EUR, INR';