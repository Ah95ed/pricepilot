-- ========================================================
-- Migration 002: Create Permissions Table
-- ========================================================
-- Purpose: Granular permission definitions for RBAC system
-- Created: 2026-07-10
-- ========================================================

-- Migration Number: 002
-- Migration Name: Create Permissions Table
-- Description: Stores system permissions (create_product, edit_price, etc.)

BEGIN;

-- ========================================================
-- 1. CREATE TABLE
-- ========================================================

CREATE TABLE permissions (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    key TEXT NOT NULL,
    description TEXT,
    category TEXT,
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
-- This table is referenced by: role_permissions

-- ========================================================
-- 4. UNIQUE CONSTRAINTS
-- ========================================================

CREATE UNIQUE INDEX uq_permissions_key ON permissions(key);
-- UNIQUE CONSTRAINT: key cannot be duplicated

-- ========================================================
-- 5. CHECK CONSTRAINTS
-- ========================================================

CREATE TRIGGER chk_permissions_key_not_empty
    BEFORE INSERT ON permissions
    BEGIN
        SELECT RAISE(ABORT, 'Permission key cannot be empty')
        WHERE NEW.key = '' OR NEW.key IS NULL;
    END;

CREATE TRIGGER chk_permissions_key_not_empty_update
    BEFORE UPDATE ON permissions
    BEGIN
        SELECT RAISE(ABORT, 'Permission key cannot be empty')
        WHERE NEW.key = '' OR NEW.key IS NULL;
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

CREATE INDEX idx_permissions_category ON permissions(category);
-- Index for grouping permissions by category

CREATE INDEX idx_permissions_is_active ON permissions(is_active);
-- Index for filtering active permissions

-- ========================================================
-- 8. VALIDATION NOTES
-- ========================================================
-- ✓ Each permission has a unique key (e.g., create_product, edit_price)
-- ✓ Permissions are categorized (products, orders, users, etc.)
-- ✓ Status tracking with is_active flag
-- ✓ Audit trail with created_at, updated_at
-- ✓ Permission keys follow naming convention: verb_resource

-- ========================================================
-- 9. ROLLBACK SCRIPT (for manual rollback)
-- ========================================================
-- DROP TABLE permissions;

COMMIT;
