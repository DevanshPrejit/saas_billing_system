-- ============================================================
-- TABLE: PAYMENTS
-- Depends on: INVOICES, SUBSCRIPTIONS, PAYMENT_METHODS
-- ============================================================

CREATE SEQUENCE payment_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE TABLE PAYMENTS (
    payment_id          NUMBER          DEFAULT payment_seq.NEXTVAL,
    invoice_id          NUMBER          NOT NULL,
    subscription_id     NUMBER          NOT NULL,
    payment_method_id   NUMBER,                         -- NULL if payment method was deleted
    amount              NUMBER(12,2)    NOT NULL,
    currency            CHAR(3)         DEFAULT 'USD' NOT NULL,
    status              VARCHAR2(20)    DEFAULT 'PENDING'
                            CHECK (status IN ('PENDING','SUCCESS','FAILED','REFUNDED','PARTIALLY_REFUNDED','DISPUTED')),
    transaction_ref     VARCHAR2(200),                  -- external gateway transaction ID
    gateway             VARCHAR2(50),                   -- e.g. Stripe, Razorpay, PayPal
    failure_reason      VARCHAR2(500),
    refund_amount       NUMBER(12,2)    DEFAULT 0.00,
    refund_reason       VARCHAR2(500),
    paid_at             TIMESTAMP,
    created_at          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,

    CONSTRAINT pk_payments              PRIMARY KEY (payment_id),
    CONSTRAINT fk_pay_invoice           FOREIGN KEY (invoice_id)
                                            REFERENCES INVOICES(invoice_id),
    CONSTRAINT fk_pay_subscription      FOREIGN KEY (subscription_id)
                                            REFERENCES SUBSCRIPTIONS(subscription_id),
    CONSTRAINT fk_pay_method            FOREIGN KEY (payment_method_id)
                                            REFERENCES PAYMENT_METHODS(method_id)
);

CREATE INDEX idx_pay_invoice_id         ON PAYMENTS(invoice_id);
CREATE INDEX idx_pay_subscription_id    ON PAYMENTS(subscription_id);
CREATE INDEX idx_pay_status             ON PAYMENTS(status);
CREATE INDEX idx_pay_paid_at            ON PAYMENTS(paid_at);

COMMENT ON TABLE  PAYMENTS                  IS 'Records of all payment attempts against invoices';
COMMENT ON COLUMN PAYMENTS.transaction_ref  IS 'External reference ID from payment gateway (Stripe charge ID, etc.)';
COMMENT ON COLUMN PAYMENTS.gateway          IS 'Payment processor used e.g. Stripe, Razorpay, PayPal';
COMMENT ON COLUMN PAYMENTS.refund_amount    IS 'Amount refunded; 0 if no refund issued';