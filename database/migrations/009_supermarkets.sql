-- ========================================================
-- Migration 009: Create Supermarkets Table
-- ========================================================
-- Purpose: Store supermarket chain/organization information
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE supermarkets (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    name TEXT NOT NULL,
    slug TEXT NOT NULL,
    description TEXT,
    phone TEXT,
    email TEXT,
    website_url TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP
);

CREATE UNIQUE INDEX uq_supermarkets_name ON supermarkets(name);
CREATE UNIQUE INDEX uq_supermarkets_slug ON supermarkets(slug);

CREATE TRIGGER chk_supermarkets_name_not_empty
    BEFORE INSERT ON supermarkets
    BEGIN
        SELECT RAISE(ABORT, 'Supermarket name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_supermarkets_name_not_empty_update
    BEFORE UPDATE ON supermarkets
    BEGIN
        SELECT RAISE(ABORT, 'Supermarket name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_supermarkets_slug_not_empty
    BEFORE INSERT ON supermarkets
    BEGIN
        SELECT RAISE(ABORT, 'Supermarket slug cannot be empty')
        WHERE NEW.slug = '' OR NEW.slug IS NULL;
    END;

CREATE TRIGGER chk_supermarkets_slug_not_empty_update
    BEFORE UPDATE ON supermarkets
    BEGIN
        SELECT RAISE(ABORT, 'Supermarket slug cannot be empty')
        WHERE NEW.slug = '' OR NEW.slug IS NULL;
    END;

CREATE INDEX idx_supermarkets_is_active ON supermarkets(is_active);
CREATE INDEX idx_supermarkets_slug ON supermarkets(slug);

COMMIT;
