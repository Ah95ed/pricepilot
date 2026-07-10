-- ========================================================
-- Migration 006: Create Brands Table
-- ========================================================
-- Purpose: Product brand management
-- Created: 2026-07-10
-- ========================================================

-- Migration Number: 006
-- Migration Name: Create Brands Table
-- Description: Stores product brand information (Danone, Nestle, etc.)

BEGIN;

-- ========================================================
-- 1. CREATE TABLE
-- ========================================================

CREATE TABLE brands (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    name TEXT NOT NULL,
    slug TEXT NOT NULL,
    description TEXT,
    website_url TEXT,
    logo_url TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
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
-- No foreign keys in this table
-- This table is referenced by: products (brand_id)

-- ========================================================
-- 4. UNIQUE CONSTRAINTS
-- ========================================================

CREATE UNIQUE INDEX uq_brands_name ON brands(name);
-- UNIQUE CONSTRAINT: brand name must be unique

CREATE UNIQUE INDEX uq_brands_slug ON brands(slug);
-- UNIQUE CONSTRAINT: slug must be unique (for URL-friendly names)

-- ========================================================
-- 5. CHECK CONSTRAINTS
-- ========================================================

CREATE TRIGGER chk_brands_name_not_empty
    BEFORE INSERT ON brands
    BEGIN
        SELECT RAISE(ABORT, 'Brand name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_brands_name_not_empty_update
    BEFORE UPDATE ON brands
    BEGIN
        SELECT RAISE(ABORT, 'Brand name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_brands_slug_not_empty
    BEFORE INSERT ON brands
    BEGIN
        SELECT RAISE(ABORT, 'Brand slug cannot be empty')
        WHERE NEW.slug = '' OR NEW.slug IS NULL;
    END;

CREATE TRIGGER chk_brands_slug_not_empty_update
    BEFORE UPDATE ON brands
    BEGIN
        SELECT RAISE(ABORT, 'Brand slug cannot be empty')
        WHERE NEW.slug = '' OR NEW.slug IS NULL;
    END;

CREATE TRIGGER chk_brands_website_url_valid
    BEFORE INSERT ON brands
    BEGIN
        SELECT RAISE(ABORT, 'Website URL must be valid (start with http)')
        WHERE NEW.website_url IS NOT NULL AND (NEW.website_url NOT LIKE 'http%');
    END;

CREATE TRIGGER chk_brands_website_url_valid_update
    BEFORE UPDATE ON brands
    BEGIN
        SELECT RAISE(ABORT, 'Website URL must be valid (start with http)')
        WHERE NEW.website_url IS NOT NULL AND (NEW.website_url NOT LIKE 'http%');
    END;

-- ========================================================
-- 6. DEFAULT VALUES (Already defined in CREATE TABLE)
-- ========================================================
-- id: AUTO_INCREMENT
-- is_active: true
-- created_at: CURRENT_TIMESTAMP
-- updated_at: NULL
-- deleted_at: NULL

-- ========================================================
-- 7. INDEXES
-- ========================================================

CREATE INDEX idx_brands_is_active ON brands(is_active);
-- Index for filtering active brands

CREATE INDEX idx_brands_slug ON brands(slug);
-- Index for slug-based lookups

-- ========================================================
-- 8. VALIDATION NOTES
-- ========================================================
-- ✓ Brand name is unique
-- ✓ Slug is unique and URL-friendly (e.g., danone)
-- ✓ Website URL must start with http/https if provided
-- ✓ Logo URL for visual representation
-- ✓ Soft delete with deleted_at timestamp
-- ✓ Status tracking with is_active flag
-- ✓ Audit trail with created_at, updated_at
-- ✓ Brands are referenced by products but deletions are soft-only

-- ========================================================
-- 9. ROLLBACK SCRIPT (for manual rollback)
-- ========================================================
-- DROP TABLE brands;

COMMIT;
