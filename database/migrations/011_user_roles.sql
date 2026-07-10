-- ========================================================
-- Migration 011: Create User_Roles Table (Junction)
-- ========================================================
-- Purpose: Many-to-many relationship between users and roles
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE user_roles (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    user_id INTEGER NOT NULL,
    role_id INTEGER NOT NULL,
    assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER fk_user_roles_user_check
    BEFORE INSERT ON user_roles
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER fk_user_roles_user_check_update
    BEFORE UPDATE ON user_roles
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER fk_user_roles_role_check
    BEFORE INSERT ON user_roles
    BEGIN
        SELECT RAISE(ABORT, 'Role does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM roles WHERE id = NEW.role_id);
    END;

CREATE TRIGGER fk_user_roles_role_check_update
    BEFORE UPDATE ON user_roles
    BEGIN
        SELECT RAISE(ABORT, 'Role does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM roles WHERE id = NEW.role_id);
    END;

CREATE UNIQUE INDEX uq_user_roles_user_role ON user_roles(user_id, role_id);

CREATE INDEX idx_user_roles_user_id ON user_roles(user_id);
CREATE INDEX idx_user_roles_role_id ON user_roles(role_id);

COMMIT;
