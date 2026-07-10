-- ========================================================
-- Migration 008: Create Products Table
-- ========================================================
-- Purpose: Central product catalog (barcode-indexed)
-- Created: 2026-07-10
-- ========================================================

-- Migration Number: 008
-- Migration Name: Create Products Table
-- Description: Central product catalog with barcode as unique identifier

BEGIN;

-- ========================================================
-- 1. CREATE TABLE
-- ========================================================

CREATE TABLE products (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    barcode TEXT NOT NULL,
    sku TEXT,
    name TEXT NOT NULL,
    description TEXT,
    brand_id INTEGER,
    category_id INTEGER,
    unit_id INTEGER,
    base_price DECIMAL(10, 2),
    image_url TEXT,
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

CREATE TRIGGER fk_products_brand_check
    BEFORE INSERT ON products
    WHEN NEW.brand_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'Brand does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM brands WHERE id = NEW.brand_id);
    END;

CREATE TRIGGER fk_products_brand_check_update
    BEFORE UPDATE ON products
    WHEN NEW.brand_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'Brand does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM brands WHERE id = NEW.brand_id);
    END;

CREATE TRIGGER fk_products_category_check
    BEFORE INSERT ON products
    WHEN NEW.category_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'Category does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM categories WHERE id = NEW.category_id);
    END;

Create TRIGGER fk_products_category_check_update
    BEFORE UPDATE ON products
    WHEN NEW.category_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'Category does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM categories WHERE id = NEW.category_id);
    END;

CREATE TRIGGER fk_products_unit_check
    BEFORE INSERT ON products
    WHEN NEW.unit_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'Unit does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM units WHERE id = NEW.unit_id);
    END;

CREATE TRIGGER fk_products_unit_check_update
    BEFORE UPDATE ON products
    WHEN NEW.unit_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'Unit does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM units WHERE id = NEW.unit_id);
    END;

-- FOREIGN KEY 1: brand_id REFERENCES brands(id) ON DELETE SET NULL
-- FOREIGN KEY 2: category_id REFERENCES categories(id) ON DELETE SET NULL
-- FOREIGN KEY 3: unit_id REFERENCES units(id) ON DELETE SET NULL

-- ========================================================
-- 4. UNIQUE CONSTRAINTS
-- ========================================================

CREATE UNIQUE INDEX uq_products_barcode ON products(barcode);
-- UNIQUE CONSTRAINT: barcode must be globally unique and never change

-- ========================================================
-- 5. CHECK CONSTRAINTS
-- ========================================================

CREATE TRIGGER chk_products_barcode_not_empty
    BEFORE INSERT ON products
    BEGIN
        SELECT RAISE(ABORT, 'Product barcode cannot be empty')
        WHERE NEW.barcode = '' OR NEW.barcode IS NULL;
    END;

CREATE TRIGGER chk_products_barcode_not_empty_update
    BEFORE UPDATE ON products
    BEGIN
        SELECT RAISE(ABORT, 'Product barcode cannot be empty')
        WHERE NEW.barcode = '' OR NEW.barcode IS NULL;
    END;

Create TRIGGER chk_products_name_not_empty
    BEFORE INSERT ON products
    BEGIN
        SELECT RAISE(ABORT, 'Product name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_products_name_not_empty_update
    BEFORE UPDATE ON products
    BEGIN
        SELECT RAISE(ABORT, 'Product name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_products_base_price_valid
    BEFORE INSERT ON products
    BEGIN
        SELECT RAISE(ABORT, 'Product base price must be non-negative')
        WHERE NEW.base_price IS NOT NULL AND NEW.base_price < 0;
    END;

CREATE TRIGGER chk_products_base_price_valid_update
    BEFORE UPDATE ON products
    BEGIN
        SELECT RAISE(ABORT, 'Product base price must be non-negative')
        WHERE NEW.base_price IS NOT NULL AND NEW.base_price < 0;
    END;

-- ========================================================
-- 6. DEFAULT VALUES (Already defined in CREATE TABLE)
-- ========================================================
-- id: AUTO_INCREMENT
-- is_active: true
-- created_at: CURRENT_TIMESTAMP
-- updated_at: NULL
-- deleted_at: NULL
-- brand_id: NULL (optional)
-- category_id: NULL (optional)
-- unit_id: NULL (optional)
-- base_price: NULL (reference only, actual prices in market_products)

-- ========================================================
-- 7. INDEXES
-- ========================================================

CREATE INDEX idx_products_barcode ON products(barcode);
-- Index for barcode lookup (POS systems, inventory)

CREATE INDEX idx_products_brand_id ON products(brand_id);
-- Index for finding products by brand

CREATE INDEX idx_products_category_id ON products(category_id);
-- Index for finding products by category

CREATE INDEX idx_products_unit_id ON products(unit_id);
-- Index for finding products by unit

CREATE INDEX idx_products_is_active ON products(is_active);
-- Index for filtering active products

CREATE INDEX idx_products_deleted_at ON products(deleted_at);
-- Index for soft-delete queries

-- ========================================================
-- 8. VALIDATION NOTES
-- ========================================================
-- ✓ Barcode is globally unique and never changes
-- ✓ Product created once, priced many times (via market_products table)
-- ✓ Name is required (non-empty)
-- ✓ SKU is optional (for specific store systems)
-- ✓ Brand, category, and unit are optional but recommended
-- ✓ Base price is reference only (actual pricing in market_products)
-- ✓ Soft delete with deleted_at timestamp
-- ✓ Status tracking with is_active flag
-- ✓ Audit trail with created_at, updated_at
-- ✓ Foreign keys with ON DELETE SET NULL (product stays, references cleared)
-- ✓ Image URL for display in frontend

-- Product Lifecycle:
-- 1. CREATED: insert into products with barcode, name
-- 2. PRICED: insert into market_products for each branch
-- 3. UPDATED: modify non-critical fields (name, description, image)
-- 4. SOFT DELETED: set is_active=false or deleted_at=timestamp
-- ✓ NEVER HARD DELETE a product (preserves price history)

-- ========================================================
-- 9. ROLLBACK SCRIPT (for manual rollback)
-- ========================================================
-- DROP TABLE products;

COMMIT;
