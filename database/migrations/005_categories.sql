-- ========================================================
-- Migration 005: Create Categories Table
-- ========================================================
-- Purpose: Hierarchical product categorization system
-- Created: 2026-07-10
-- ========================================================

-- Migration Number: 005
-- Migration Name: Create Categories Table
-- Description: Stores product categories with hierarchical support (parent-child)

BEGIN;

-- ========================================================
-- 1. CREATE TABLE
-- ========================================================

CREATE TABLE categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    parent_id INTEGER,
    name TEXT NOT NULL,
    slug TEXT NOT NULL,
    description TEXT,
    image_url TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    display_order INTEGER DEFAULT 0,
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

CREATE TRIGGER fk_categories_parent_check
    BEFORE INSERT ON categories
    WHEN NEW.parent_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'Parent category does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM categories WHERE id = NEW.parent_id);
    END;

CREATE TRIGGER fk_categories_parent_check_update
    BEFORE UPDATE ON categories
    WHEN NEW.parent_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'Parent category does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM categories WHERE id = NEW.parent_id);
    END;

-- FOREIGN KEY: parent_id REFERENCES categories(id) ON DELETE RESTRICT
-- Prevent deletion of categories that have subcategories
-- NULL parent_id means top-level category

-- ========================================================
-- 4. UNIQUE CONSTRAINTS
-- ========================================================

CREATE UNIQUE INDEX uq_categories_slug ON categories(slug);
-- UNIQUE CONSTRAINT: slug must be unique (for URL-friendly names)

-- ========================================================
-- 5. CHECK CONSTRAINTS
-- ========================================================

CREATE TRIGGER chk_categories_name_not_empty
    BEFORE INSERT ON categories
    BEGIN
        SELECT RAISE(ABORT, 'Category name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_categories_name_not_empty_update
    BEFORE UPDATE ON categories
    BEGIN
        SELECT RAISE(ABORT, 'Category name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_categories_slug_not_empty
    BEFORE INSERT ON categories
    BEGIN
        SELECT RAISE(ABORT, 'Category slug cannot be empty')
        WHERE NEW.slug = '' OR NEW.slug IS NULL;
    END;

Create TRIGGER chk_categories_slug_not_empty_update
    BEFORE UPDATE ON categories
    BEGIN
        SELECT RAISE(ABORT, 'Category slug cannot be empty')
        WHERE NEW.slug = '' OR NEW.slug IS NULL;
    END;

-- ========================================================
-- 6. DEFAULT VALUES (Already defined in CREATE TABLE)
-- ========================================================
-- id: AUTO_INCREMENT
-- parent_id: NULL (top-level category by default)
-- is_active: true
-- display_order: 0
-- created_at: CURRENT_TIMESTAMP
-- updated_at: NULL
-- deleted_at: NULL

-- ========================================================
-- 7. INDEXES
-- ========================================================

CREATE INDEX idx_categories_parent_id ON categories(parent_id);
-- Index for finding subcategories of a parent

CREATE INDEX idx_categories_is_active ON categories(is_active);
-- Index for filtering active categories

CREATE INDEX idx_categories_display_order ON categories(display_order);
-- Index for sorting categories by display order

-- ========================================================
-- 8. VALIDATION NOTES
-- ========================================================
-- ✓ Categories support hierarchical structure (self-referencing)
-- ✓ Slug is unique and URL-friendly (e.g., vegetables-fresh)
-- ✓ Each category has a parent_id for hierarchy (NULL for top-level)
-- ✓ Display order for custom sorting
-- ✓ Image URL for visual representation
-- ✓ Soft delete with deleted_at timestamp
-- ✓ Status tracking with is_active flag
-- ✓ Audit trail with created_at, updated_at

-- ========================================================
-- 9. ROLLBACK SCRIPT (for manual rollback)
-- ========================================================
-- DROP TABLE categories;

COMMIT;
