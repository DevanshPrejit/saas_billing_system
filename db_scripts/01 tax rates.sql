-- ============================================================
-- TABLE: TAX_RATES
-- No dependencies. Run this first.
-- ============================================================

CREATE SEQUENCE tax_rate_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE TABLE TAX_RATES (
    tax_rate_id     NUMBER          DEFAULT tax_rate_seq.NEXTVAL,
    name            VARCHAR2(100)   NOT NULL,
    country         VARCHAR2(100)   NOT NULL,
    state_region    VARCHAR2(100),
    rate_percentage NUMBER(5,2)     NOT NULL,
    is_inclusive    CHAR(1)         DEFAULT 'N' CHECK (is_inclusive IN ('Y','N')),
    is_active       CHAR(1)         DEFAULT 'Y' CHECK (is_active IN ('Y','N')),
    effective_from  DATE            NOT NULL,

    CONSTRAINT pk_tax_rates PRIMARY KEY (tax_rate_id)
);

-- Index for frequent lookups by country
CREATE INDEX idx_taxrates_country ON TAX_RATES(country);

COMMENT ON TABLE  TAX_RATES                 IS 'Stores regional tax rate configurations for invoice calculations';
COMMENT ON COLUMN TAX_RATES.is_inclusive    IS 'Y = tax included in price, N = tax added on top';
COMMENT ON COLUMN TAX_RATES.effective_from  IS 'Date from which this tax rate becomes applicable';