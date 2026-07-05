-- ============================================================
-- TABLE: INVOICE_LINE_ITEMS
-- Depends on: INVOICES, TAX_RATES
-- ============================================================

CREATE SEQUENCE line_item_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE TABLE INVOICE_LINE_ITEMS (
    line_item_id    NUMBER          DEFAULT line_item_seq.NEXTVAL,
    invoice_id      NUMBER          NOT NULL,
    description     VARCHAR2(500)   NOT NULL,   -- e.g. 'Professional Plan - Monthly'
    item_type       VARCHAR2(30)    NOT NULL
                        CHECK (item_type IN (
                            'SUBSCRIPTION','USAGE','ADDON','DISCOUNT','CREDIT','TAX'
                        )),
    quantity        NUMBER(10,3)    DEFAULT 1   NOT NULL,
    unit_price      NUMBER(12,2)    NOT NULL,
    amount          NUMBER(12,2)    NOT NULL,   -- quantity * unit_price (after any per-line discount)
    tax_rate_id     NUMBER,                     -- NULL if line is not taxable

    CONSTRAINT pk_line_items        PRIMARY KEY (line_item_id),
    CONSTRAINT fk_li_invoice        FOREIGN KEY (invoice_id)
                                        REFERENCES INVOICES(invoice_id) ON DELETE CASCADE,
    CONSTRAINT fk_li_tax_rate       FOREIGN KEY (tax_rate_id)
                                        REFERENCES TAX_RATES(tax_rate_id)
);

CREATE INDEX idx_li_invoice_id  ON INVOICE_LINE_ITEMS(invoice_id);

COMMENT ON TABLE  INVOICE_LINE_ITEMS            IS 'Individual line items that make up an invoice';
COMMENT ON COLUMN INVOICE_LINE_ITEMS.item_type  IS 'SUBSCRIPTION | USAGE | ADDON | DISCOUNT | CREDIT | TAX';
COMMENT ON COLUMN INVOICE_LINE_ITEMS.amount     IS 'Final line amount = quantity x unit_price';