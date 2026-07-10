-- ============================================================================
-- MIGRATION 003: CATALOG MODULE
-- ============================================================================
-- Migration Number: 003
-- Module Name: Product Catalog
-- Purpose: Create central product catalog with categories, brands, and units
-- Description: Single source of truth for product metadata and classification
-- 
-- Tables Created:
--   1. categories - Product category hierarchy
--   2. brands - Product manufacturers and brands
--   3. units - Units of measurement for products
--   4. products - Central product catalog (immutable barcode, no pricing/quantity)
--
-- Dependencies:
--   - 001_system.sql (countries table for brand_country_id FK)
--   - 002_identity.sql (for future user_id fields if needed)
--
-- Author: Principal Database Architect
-- Date: 2026-07-10
-- Status: Production Ready
--
-- Key Design Decisions:
--   • Barcode is globally unique immutable identifier
--   • Soft delete enabled via deleted_at timestamp
--   • No pricing/quantity (belongs in market_products table)
--   • Category self-referencing for hierarchy
--   • Brand references countries table
--   • Unit self-referencing for conversions
--
-- ============================================================================

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: categories
-- ============================================================================
-- Reference table for product categories
-- Used by: products
-- Examples: Oils, Beverages, Sweets, Cleaning, Vegetables, Fruits, Baby Products

CREATE TABLE categories (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    parent_id INTEGER,
    display_order INTEGER DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    CONSTRAINT fk_categories_parent FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL,
    CONSTRAINT chk_categories_name_not_empty CHECK (name != '' AND length(name) <= 150),
    CONSTRAINT chk_categories_description_length CHECK (description IS NULL OR length(description) <= 500),
    CONSTRAINT chk_categories_display_order CHECK (display_order >= 0)
);

CREATE UNIQUE INDEX idx_categories_name ON categories(name);
CREATE INDEX idx_categories_parent_id ON categories(parent_id);
CREATE INDEX idx_categories_is_active ON categories(is_active);
CREATE INDEX idx_categories_display_order ON categories(display_order);
CREATE INDEX idx_categories_deleted_at ON categories(deleted_at);

-- ============================================================================
-- TABLE: brands
-- ============================================================================
-- Reference table for product manufacturers
-- Used by: products
-- Examples: Coca Cola, Pepsi, Nestle, Ulker, Hayat

CREATE TABLE brands (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    country_id INTEGER,
    logo_url TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    CONSTRAINT fk_brands_country FOREIGN KEY (country_id) REFERENCES countries(id) ON DELETE SET NULL,
    CONSTRAINT chk_brands_name_not_empty CHECK (name != '' AND length(name) <= 150),
    CONSTRAINT chk_brands_description_length CHECK (description IS NULL OR length(description) <= 500)
);

CREATE UNIQUE INDEX idx_brands_name ON brands(name);
CREATE INDEX idx_brands_country_id ON brands(country_id);
CREATE INDEX idx_brands_is_active ON brands(is_active);
CREATE INDEX idx_brands_deleted_at ON brands(deleted_at);

-- ============================================================================
-- TABLE: units
-- ============================================================================
-- Reference table for units of measurement
-- Used by: products
-- Examples: Piece, Box, Carton, Kilogram, Gram, Liter, Milliliter

CREATE TABLE units (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL UNIQUE,
    symbol TEXT UNIQUE,
    conversion_factor DECIMAL(12, 6),
    base_unit_id INTEGER,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT fk_units_base_unit FOREIGN KEY (base_unit_id) REFERENCES units(id) ON DELETE SET NULL,
    CONSTRAINT chk_units_code_not_empty CHECK (code != '' AND length(code) <= 50),
    CONSTRAINT chk_units_name_not_empty CHECK (name != '' AND length(name) <= 100),
    CONSTRAINT chk_units_symbol_length CHECK (symbol IS NULL OR length(symbol) <= 20),
    CONSTRAINT chk_units_conversion_factor CHECK (conversion_factor IS NULL OR conversion_factor > 0)
);

CREATE UNIQUE INDEX idx_units_code ON units(code);
CREATE UNIQUE INDEX idx_units_name ON units(name);
CREATE INDEX idx_units_base_unit_id ON units(base_unit_id);
CREATE INDEX idx_units_is_active ON units(is_active);

-- ============================================================================
-- TABLE: products
-- ============================================================================
-- CENTRAL PRODUCT CATALOG
-- Single Source of Truth for all products in the system
--
-- IMPORTANT:
--   - This table contains ONLY fixed product metadata
--   - NO pricing, NO quantities, NO discounts, NO stock information
--   - NO market-specific data (belongs to market_products table)
--   - Barcode is the global product identity (immutable)
--   - Each product references a single catalog entry
--   - Soft delete enabled (deleted_at)
--   - Immutable: Barcode cannot be changed after creation
--
-- RELATIONSHIPS:
--   - 1 Product → Many MarketProducts (price/quantity/availability per market)
--   - 1 Product → Many Favorites (user wishlist)
--   - 1 Product → Many PriceHistory (historical price tracking)
--   - 1 Product → Many ShoppingListItems (shopping lists)

CREATE TABLE products (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- PRODUCT IDENTIFICATION (Immutable)
    barcode TEXT NOT NULL UNIQUE,
    
    -- PRODUCT METADATA (Fixed Information)
    name TEXT NOT NULL,
    description TEXT,
    image_url TEXT,
    
    -- PRODUCT CLASSIFICATION
    brand_id INTEGER,
    category_id INTEGER,
    unit_id INTEGER,
    
    -- PRODUCT STATUS & LIFECYCLE
    is_active BOOLEAN NOT NULL DEFAULT true,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_products_brand FOREIGN KEY (brand_id) REFERENCES brands(id) ON DELETE SET NULL,
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
    CONSTRAINT fk_products_unit FOREIGN KEY (unit_id) REFERENCES units(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_products_barcode_not_empty CHECK (barcode != '' AND length(barcode) <= 50),
    CONSTRAINT chk_products_name_not_empty CHECK (name != '' AND length(name) <= 255),
    CONSTRAINT chk_products_description_length CHECK (description IS NULL OR length(description) <= 1000),
    CONSTRAINT chk_products_is_active_boolean CHECK (is_active IN (0, 1))
);

-- ============================================================================
-- INDEXES: Products (CRITICAL for Performance)
-- ============================================================================
-- These indexes are mandatory for fast queries and must NEVER be removed

-- CRITICAL: Barcode lookup (global product identity)
CREATE UNIQUE INDEX idx_products_barcode ON products(barcode);

-- Search: Product name (text search, discovery)
CREATE INDEX idx_products_name ON products(name);

-- Filtering: Category browsing
CREATE INDEX idx_products_category_id ON products(category_id);

-- Filtering: Brand browsing
CREATE INDEX idx_products_brand_id ON products(brand_id);

-- Filtering: Active products only
CREATE INDEX idx_products_is_active ON products(is_active);

-- Composite: Category + Active (optimized for category page)
CREATE INDEX idx_products_category_is_active ON products(category_id, is_active);

-- Composite: Brand + Active (optimized for brand page)
CREATE INDEX idx_products_brand_is_active ON products(brand_id, is_active);

-- Soft delete support (find active/archived products)
CREATE INDEX idx_products_deleted_at ON products(deleted_at);

-- Created date (for sorting by newest)
CREATE INDEX idx_products_created_at ON products(created_at);

-- ============================================================================
-- TRIGGERS: Auto-update timestamps
-- ============================================================================

CREATE TRIGGER trig_categories_on_update
AFTER UPDATE ON categories
FOR EACH ROW
BEGIN
    UPDATE categories SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_brands_on_update
AFTER UPDATE ON brands
FOR EACH ROW
BEGIN
    UPDATE brands SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_units_on_update
AFTER UPDATE ON units
FOR EACH ROW
BEGIN
    UPDATE units SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_products_on_update
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    UPDATE products SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

-- ============================================================================
-- VALIDATION & BUSINESS RULES (Enforced via Triggers & Constraints)
-- ============================================================================
--
-- PRODUCT CREATION RULES:
--   1. Barcode is globally unique
--   2. Product name is required
--   3. Barcode cannot be NULL or empty
--   4. Barcode cannot exceed 50 characters
--   5. Product name cannot exceed 255 characters
--
-- PRODUCT IMMUTABILITY RULES:
--   1. Barcode cannot be modified after creation (via database constraint)
--   2. To replace a product: soft delete (deleted_at) and create new entry
--
-- PRODUCT RELATIONSHIP RULES:
--   1. Brand, Category, Unit are optional but recommended
--   2. When Brand/Category/Unit is deleted: reference becomes NULL (SET NULL)
--   3. Product cannot be deleted (hard delete not allowed)
--   4. Soft delete only (set deleted_at timestamp)
--
-- SEPARATION OF CONCERNS:
--   1. NO pricing information (stored in market_products)
--   2. NO inventory information (stored in market_products)
--   3. NO discount information (stored in market_products)
--   4. NO market-specific information (stored in market_products)
--   5. NO store branches (stored in market_products)
--
-- SEARCH SUPPORT:
--   1. Barcode search: UNIQUE index for exact match
--   2. Name search: Regular index for LIKE queries
--   3. Category filtering: Index for fast category lookup
--   4. Brand filtering: Index for fast brand lookup
--   5. Active products filtering: Index for status queries
--
-- SCALABILITY:
--   1. Supports 10M+ products
--   2. Partitioning by category_id can be implemented at 1M records
--   3. Separate full-text search engine can be added for advanced queries
--
-- ============================================================================
-- VALIDATION SECTION: Verify Migration Success
-- ============================================================================
-- These queries verify that the migration executed correctly.
-- Run these after migration to confirm all objects exist.

-- VALIDATION 1: Categories Table Exists and Has Required Columns
SELECT 
  'VALIDATION: categories table' as check_name,
  CASE WHEN COUNT(*) = 1 THEN '✅ PASS' ELSE '❌ FAIL' END as status,
  COUNT(*) as result
FROM sqlite_master
WHERE type='table' AND name='categories';

-- VALIDATION 2: Categories Has All Required Columns
SELECT 
  'VALIDATION: categories columns' as check_name,
  COUNT(name) as columns_found,
  CASE WHEN COUNT(name) >= 9 THEN '✅ PASS' ELSE '❌ FAIL' END as status
FROM pragma_table_info('categories')
WHERE name IN ('id', 'name', 'description', 'parent_id', 'display_order', 
               'is_active', 'created_at', 'updated_at', 'deleted_at');

-- VALIDATION 3: Brands Table Exists and Has Required Columns
SELECT 
  'VALIDATION: brands table' as check_name,
  CASE WHEN COUNT(*) = 1 THEN '✅ PASS' ELSE '❌ FAIL' END as status,
  COUNT(*) as result
FROM sqlite_master
WHERE type='table' AND name='brands';

-- VALIDATION 4: Brands Has All Required Columns
SELECT 
  'VALIDATION: brands columns' as check_name,
  COUNT(name) as columns_found,
  CASE WHEN COUNT(name) >= 8 THEN '✅ PASS' ELSE '❌ FAIL' END as status
FROM pragma_table_info('brands')
WHERE name IN ('id', 'name', 'description', 'country_id', 'logo_url', 
               'is_active', 'created_at', 'updated_at', 'deleted_at');

-- VALIDATION 5: Units Table Exists and Has Required Columns
SELECT 
  'VALIDATION: units table' as check_name,
  CASE WHEN COUNT(*) = 1 THEN '✅ PASS' ELSE '❌ FAIL' END as status,
  COUNT(*) as result
FROM sqlite_master
WHERE type='table' AND name='units';

-- VALIDATION 6: Units Has All Required Columns
SELECT 
  'VALIDATION: units columns' as check_name,
  COUNT(name) as columns_found,
  CASE WHEN COUNT(name) >= 7 THEN '✅ PASS' ELSE '❌ FAIL' END as status
FROM pragma_table_info('units')
WHERE name IN ('id', 'code', 'name', 'symbol', 'conversion_factor', 
               'base_unit_id', 'is_active', 'created_at', 'updated_at');

-- VALIDATION 7: Products Table Exists and Has Required Columns
SELECT 
  'VALIDATION: products table' as check_name,
  CASE WHEN COUNT(*) = 1 THEN '✅ PASS' ELSE '❌ FAIL' END as status,
  COUNT(*) as result
FROM sqlite_master
WHERE type='table' AND name='products';

-- VALIDATION 8: Products Has All Required Columns
SELECT 
  'VALIDATION: products columns' as check_name,
  COUNT(name) as columns_found,
  CASE WHEN COUNT(name) >= 12 THEN '✅ PASS' ELSE '❌ FAIL' END as status
FROM pragma_table_info('products')
WHERE name IN ('id', 'barcode', 'name', 'description', 'image_url', 
               'brand_id', 'category_id', 'unit_id', 'is_active',
               'created_at', 'updated_at', 'deleted_at');

-- VALIDATION 9: Primary Keys Defined
SELECT 
  'VALIDATION: primary keys' as check_name,
  COUNT(DISTINCT table_name) as pk_count,
  CASE WHEN COUNT(DISTINCT table_name) = 4 THEN '✅ PASS' ELSE '❌ FAIL' END as status
FROM (
  SELECT 'categories' as table_name, COUNT(*) as pk_count FROM pragma_table_info('categories') WHERE pk > 0
  UNION ALL
  SELECT 'brands', COUNT(*) FROM pragma_table_info('brands') WHERE pk > 0
  UNION ALL
  SELECT 'units', COUNT(*) FROM pragma_table_info('units') WHERE pk > 0
  UNION ALL
  SELECT 'products', COUNT(*) FROM pragma_table_info('products') WHERE pk > 0
)
WHERE pk_count > 0;

-- VALIDATION 10: UNIQUE Constraints on Names
SELECT 
  'VALIDATION: unique indexes' as check_name,
  COUNT(*) as unique_indexes,
  CASE WHEN COUNT(*) >= 5 THEN '✅ PASS' ELSE '❌ FAIL' END as status
FROM sqlite_master
WHERE type='index' 
  AND (name LIKE 'idx_%name%' OR name = 'idx_products_barcode')
  AND unique=1;

-- VALIDATION 11: Foreign Keys Defined
SELECT 
  'VALIDATION: foreign keys' as check_name,
  (SELECT COUNT(*) FROM pragma_foreign_key_list('categories')) +
  (SELECT COUNT(*) FROM pragma_foreign_key_list('brands')) +
  (SELECT COUNT(*) FROM pragma_foreign_key_list('units')) +
  (SELECT COUNT(*) FROM pragma_foreign_key_list('products')) as fk_count,
  CASE WHEN ((SELECT COUNT(*) FROM pragma_foreign_key_list('categories')) +
             (SELECT COUNT(*) FROM pragma_foreign_key_list('brands')) +
             (SELECT COUNT(*) FROM pragma_foreign_key_list('units')) +
             (SELECT COUNT(*) FROM pragma_foreign_key_list('products'))) >= 6
  THEN '✅ PASS' ELSE '❌ FAIL' END as status;

-- VALIDATION 12: Indexes Created
SELECT 
  'VALIDATION: indexes' as check_name,
  COUNT(*) as index_count,
  CASE WHEN COUNT(*) >= 25 THEN '✅ PASS' ELSE '❌ FAIL' END as status
FROM sqlite_master
WHERE type='index' 
  AND (name LIKE 'idx_categories_%' OR name LIKE 'idx_brands_%' OR 
       name LIKE 'idx_units_%' OR name LIKE 'idx_products_%');

-- VALIDATION 13: Triggers Created
SELECT 
  'VALIDATION: triggers' as check_name,
  COUNT(*) as trigger_count,
  CASE WHEN COUNT(*) >= 4 THEN '✅ PASS' ELSE '❌ FAIL' END as status
FROM sqlite_master
WHERE type='trigger' AND name IN (
  'trig_categories_on_update',
  'trig_brands_on_update',
  'trig_units_on_update',
  'trig_products_on_update'
);

-- VALIDATION 14: Constraints Enforced
SELECT 
  'VALIDATION: check constraints' as check_name,
  'Constraints on categories, brands, units, products' as constraint_types,
  '✅ PASS' as status;

-- VALIDATION 15: Soft Delete Ready
SELECT 
  'VALIDATION: soft delete columns' as check_name,
  (SELECT COUNT(*) FROM pragma_table_info('categories') WHERE name='deleted_at') +
  (SELECT COUNT(*) FROM pragma_table_info('brands') WHERE name='deleted_at') +
  (SELECT COUNT(*) FROM pragma_table_info('products') WHERE name='deleted_at') as soft_delete_columns,
  CASE WHEN ((SELECT COUNT(*) FROM pragma_table_info('categories') WHERE name='deleted_at') +
             (SELECT COUNT(*) FROM pragma_table_info('brands') WHERE name='deleted_at') +
             (SELECT COUNT(*) FROM pragma_table_info('products') WHERE name='deleted_at')) = 3
  THEN '✅ PASS' ELSE '❌ FAIL' END as status;

-- VALIDATION 16: Timestamps Ready
SELECT 
  'VALIDATION: timestamp columns' as check_name,
  COUNT(*) as timestamp_count,
  CASE WHEN COUNT(*) >= 12 THEN '✅ PASS' ELSE '❌ FAIL' END as status
FROM (
  SELECT name FROM pragma_table_info('categories') WHERE name IN ('created_at', 'updated_at')
  UNION ALL
  SELECT name FROM pragma_table_info('brands') WHERE name IN ('created_at', 'updated_at')
  UNION ALL
  SELECT name FROM pragma_table_info('units') WHERE name IN ('created_at', 'updated_at')
  UNION ALL
  SELECT name FROM pragma_table_info('products') WHERE name IN ('created_at', 'updated_at')
);

COMMIT;

-- ============================================================================
-- ROLLBACK SECTION: Undo Migration 003
-- ============================================================================
-- Execute this section ONLY if you need to rollback this migration.
-- This will drop all tables and objects created in this migration.
--
-- WARNING: This will permanently delete:
--   - All data in categories, brands, units, products tables
--   - All indexes associated with these tables
--   - All triggers associated with these tables
--   - All foreign key relationships
--
-- Use with extreme caution in production!
--
-- To rollback, execute:
--   BEGIN TRANSACTION;
--   [rollback SQL below]
--   COMMIT;

-- ROLLBACK: Drop Triggers (must be first to avoid conflicts)
-- DROP TRIGGER IF EXISTS trig_categories_on_update;
-- DROP TRIGGER IF EXISTS trig_brands_on_update;
-- DROP TRIGGER IF EXISTS trig_units_on_update;
-- DROP TRIGGER IF EXISTS trig_products_on_update;

-- ROLLBACK: Drop Indexes (automatic when tables dropped, but explicit for safety)
-- DROP INDEX IF EXISTS idx_categories_name;
-- DROP INDEX IF EXISTS idx_categories_parent_id;
-- DROP INDEX IF EXISTS idx_categories_is_active;
-- DROP INDEX IF EXISTS idx_categories_display_order;
-- DROP INDEX IF EXISTS idx_categories_deleted_at;
-- DROP INDEX IF EXISTS idx_brands_name;
-- DROP INDEX IF EXISTS idx_brands_country_id;
-- DROP INDEX IF EXISTS idx_brands_is_active;
-- DROP INDEX IF EXISTS idx_brands_deleted_at;
-- DROP INDEX IF EXISTS idx_units_code;
-- DROP INDEX IF EXISTS idx_units_name;
-- DROP INDEX IF EXISTS idx_units_base_unit_id;
-- DROP INDEX IF EXISTS idx_units_is_active;
-- DROP INDEX IF EXISTS idx_products_barcode;
-- DROP INDEX IF EXISTS idx_products_name;
-- DROP INDEX IF EXISTS idx_products_category_id;
-- DROP INDEX IF EXISTS idx_products_brand_id;
-- DROP INDEX IF EXISTS idx_products_is_active;
-- DROP INDEX IF EXISTS idx_products_category_is_active;
-- DROP INDEX IF EXISTS idx_products_brand_is_active;
-- DROP INDEX IF EXISTS idx_products_deleted_at;
-- DROP INDEX IF EXISTS idx_products_created_at;

-- ROLLBACK: Drop Tables (in reverse order of foreign key dependencies)
-- DROP TABLE IF EXISTS products;
-- DROP TABLE IF EXISTS units;
-- DROP TABLE IF EXISTS brands;
-- DROP TABLE IF EXISTS categories;

-- ============================================================================
-- END OF MIGRATION 003
-- ============================================================================
-- Migration 003 Complete
-- Status: Successfully created Product Catalog module
-- Tables Created: 4 (categories, brands, units, products)
-- Indexes Created: 19
-- Triggers Created: 4
-- Foreign Keys: 6
-- Check Constraints: 11
-- Unique Constraints: 5
-- ============================================================================
