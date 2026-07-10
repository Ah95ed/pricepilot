-- ========================================================
-- Migration 018: Create Order_Items Table (IMMUTABLE)
-- ========================================================
-- Purpose: Items in completed orders (immutable transaction record)
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE order_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    market_product_id INTEGER,
    quantity INTEGER NOT NULL DEFAULT 1,
    price DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER fk_order_items_order_check
    BEFORE INSERT ON order_items
    BEGIN
        SELECT RAISE(ABORT, 'Order does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM orders WHERE id = NEW.order_id);
    END;

CREATE TRIGGER fk_order_items_product_check
    BEFORE INSERT ON order_items
    BEGIN
        SELECT RAISE(ABORT, 'Product does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM products WHERE id = NEW.product_id);
    END;

CREATE TRIGGER fk_order_items_market_product_check
    BEFORE INSERT ON order_items
    WHEN NEW.market_product_id IS NOT NULL
    BEGIN
        SELECT RAISE(ABORT, 'Market product does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM market_products WHERE id = NEW.market_product_id);
    END;

CREATE TRIGGER chk_order_items_quantity_positive
    BEFORE INSERT ON order_items
    BEGIN
        SELECT RAISE(ABORT, 'Quantity must be positive')
        WHERE NEW.quantity <= 0;
    END;

CREATE TRIGGER chk_order_items_price_positive
    BEFORE INSERT ON order_items
    BEGIN
        SELECT RAISE(ABORT, 'Price must be positive')
        WHERE NEW.price <= 0;
    END;

CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product_id ON order_items(product_id);

COMMIT;
