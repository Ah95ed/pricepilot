-- ========================================================
-- Migration 017: Create Orders Table
-- ========================================================
-- Purpose: Completed purchase orders
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    user_id INTEGER NOT NULL,
    branch_id INTEGER NOT NULL,
    order_number TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',
    total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    notes TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP
);

CREATE TRIGGER fk_orders_user_check
    BEFORE INSERT ON orders
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER fk_orders_user_check_update
    BEFORE UPDATE ON orders
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER fk_orders_branch_check
    BEFORE INSERT ON orders
    BEGIN
        SELECT RAISE(ABORT, 'Branch does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM branches WHERE id = NEW.branch_id);
    END;

CREATE TRIGGER fk_orders_branch_check_update
    BEFORE UPDATE ON orders
    BEGIN
        SELECT RAISE(ABORT, 'Branch does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM branches WHERE id = NEW.branch_id);
    END;

CREATE TRIGGER chk_orders_order_number_not_empty
    BEFORE INSERT ON orders
    BEGIN
        SELECT RAISE(ABORT, 'Order number cannot be empty')
        WHERE NEW.order_number = '' OR NEW.order_number IS NULL;
    END;

CREATE TRIGGER chk_orders_order_number_not_empty_update
    BEFORE UPDATE ON orders
    BEGIN
        SELECT RAISE(ABORT, 'Order number cannot be empty')
        WHERE NEW.order_number = '' OR NEW.order_number IS NULL;
    END;

CREATE TRIGGER chk_orders_status_valid
    BEFORE INSERT ON orders
    BEGIN
        SELECT RAISE(ABORT, 'Order status must be pending, confirmed, processing, ready, completed, or cancelled')
        WHERE NEW.status NOT IN ('pending', 'confirmed', 'processing', 'ready', 'completed', 'cancelled');
    END;

CREATE TRIGGER chk_orders_status_valid_update
    BEFORE UPDATE ON orders
    BEGIN
        SELECT RAISE(ABORT, 'Order status must be pending, confirmed, processing, ready, completed, or cancelled')
        WHERE NEW.status NOT IN ('pending', 'confirmed', 'processing', 'ready', 'completed', 'cancelled');
    END;

CREATE TRIGGER chk_orders_total_amount_non_negative
    BEFORE INSERT ON orders
    BEGIN
        SELECT RAISE(ABORT, 'Total amount cannot be negative')
        WHERE NEW.total_amount < 0;
    END;

CREATE TRIGGER chk_orders_total_amount_non_negative_update
    BEFORE UPDATE ON orders
    BEGIN
        SELECT RAISE(ABORT, 'Total amount cannot be negative')
        WHERE NEW.total_amount < 0;
    END;

CREATE UNIQUE INDEX uq_orders_order_number ON orders(order_number);

CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_orders_branch_id ON orders(branch_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_order_number ON orders(order_number);
CREATE INDEX idx_orders_created_at ON orders(created_at);
CREATE INDEX idx_orders_user_status ON orders(user_id, status);

COMMIT;
