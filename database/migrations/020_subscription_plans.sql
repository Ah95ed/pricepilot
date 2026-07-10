-- ========================================================
-- Migration 020: Create Subscription_Plans Table
-- ========================================================
-- Purpose: Available subscription tier definitions
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE subscription_plans (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    name TEXT NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL DEFAULT 0,
    duration_days INTEGER NOT NULL DEFAULT 30,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP
);

CREATE TRIGGER chk_subscription_plans_name_not_empty
    BEFORE INSERT ON subscription_plans
    BEGIN
        SELECT RAISE(ABORT, 'Plan name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_subscription_plans_name_not_empty_update
    BEFORE UPDATE ON subscription_plans
    BEGIN
        SELECT RAISE(ABORT, 'Plan name cannot be empty')
        WHERE NEW.name = '' OR NEW.name IS NULL;
    END;

CREATE TRIGGER chk_subscription_plans_price_non_negative
    BEFORE INSERT ON subscription_plans
    BEGIN
        SELECT RAISE(ABORT, 'Plan price cannot be negative')
        WHERE NEW.price < 0;
    END;

CREATE TRIGGER chk_subscription_plans_price_non_negative_update
    BEFORE UPDATE ON subscription_plans
    BEGIN
        SELECT RAISE(ABORT, 'Plan price cannot be negative')
        WHERE NEW.price < 0;
    END;

CREATE TRIGGER chk_subscription_plans_duration_positive
    BEFORE INSERT ON subscription_plans
    BEGIN
        SELECT RAISE(ABORT, 'Plan duration must be positive')
        WHERE NEW.duration_days <= 0;
    END;

CREATE TRIGGER chk_subscription_plans_duration_positive_update
    BEFORE UPDATE ON subscription_plans
    BEGIN
        SELECT RAISE(ABORT, 'Plan duration must be positive')
        WHERE NEW.duration_days <= 0;
    END;

CREATE UNIQUE INDEX uq_subscription_plans_name ON subscription_plans(name);

CREATE INDEX idx_subscription_plans_is_active ON subscription_plans(is_active);

COMMIT;
