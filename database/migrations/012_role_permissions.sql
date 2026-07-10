-- ========================================================
-- Migration 012: Create Role_Permissions Table (Junction)
-- ========================================================
-- Purpose: Many-to-many relationship between roles and permissions
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE role_permissions (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    role_id INTEGER NOT NULL,
    permission_id INTEGER NOT NULL,
    granted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER fk_role_permissions_role_check
    BEFORE INSERT ON role_permissions
    BEGIN
        SELECT RAISE(ABORT, 'Role does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM roles WHERE id = NEW.role_id);
    END;

CREATE TRIGGER fk_role_permissions_role_check_update
    BEFORE UPDATE ON role_permissions
    BEGIN
        SELECT RAISE(ABORT, 'Role does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM roles WHERE id = NEW.role_id);
    END;

CREATE TRIGGER fk_role_permissions_permission_check
    BEFORE INSERT ON role_permissions
    BEGIN
        SELECT RAISE(ABORT, 'Permission does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE id = NEW.permission_id);
    END;

CREATE TRIGGER fk_role_permissions_permission_check_update
    BEFORE UPDATE ON role_permissions
    BEGIN
        SELECT RAISE(ABORT, 'Permission does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE id = NEW.permission_id);
    END;

CREATE UNIQUE INDEX uq_role_permissions_role_permission ON role_permissions(role_id, permission_id);

CREATE INDEX idx_role_permissions_role_id ON role_permissions(role_id);
CREATE INDEX idx_role_permissions_permission_id ON role_permissions(permission_id);

COMMIT;
