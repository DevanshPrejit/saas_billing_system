-- ============================================================
-- SCRIPT 01: TAX_RATES (8 records)
-- ============================================================

INSERT INTO TAX_RATES (name, country, state_region, rate_percentage, is_inclusive, is_active, effective_from)
VALUES ('US Sales Tax - California', 'United States', 'California', 8.25, 'N', 'Y', DATE '2020-01-01');

INSERT INTO TAX_RATES (name, country, state_region, rate_percentage, is_inclusive, is_active, effective_from)
VALUES ('US Sales Tax - New York', 'United States', 'New York', 8.00, 'N', 'Y', DATE '2020-01-01');

INSERT INTO TAX_RATES (name, country, state_region, rate_percentage, is_inclusive, is_active, effective_from)
VALUES ('UK VAT Standard', 'United Kingdom', NULL, 20.00, 'N', 'Y', DATE '2011-01-04');

INSERT INTO TAX_RATES (name, country, state_region, rate_percentage, is_inclusive, is_active, effective_from)
VALUES ('India GST - 18%', 'India', NULL, 18.00, 'N', 'Y', DATE '2017-07-01');

INSERT INTO TAX_RATES (name, country, state_region, rate_percentage, is_inclusive, is_active, effective_from)
VALUES ('EU VAT - Germany', 'Germany', NULL, 19.00, 'N', 'Y', DATE '2007-01-01');

INSERT INTO TAX_RATES (name, country, state_region, rate_percentage, is_inclusive, is_active, effective_from)
VALUES ('EU VAT - France', 'France', NULL, 20.00, 'N', 'Y', DATE '2014-01-01');

INSERT INTO TAX_RATES (name, country, state_region, rate_percentage, is_inclusive, is_active, effective_from)
VALUES ('Australia GST', 'Australia', NULL, 10.00, 'N', 'Y', DATE '2000-07-01');

INSERT INTO TAX_RATES (name, country, state_region, rate_percentage, is_inclusive, is_active, effective_from)
VALUES ('Zero Rated - Export', 'Global', NULL, 0.00, 'N', 'Y', DATE '2020-01-01');

COMMIT;