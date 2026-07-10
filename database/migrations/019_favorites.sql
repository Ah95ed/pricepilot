-- ========================================================
-- Migration 019: Create Favorites Table
-- ========================================================
-- Purpose: User favorite products for easy access
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE favorites (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    user_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER fk_favorites_user_check
    BEFORE INSERT ON favorites
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER fk_favorites_product_check
    BEFORE INSERT ON favorites
    BEGIN
        SELECT RAISE(ABORT, 'Product does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM products WHERE id = NEW.product_id);
    END;

CREATE UNIQUE INDEX uq_favorites_user_product ON favorites(user_id, product_id);

CREATE INDEX idx_favorites_user_id ON favorites(user_id);
CREATE INDEX idx_favorites_product_id ON favorites(product_id);

COMMIT;
