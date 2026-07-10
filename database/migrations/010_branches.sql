-- ========================================================
-- Migration 010: Create Branches Table
-- ========================================================
-- Purpose: Store individual supermarket branch locations
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE branches (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    supermarket_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    address TEXT,
    city TEXT,
    latitude REAL,
    longitude REAL,
    phone TEXT,
    email TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP
);

CREATE TRIGGER fk_branches_supermarket_check
    BEFORE INSERT ON branches
    BEGIN
        SELECT RAISE(ABORT, 'Supermarket does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM supermarkets WHERE id = NEW.supermarket_id);
    END;

CREATE TRIGGER fk_branches_supermarket_check_update
    BEFORE UPDATE ON branches
    BEGIN
        SELECT RAISE(ABORT, 'Supermarket does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM supermarkets WHERE id = NEW.supermarket_id);
    END;

CREATE TRIGGER chk_branches_name_not_empty
    BEFORE INSERT ON branches
    BEGIN
        SELECT RAISE(ABORT, 'Branch name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_branches_name_not_empty_update
    BEFORE UPDATE ON branches
    BEGIN
        SELECT RAISE(ABORT, 'Branch name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_branches_valid_coordinates
    BEFORE INSERT ON branches
    BEGIN
        SELECT RAISE(ABORT, 'Both latitude and longitude required together')
        WHERE (latitude IS NULL AND longitude IS NOT NULL)
           OR (latitude IS NOT NULL AND longitude IS NULL);
        SELECT RAISE(ABORT, 'Latitude must be between -90 and 90')
        WHERE latitude IS NOT NULL AND (latitude < -90 OR latitude > 90);
        SELECT RAISE(ABORT, 'Longitude must be between -180 and 180')
        WHERE longitude IS NOT NULL AND (longitude < -180 OR longitude > 180);
    END;

CREATE TRIGGER chk_branches_valid_coordinates_update
    BEFORE UPDATE ON branches
    BEGIN
        SELECT RAISE(ABORT, 'Both latitude and longitude required together')
        WHERE (latitude IS NULL AND longitude IS NOT NULL)
           OR (latitude IS NOT NULL AND longitude IS NULL);
        SELECT RAISE(ABORT, 'Latitude must be between -90 and 90')
        WHERE latitude IS NOT NULL AND (latitude < -90 OR latitude > 90);
        SELECT RAISE(ABORT, 'Longitude must be between -180 and 180')
        WHERE longitude IS NOT NULL AND (longitude < -180 OR longitude > 180);
    END;

CREATE INDEX idx_branches_supermarket_id ON branches(supermarket_id);
CREATE INDEX idx_branches_city ON branches(city);
CREATE INDEX idx_branches_is_active ON branches(is_active);
CREATE INDEX idx_branches_coordinates ON branches(latitude, longitude);

COMMIT;
