-- ========================================================
-- Migration 013: Create Market_Products Table (CRITICAL)
-- ========================================================
-- Purpose: Product-branch pricing (HEART OF PRICE COMPARISON)
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE market_products (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    product_id INTEGER NOT NULL,
    branch_id INTEGER NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    stock_quantity INTEGER DEFAULT 0,
    is_available BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP
);

CREATE TRIGGER fk_market_products_product_check
    BEFORE INSERT ON market_products
    BEGIN
        SELECT RAISE(ABORT, 'Product does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM products WHERE id = NEW.product_id);
    END;

CREATE TRIGGER fk_market_products_product_check_update
    BEFORE UPDATE ON market_products
    BEGIN
        SELECT RAISE(ABORT, 'Product does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM products WHERE id = NEW.product_id);
    END;

CREATE TRIGGER fk_market_products_branch_check
    BEFORE INSERT ON market_products
    BEGIN
        SELECT RAISE(ABORT, 'Branch does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM branches WHERE id = NEW.branch_id);
    END;

CREATE TRIGGER fk_market_products_branch_check_update
    BEFORE UPDATE ON market_products
    BEGIN
        SELECT RAISE(ABORT, 'Branch does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM branches WHERE id = NEW.branch_id);
    END;

CREATE TRIGGER chk_market_products_price_positive
    BEFORE INSERT ON market_products
    BEGIN
        SELECT RAISE(ABORT, 'Product price must be positive')
        WHERE NEW.price <= 0;
    END;

CREATE TRIGGER chk_market_products_price_positive_update
    BEFORE UPDATE ON market_products
    BEGIN
        SELECT RAISE(ABORT, 'Product price must be positive')
        WHERE NEW.price <= 0;
    END;

CREATE TRIGGER chk_market_products_stock_non_negative
    BEFORE INSERT ON market_products
    BEGIN
        SELECT RAISE(ABORT, 'Stock quantity cannot be negative')
        WHERE NEW.stock_quantity < 0;
    END;

CREATE TRIGGER chk_market_products_stock_non_negative_update
    BEFORE UPDATE ON market_products
    BEGIN
        SELECT RAISE(ABORT, 'Stock quantity cannot be negative')
        WHERE NEW.stock_quantity < 0;
    END;

CREATE UNIQUE INDEX uq_market_products_unique ON market_products(product_id, branch_id);

CREATE INDEX idx_market_products_product_id ON market_products(product_id);
CREATE INDEX idx_market_products_branch_id ON market_products(branch_id);
CREATE INDEX idx_market_products_price ON market_products(price);
CREATE INDEX idx_market_products_is_available ON market_products(is_available);
CREATE INDEX idx_market_products_branch_is_available ON market_products(branch_id, is_available);

COMMIT;
