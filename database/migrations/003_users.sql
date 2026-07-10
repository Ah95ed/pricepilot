-- ========================================================
-- Migration 003: Create Users Table
-- ========================================================
-- Purpose: Central user store with authentication data
-- Created: 2026-07-10
-- ========================================================

-- Migration Number: 003
-- Migration Name: Create Users Table
-- Description: Stores user account information, authentication, and status

BEGIN;

-- ========================================================
-- 1. CREATE TABLE
-- ========================================================

CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    email TEXT NOT NULL,
    phone TEXT,
    first_name TEXT,
    last_name TEXT,
    password_hash TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    is_verified BOOLEAN NOT NULL DEFAULT false,
    verification_token TEXT,
    last_login_at TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP
);

-- ========================================================
-- 2. PRIMARY KEY (Already defined in CREATE TABLE)
-- ========================================================
-- PRIMARY KEY: id (auto-increment)

-- ========================================================
-- 3. FOREIGN KEYS
-- ========================================================
-- No outgoing foreign keys
-- This table is referenced by: user_roles, carts, orders, subscriptions, favorites

-- ========================================================
-- 4. UNIQUE CONSTRAINTS
-- ========================================================

CREATE UNIQUE INDEX uq_users_email ON users(email);
-- UNIQUE CONSTRAINT: email must be unique (login identifier)

-- ========================================================
-- 5. CHECK CONSTRAINTS
-- ========================================================

CREATE TRIGGER chk_users_email_not_empty
    BEFORE INSERT ON users
    BEGIN
        SELECT RAISE(ABORT, 'Email cannot be empty')
        WHERE NEW.email = '' OR NEW.email IS NULL;
    END;

CREATE TRIGGER chk_users_email_not_empty_update
    BEFORE UPDATE ON users
    BEGIN
        SELECT RAISE(ABORT, 'Email cannot be empty')
        WHERE NEW.email = '' OR NEW.email IS NULL;
    END;

CREATE TRIGGER chk_users_password_hash_not_empty
    BEFORE INSERT ON users
    BEGIN
        SELECT RAISE(ABORT, 'Password hash cannot be empty')
        WHERE NEW.password_hash = '' OR NEW.password_hash IS NULL;
    END;

Create TRIGGER chk_users_password_hash_not_empty_update
    BEFORE UPDATE ON users
    BEGIN
        SELECT RAISE(ABORT, 'Password hash cannot be empty')
        WHERE NEW.password_hash = '' OR NEW.password_hash IS NULL;
    END;

-- ========================================================
-- 6. DEFAULT VALUES (Already defined in CREATE TABLE)
-- ========================================================
-- id: AUTO_INCREMENT
-- is_active: true (user starts as active)
-- is_verified: false (email not verified initially)
-- created_at: CURRENT_TIMESTAMP
-- updated_at: NULL (set on first update)
-- deleted_at: NULL (soft delete column)

-- ========================================================
-- 7. INDEXES
-- ========================================================

CREATE INDEX idx_users_is_active ON users(is_active);
-- Index for filtering active users

CREATE INDEX idx_users_is_verified ON users(is_verified);
-- Index for finding unverified users (follow-up emails)

CREATE INDEX idx_users_deleted_at ON users(deleted_at);
-- Index for soft-delete queries (WHERE deleted_at IS NULL)

-- ========================================================
-- 8. VALIDATION NOTES
-- ========================================================
-- ✓ Email is unique and serves as login identifier
-- ✓ Password is stored as bcrypt hash (60 characters)
-- ✓ Phone number is optional
-- ✓ Soft delete pattern: deleted_at timestamp instead of removing row
-- ✓ Verification token for email confirmation workflow
-- ✓ last_login_at for tracking user activity
-- ✓ User lifecycle: CREATED → VERIFIED → ACTIVE/INACTIVE → DELETED(soft)

-- ========================================================
-- 9. ROLLBACK SCRIPT (for manual rollback)
-- ========================================================
-- DROP TABLE users;

COMMIT;
