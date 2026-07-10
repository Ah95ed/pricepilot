-- ========================================================
-- Migration 021: Create Subscriptions Table
-- ========================================================
-- Purpose: User subscription records
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE subscriptions (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    user_id INTEGER NOT NULL,
    subscription_plan_id INTEGER NOT NULL,
    status TEXT NOT NULL DEFAULT 'active',
    start_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    end_date TIMESTAMP,
    cancelled_at TIMESTAMP,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP
);

CREATE TRIGGER fk_subscriptions_user_check
    BEFORE INSERT ON subscriptions
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER fk_subscriptions_user_check_update
    BEFORE UPDATE ON subscriptions
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER fk_subscriptions_plan_check
    BEFORE INSERT ON subscriptions
    BEGIN
        SELECT RAISE(ABORT, 'Subscription plan does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM subscription_plans WHERE id = NEW.subscription_plan_id);
    END;

CREATE TRIGGER fk_subscriptions_plan_check_update
    BEFORE UPDATE ON subscriptions
    BEGIN
        SELECT RAISE(ABORT, 'Subscription plan does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM subscription_plans WHERE id = NEW.subscription_plan_id);
    END;

CREATE TRIGGER chk_subscriptions_status_valid
    BEFORE INSERT ON subscriptions
    BEGIN
        SELECT RAISE(ABORT, 'Subscription status must be active, cancelled, expired, or suspended')
        WHERE NEW.status NOT IN ('active', 'cancelled', 'expired', 'suspended');
    END;

CREATE TRIGGER chk_subscriptions_status_valid_update
    BEFORE UPDATE ON subscriptions
    BEGIN
        SELECT RAISE(ABORT, 'Subscription status must be active, cancelled, expired, or suspended')
        WHERE NEW.status NOT IN ('active', 'cancelled', 'expired', 'suspended');
    END;

CREATE TRIGGER chk_subscriptions_end_date_after_start
    BEFORE INSERT ON subscriptions
    BEGIN
        SELECT RAISE(ABORT, 'End date must be after start date')
        WHERE NEW.end_date IS NOT NULL AND NEW.end_date <= NEW.start_date;
    END;

CREATE TRIGGER chk_subscriptions_end_date_after_start_update
    BEFORE UPDATE ON subscriptions
    BEGIN
        SELECT RAISE(ABORT, 'End date must be after start date')
        WHERE NEW.end_date IS NOT NULL AND NEW.end_date <= NEW.start_date;
    END;

CREATE TRIGGER chk_subscriptions_cancelled_at_after_start
    BEFORE INSERT ON subscriptions
    BEGIN
        SELECT RAISE(ABORT, 'Cancelled date must be after start date')
        WHERE NEW.cancelled_at IS NOT NULL AND NEW.cancelled_at < NEW.start_date;
    END;

CREATE TRIGGER chk_subscriptions_cancelled_at_after_start_update
    BEFORE UPDATE ON subscriptions
    BEGIN
        SELECT RAISE(ABORT, 'Cancelled date must be after start date')
        WHERE NEW.cancelled_at IS NOT NULL AND NEW.cancelled_at < NEW.start_date;
    END;

CREATE INDEX idx_subscriptions_user_id ON subscriptions(user_id);
CREATE INDEX idx_subscriptions_plan_id ON subscriptions(subscription_plan_id);
CREATE INDEX idx_subscriptions_status ON subscriptions(status);
CREATE INDEX idx_subscriptions_user_status ON subscriptions(user_id, status);
CREATE INDEX idx_subscriptions_end_date ON subscriptions(end_date);

COMMIT;
