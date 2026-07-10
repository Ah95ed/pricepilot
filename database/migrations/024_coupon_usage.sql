-- ========================================================
-- Migration 024: Create Coupon_Usage Table (IMMUTABLE LOG)
-- ========================================================
-- Purpose: Immutable log of coupon redemptions
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE coupon_usage (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    coupon_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,
    order_id INTEGER,
    used_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER fk_coupon_usage_coupon_check
    BEFORE INSERT ON coupon_usage
    BEGIN
        SELECT RAISE(ABORT, 'Coupon does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM coupons WHERE id = NEW.coupon_id);
    END;

CREATE TRIGGER fk_coupon_usage_user_check
    BEFORE INSERT ON coupon_usage
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER fk_coupon_usage_order_check
    BEFORE INSERT ON coupon_usage
    WHEN NEW.order_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'Order does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM orders WHERE id = NEW.order_id);
    END;

CREATE INDEX idx_coupon_usage_coupon_id ON coupon_usage(coupon_id);
CREATE INDEX idx_coupon_usage_user_id ON coupon_usage(user_id);
CREATE INDEX idx_coupon_usage_used_at ON coupon_usage(used_at);
CREATE INDEX idx_coupon_usage_coupon_user ON coupon_usage(coupon_id, user_id);

COMMIT;
