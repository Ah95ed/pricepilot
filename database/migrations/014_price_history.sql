-- ========================================================
-- Migration 014: Create Price_History Table (IMMUTABLE LOG)
-- ========================================================
-- Purpose: Append-only price change audit trail
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE price_history (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    market_product_id INTEGER NOT NULL,
    old_price DECIMAL(10, 2),
    new_price DECIMAL(10, 2) NOT NULL,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by INTEGER,
    reason TEXT
);

CREATE TRIGGER fk_price_history_market_product_check
    BEFORE INSERT ON price_history
    BEGIN
        SELECT RAISE(ABORT, 'Market product does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM market_products WHERE id = NEW.market_product_id);
    END;

CREATE TRIGGER fk_price_history_user_check
    BEFORE INSERT ON price_history
    WHEN NEW.changed_by IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.changed_by);
    END;

CREATE TRIGGER chk_price_history_new_price_positive
    BEFORE INSERT ON price_history
    BEGIN
        SELECT RAISE(ABORT, 'New price must be positive')
        WHERE NEW.new_price <= 0;
    END;

CREATE TRIGGER chk_price_history_old_price_positive
    BEFORE INSERT ON price_history
    BEGIN
        SELECT RAISE(ABORT, 'Old price must be positive if provided')
        WHERE NEW.old_price IS NOT NULL AND NEW.old_price <= 0;
    END;

CREATE INDEX idx_price_history_market_product_id ON price_history(market_product_id);
CREATE INDEX idx_price_history_changed_at ON price_history(changed_at);
CREATE INDEX idx_price_history_market_product_changed_at ON price_history(market_product_id, changed_at);

COMMIT;
