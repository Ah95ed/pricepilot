-- ========================================================
-- Migration 015: Create Carts Table
-- ========================================================
-- Purpose: User shopping carts (active, abandoned, converted)
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE carts (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    user_id INTEGER NOT NULL,
    status TEXT NOT NULL DEFAULT 'active',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP
);

CREATE TRIGGER fk_carts_user_check
    BEFORE INSERT ON carts
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER fk_carts_user_check_update
    BEFORE UPDATE ON carts
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER chk_carts_status_valid
    BEFORE INSERT ON carts
    BEGIN
        SELECT RAISE(ABORT, 'Cart status must be active, abandoned, converted, or expired')
        WHERE NEW.status NOT IN ('active', 'abandoned', 'converted', 'expired');
    END;

CREATE TRIGGER chk_carts_status_valid_update
    BEFORE UPDATE ON carts
    BEGIN
        SELECT RAISE(ABORT, 'Cart status must be active, abandoned, converted, or expired')
        WHERE NEW.status NOT IN ('active', 'abandoned', 'converted', 'expired');
    END;

CREATE INDEX idx_carts_user_id ON carts(user_id);
CREATE INDEX idx_carts_user_status ON carts(user_id, status);
CREATE INDEX idx_carts_status ON carts(status);

COMMIT;
