-- ========================================================
-- Migration 026: Create Audit_Logs Table (IMMUTABLE LOG)
-- ========================================================
-- Purpose: CRITICAL - System audit trail for all events
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE audit_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    user_id INTEGER,
    entity_type TEXT NOT NULL,
    entity_id INTEGER,
    action TEXT NOT NULL,
    old_values TEXT,
    new_values TEXT,
    metadata TEXT,
    ip_address TEXT,
    user_agent TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER fk_audit_logs_user_check
    BEFORE INSERT ON audit_logs
    WHEN NEW.user_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER chk_audit_logs_entity_type_not_empty
    BEFORE INSERT ON audit_logs
    BEGIN
        SELECT RAISE(ABORT, 'Entity type cannot be empty')
        WHERE NEW.entity_type = '' OR NEW.entity_type IS NULL;
    END;

CREATE TRIGGER chk_audit_logs_action_not_empty
    BEFORE INSERT ON audit_logs
    BEGIN
        SELECT RAISE(ABORT, 'Action cannot be empty')
        WHERE NEW.action = '' OR NEW.action IS NULL;
    END;

CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_logs_action ON audit_logs(action);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at);
CREATE INDEX idx_audit_logs_user_created ON audit_logs(user_id, created_at);

COMMIT;
