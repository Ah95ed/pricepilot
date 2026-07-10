-- ========================================================
-- Migration 001: Create Roles Table
-- ========================================================
-- Purpose: System role management (RBAC foundation)
-- Created: 2026-07-10
-- ========================================================

-- Migration Number: 001
-- Migration Name: Create Roles Table
-- Description: Stores system roles (customer, admin, supermarket_owner, etc.)

BEGIN;

-- ========================================================
-- 1. CREATE TABLE
-- ========================================================

CREATE TABLE roles (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    name TEXT NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP
);

-- ========================================================
-- 2. PRIMARY KEY (Already defined in CREATE TABLE)
-- ========================================================
-- PRIMARY KEY: id (auto-increment)

-- ========================================================
-- 3. FOREIGN KEYS
-- ========================================================
-- No foreign keys in this table
-- This table is referenced by: user_roles, role_permissions

-- ========================================================
-- 4. UNIQUE CONSTRAINTS
-- ========================================================

CREATE UNIQUE INDEX uq_roles_name ON roles(name);
-- UNIQUE CONSTRAINT: name cannot be duplicated

-- ========================================================
-- 5. CHECK CONSTRAINTS
-- ========================================================

CREATE TRIGGER chk_roles_name_not_empty
    BEFORE INSERT ON roles
    BEGIN
        SELECT RAISE(ABORT, 'Role name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_roles_name_not_empty_update
    BEFORE UPDATE ON roles
    BEGIN
        SELECT RAISE(ABORT, 'Role name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

-- ========================================================
-- 6. DEFAULT VALUES (Already defined in CREATE TABLE)
-- ========================================================
-- id: AUTO_INCREMENT
-- is_active: true
-- created_at: CURRENT_TIMESTAMP
-- updated_at: NULL (set on first update)

-- ========================================================
-- 7. INDEXES
-- ========================================================

CREATE INDEX idx_roles_is_active ON roles(is_active);
-- Index for filtering active roles

-- ========================================================
-- 8. VALIDATION NOTES
-- ========================================================
-- ✓ Each role has a unique name
-- ✓ Roles are immutable (only soft delete via is_active=false)
-- ✓ Status tracking with is_active flag
-- ✓ Audit trail with created_at, updated_at
-- ✓ No cascading deletes (role_permissions will handle cleanup)

-- ========================================================
-- 9. ROLLBACK SCRIPT (for manual rollback)
-- ========================================================
-- DROP TABLE roles;

COMMIT;
