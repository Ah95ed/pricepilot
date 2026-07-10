-- ========================================================
-- Migration 023: Create Coupons Table
-- ========================================================
-- Purpose: Promotional coupons and discount codes
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE coupons (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    code TEXT NOT NULL,
    description TEXT,
    discount_value DECIMAL(10, 2) NOT NULL DEFAULT 0,
    discount_type TEXT NOT NULL DEFAULT 'fixed',
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP,
    usage_limit INTEGER,
    used_count INTEGER NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP
);

CREATE TRIGGER chk_coupons_code_not_empty
    BEFORE INSERT ON coupons
    BEGIN
        SELECT RAISE(ABORT, 'Coupon code cannot be empty')
        WHERE NEW.code = '' OR NEW.code IS NULL;
    END;

CREATE TRIGGER chk_coupons_code_not_empty_update
    BEFORE UPDATE ON coupons
    BEGIN
        SELECT RAISE(ABORT, 'Coupon code cannot be empty')
        WHERE NEW.code = '' OR NEW.code IS NULL;
    END;

CREATE TRIGGER chk_coupons_discount_value_positive
    BEFORE INSERT ON coupons
    BEGIN
        SELECT RAISE(ABORT, 'Discount value must be positive')
        WHERE NEW.discount_value <= 0;
    END;

CREATE TRIGGER chk_coupons_discount_value_positive_update
    BEFORE UPDATE ON coupons
    BEGIN
        SELECT RAISE(ABORT, 'Discount value must be positive')
        WHERE NEW.discount_value <= 0;
    END;

CREATE TRIGGER chk_coupons_discount_type_valid
    BEFORE INSERT ON coupons
    BEGIN
        SELECT RAISE(ABORT, 'Discount type must be fixed or percentage')
        WHERE NEW.discount_type NOT IN ('fixed', 'percentage');
    END;

CREATE TRIGGER chk_coupons_discount_type_valid_update
    BEFORE UPDATE ON coupons
    BEGIN
        SELECT RAISE(ABORT, 'Discount type must be fixed or percentage')
        WHERE NEW.discount_type NOT IN ('fixed', 'percentage');
    END;

CREATE TRIGGER chk_coupons_used_count_non_negative
    BEFORE INSERT ON coupons
    BEGIN
        SELECT RAISE(ABORT, 'Used count cannot be negative')
        WHERE NEW.used_count < 0;
    END;

CREATE TRIGGER chk_coupons_used_count_non_negative_update
    BEFORE UPDATE ON coupons
    BEGIN
        SELECT RAISE(ABORT, 'Used count cannot be negative')
        WHERE NEW.used_count < 0;
    END;

CREATE TRIGGER chk_coupons_end_date_after_start
    BEFORE INSERT ON coupons
    BEGIN
        SELECT RAISE(ABORT, 'End date must be after start date')
        WHERE NEW.end_date IS NOT NULL AND NEW.end_date <= NEW.start_date;
    END;

CREATE TRIGGER chk_coupons_end_date_after_start_update
    BEFORE UPDATE ON coupons
    BEGIN
        SELECT RAISE(ABORT, 'End date must be after start date')
        WHERE NEW.end_date IS NOT NULL AND NEW.end_date <= NEW.start_date;
    END;

CREATE UNIQUE INDEX uq_coupons_code ON coupons(code);

CREATE INDEX idx_coupons_is_active ON coupons(is_active);
CREATE INDEX idx_coupons_end_date ON coupons(end_date);

COMMIT;
