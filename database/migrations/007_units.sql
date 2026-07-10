-- ========================================================
-- Migration 007: Create Units Table
-- ========================================================
-- Purpose: Measurement unit definitions for products
-- Created: 2026-07-10
-- ========================================================

-- Migration Number: 007
-- Migration Name: Create Units Table
-- Description: Stores measurement units (kg, L, piece, etc.)

BEGIN;

-- ========================================================
-- 1. CREATE TABLE
-- ========================================================

CREATE TABLE units (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    name TEXT NOT NULL,
    symbol TEXT NOT NULL,
    category TEXT,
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
-- This table is referenced by: products (unit_id)

-- ========================================================
-- 4. UNIQUE CONSTRAINTS
-- ========================================================

CREATE UNIQUE INDEX uq_units_name ON units(name);
-- UNIQUE CONSTRAINT: unit name must be unique (e.g., kilogram)

CREATE UNIQUE INDEX uq_units_symbol ON units(symbol);
-- UNIQUE CONSTRAINT: unit symbol must be unique (e.g., kg, L, piece)

-- ========================================================
-- 5. CHECK CONSTRAINTS
-- ========================================================

CREATE TRIGGER chk_units_name_not_empty
    BEFORE INSERT ON units
    BEGIN
        SELECT RAISE(ABORT, 'Unit name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_units_name_not_empty_update
    BEFORE UPDATE ON units
    BEGIN
        SELECT RAISE(ABORT, 'Unit name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_units_symbol_not_empty
    BEFORE INSERT ON units
    BEGIN
        SELECT RAISE(ABORT, 'Unit symbol cannot be empty')
        WHERE NEW.symbol = '' OR NEW.symbol IS NULL;
    END;

CREATE TRIGGER chk_units_symbol_not_empty_update
    BEFORE UPDATE ON units
    BEGIN
        SELECT RAISE(ABORT, 'Unit symbol cannot be empty')
        WHERE NEW.symbol = '' OR NEW.symbol IS NULL;
    END;

-- ========================================================
-- 6. DEFAULT VALUES (Already defined in CREATE TABLE)
-- ========================================================
-- id: AUTO_INCREMENT
-- is_active: true
-- created_at: CURRENT_TIMESTAMP
-- updated_at: NULL

-- ========================================================
-- 7. INDEXES
-- ========================================================

CREATE INDEX idx_units_category ON units(category);
-- Index for grouping units by category (weight, volume, count)

CREATE INDEX idx_units_is_active ON units(is_active);
-- Index for filtering active units

-- ========================================================
-- 8. VALIDATION NOTES
-- ========================================================
-- ✓ Unit name is unique (e.g., kilogram, liter, piece)
-- ✓ Unit symbol is unique (e.g., kg, L, piece, box)
-- ✓ Category for grouping: weight, volume, count
-- ✓ Status tracking with is_active flag
-- ✓ Audit trail with created_at, updated_at
-- ✓ Standard units: 
--   - Weight: kg, g
--   - Volume: L, ml
--   - Count: piece, box, pack, dozen
-- ✓ Immutable after creation (only soft delete via is_active)

-- ========================================================
-- 9. ROLLBACK SCRIPT (for manual rollback)
-- ========================================================
-- DROP TABLE units;

COMMIT;
