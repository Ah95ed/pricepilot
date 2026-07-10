-- Migration 004: products
-- Purpose: create the central products table.
-- Rollback: drop the products table after removing dependent references.

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: products
-- ============================================================================
-- Description: Central repository for all products. Each product is identified 
--   by a unique barcode. Stores product metadata such as name, brand, category, 
--   and unit. This is the single source of truth for product information across 
--   the system.
-- 
-- Business Rules:
--   1. Barcode must be globally unique across the entire system
--   2. No two products can have the same barcode
--   3. Product must have a name
--   4. Product is created once and never changes its barcode
--   5. All price and quantity information stored in market_products, not products
--   6. Deletion uses soft delete (deleted_at)
--   7. Brand, category, and unit are optional but recommended
-- ============================================================================

CREATE TABLE products (
    -- Primary Key
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- Product Identification
    barcode TEXT NOT NULL UNIQUE,
    
    -- Product Details
    name TEXT NOT NULL,
    description TEXT,
    image_url TEXT,
    
    -- Relationships to Reference Tables
    brand_id INTEGER,
    category_id INTEGER,
    unit_id INTEGER,
    
    -- Status & Lifecycle
    is_active BOOLEAN NOT NULL DEFAULT true,
    
    -- Timestamps
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    
    -- Foreign Key Constraints
    CONSTRAINT fk_products_brand 
        FOREIGN KEY (brand_id) 
        REFERENCES brands(id) 
        ON DELETE SET NULL,
    
    CONSTRAINT fk_products_category 
        FOREIGN KEY (category_id) 
        REFERENCES categories(id) 
        ON DELETE SET NULL,
    
    CONSTRAINT fk_products_unit 
        FOREIGN KEY (unit_id) 
        REFERENCES units(id) 
        ON DELETE SET NULL,
    
    -- Check Constraints
    CONSTRAINT chk_products_barcode_not_empty 
        CHECK (barcode != '' AND length(barcode) <= 50),
    
    CONSTRAINT chk_products_name_not_empty 
        CHECK (name != '' AND length(name) <= 200),
    
    CONSTRAINT chk_products_description_length 
        CHECK (description IS NULL OR length(description) <= 1000),
    
    CONSTRAINT chk_products_is_active_boolean 
        CHECK (is_active IN (0, 1))
);

-- ============================================================================
-- INDEXES for products
-- ============================================================================
-- Performance Note: Barcode index is CRITICAL and supports fast exact-match 
--   queries. Other indexes support filtering and search operations.
-- ============================================================================

-- CRITICAL: barcode lookup (single product by barcode)
CREATE UNIQUE INDEX idx_products_barcode 
    ON products(barcode);

-- name search (product discovery)
CREATE INDEX idx_products_name 
    ON products(name);

-- category filtering (browse by category)
CREATE INDEX idx_products_category_id 
    ON products(category_id);

-- brand filtering (browse by brand)
CREATE INDEX idx_products_brand_id 
    ON products(brand_id);

-- active products filtering (show only active products)
CREATE INDEX idx_products_is_active 
    ON products(is_active);

-- Composite: category + active status (optimized for category page filtering)
CREATE INDEX idx_products_category_is_active 
    ON products(category_id, is_active);

-- Composite: brand + active status (optimized for brand page filtering)
CREATE INDEX idx_products_brand_is_active 
    ON products(brand_id, is_active);

-- Soft delete support (find active/deleted products)
CREATE INDEX idx_products_deleted_at 
    ON products(deleted_at);

-- ============================================================================
-- TRIGGERS for products
-- ============================================================================

-- UPDATE TRIGGER: Automatically update updated_at timestamp on product changes
CREATE TRIGGER trig_products_on_update
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    UPDATE products 
    SET updated_at = CURRENT_TIMESTAMP 
    WHERE id = NEW.id;
END;

-- ============================================================================
-- AUDIT LOGGING TRIGGER
-- ============================================================================
-- IMPORTANT: Audit trigger will be created in migration 010_triggers_audit.sql
-- This trigger will log all INSERT, UPDATE, DELETE operations to audit_logs table

COMMIT;
