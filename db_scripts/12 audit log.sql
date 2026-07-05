-- ============================================================
-- TABLE: AUDIT_LOG
-- No foreign key dependencies (generic log table).
-- Run last.
-- ============================================================

CREATE SEQUENCE audit_log_seq
    START WITH 1
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

CREATE TABLE AUDIT_LOG (
    log_id          NUMBER          DEFAULT audit_log_seq.NEXTVAL,
    table_name      VARCHAR2(100)   NOT NULL,   -- name of the table that was changed
    record_id       VARCHAR2(100)   NOT NULL,   -- PK value of the affected row (stored as string)
    action          VARCHAR2(10)    NOT NULL
                        CHECK (action IN ('INSERT','UPDATE','DELETE')),
    old_values      CLOB,                       -- JSON snapshot of row before change
    new_values      CLOB,                       -- JSON snapshot of row after change
    performed_by    VARCHAR2(200),              -- user email or 'SYSTEM'
    ip_address      VARCHAR2(45),               -- IPv4 or IPv6
    performed_at    TIMESTAMP       DEFAULT CURRENT_TIMESTAMP NOT NULL,

    CONSTRAINT pk_audit_log PRIMARY KEY (log_id)
);

-- Partitioning-friendly index: most audit queries filter by table + date
CREATE INDEX idx_audit_table_name   ON AUDIT_LOG(table_name);
CREATE INDEX idx_audit_performed_at ON AUDIT_LOG(performed_at);
CREATE INDEX idx_audit_performed_by ON AUDIT_LOG(performed_by);

COMMENT ON TABLE  AUDIT_LOG             IS 'System-wide audit trail populated by PL/SQL triggers on sensitive tables';
COMMENT ON COLUMN AUDIT_LOG.old_values  IS 'JSON representation of the row before the DML operation';
COMMENT ON COLUMN AUDIT_LOG.new_values  IS 'JSON representation of the row after the DML operation';
COMMENT ON COLUMN AUDIT_LOG.record_id   IS 'Primary key of the affected row stored as VARCHAR for flexibility';