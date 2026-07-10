-- ========================================================
-- Migration 016: Create Cart_Items Table
-- ========================================================
-- Purpose: Individual items in shopping carts
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE cart_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    cart_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    market_product_id INTEGER,
    quantity INTEGER NOT NULL DEFAULT 1,
    price DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP
);

CREATE TRIGGER fk_cart_items_cart_check
    BEFORE INSERT ON cart_items
    BEGIN
        SELECT RAISE(ABORT, 'Cart does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM carts WHERE id = NEW.cart_id);
    END;

CREATE TRIGGER fk_cart_items_cart_check_update
    BEFORE UPDATE ON cart_items
    BEGIN
        SELECT RAISE(ABORT, 'Cart does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM carts WHERE id = NEW.cart_id);
    END;

CREATE TRIGGER fk_cart_items_product_check
    BEFORE INSERT ON cart_items
    BEGIN
        SELECT RAISE(ABORT, 'Product does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM products WHERE id = NEW.product_id);
    END;

CREATE TRIGGER fk_cart_items_product_check_update
    BEFORE UPDATE ON cart_items
    BEGIN
        SELECT RAISE(ABORT, 'Product does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM products WHERE id = NEW.product_id);
    END;

CREATE TRIGGER fk_cart_items_market_product_check
    BEFORE INSERT ON cart_items
    WHEN NEW.market_product_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'Market product does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM market_products WHERE id = NEW.market_product_id);
    END;

CREATE TRIGGER fk_cart_items_market_product_check_update
    BEFORE UPDATE ON cart_items
    WHEN NEW.market_product_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'Market product does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM market_products WHERE id = NEW.market_product_id);
    END;

CREATE TRIGGER chk_cart_items_quantity_positive
    BEFORE INSERT ON cart_items
    BEGIN
        SELECT RAISE(ABORT, 'Quantity must be positive')
        WHERE NEW.quantity <= 0;
    END;

CREATE TRIGGER chk_cart_items_quantity_positive_update
    BEFORE UPDATE ON cart_items
    BEGIN
        SELECT RAISE(ABORT, 'Quantity must be positive')
        WHERE NEW.quantity <= 0;
    END;

CREATE TRIGGER chk_cart_items_price_positive
    BEFORE INSERT ON cart_items
    BEGIN
        SELECT RAISE(ABORT, 'Price must be positive')
        WHERE NEW.price <= 0;
    END;

CREATE TRIGGER chk_cart_items_price_positive_update
    BEFORE UPDATE ON cart_items
    BEGIN
        SELECT RAISE(ABORT, 'Price must be positive')
        WHERE NEW.price <= 0;
    END;

CREATE INDEX idx_cart_items_cart_id ON cart_items(cart_id);
CREATE INDEX idx_cart_items_product_id ON cart_items(product_id);
CREATE INDEX idx_cart_items_market_product_id ON cart_items(market_product_id);

COMMIT;
