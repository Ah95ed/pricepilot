-- ========================================================
-- Migration 022: Create Invoices Table
-- ========================================================
-- Purpose: Billing records for subscriptions
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE invoices (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    subscription_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,
    invoice_number TEXT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    payment_status TEXT NOT NULL DEFAULT 'pending',
    issued_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    paid_at TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP
);

CREATE TRIGGER fk_invoices_subscription_check
    BEFORE INSERT ON invoices
    BEGIN
        SELECT RAISE(ABORT, 'Subscription does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM subscriptions WHERE id = NEW.subscription_id);
    END;

CREATE TRIGGER fk_invoices_subscription_check_update
    BEFORE UPDATE ON invoices
    BEGIN
        SELECT RAISE(ABORT, 'Subscription does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM subscriptions WHERE id = NEW.subscription_id);
    END;

CREATE TRIGGER fk_invoices_user_check
    BEFORE INSERT ON invoices
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER fk_invoices_user_check_update
    BEFORE UPDATE ON invoices
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER chk_invoices_invoice_number_not_empty
    BEFORE INSERT ON invoices
    BEGIN
        SELECT RAISE(ABORT, 'Invoice number cannot be empty')
        WHERE NEW.invoice_number = '' OR NEW.invoice_number IS NULL;
    END;

CREATE TRIGGER chk_invoices_invoice_number_not_empty_update
    BEFORE UPDATE ON invoices
    BEGIN
        SELECT RAISE(ABORT, 'Invoice number cannot be empty')
        WHERE NEW.invoice_number = '' OR NEW.invoice_number IS NULL;
    END;

CREATE TRIGGER chk_invoices_amount_non_negative
    BEFORE INSERT ON invoices
    BEGIN
        SELECT RAISE(ABORT, 'Invoice amount cannot be negative')
        WHERE NEW.amount < 0;
    END;

CREATE TRIGGER chk_invoices_amount_non_negative_update
    BEFORE UPDATE ON invoices
    BEGIN
        SELECT RAISE(ABORT, 'Invoice amount cannot be negative')
        WHERE NEW.amount < 0;
    END;

CREATE TRIGGER chk_invoices_payment_status_valid
    BEFORE INSERT ON invoices
    BEGIN
        SELECT RAISE(ABORT, 'Payment status must be pending, paid, failed, cancelled, or refunded')
        WHERE NEW.payment_status NOT IN ('pending', 'paid', 'failed', 'cancelled', 'refunded');
    END;

CREATE TRIGGER chk_invoices_payment_status_valid_update
    BEFORE UPDATE ON invoices
    BEGIN
        SELECT RAISE(ABORT, 'Payment status must be pending, paid, failed, cancelled, or refunded')
        WHERE NEW.payment_status NOT IN ('pending', 'paid', 'failed', 'cancelled', 'refunded');
    END;

CREATE TRIGGER chk_invoices_paid_at_after_issued
    BEFORE INSERT ON invoices
    BEGIN
        SELECT RAISE(ABORT, 'Paid date must be after issued date')
        WHERE NEW.paid_at IS NOT NULL AND NEW.paid_at < NEW.issued_at;
    END;

CREATE TRIGGER chk_invoices_paid_at_after_issued_update
    BEFORE UPDATE ON invoices
    BEGIN
        SELECT RAISE(ABORT, 'Paid date must be after issued date')
        WHERE NEW.paid_at IS NOT NULL AND NEW.paid_at < NEW.issued_at;
    END;

CREATE UNIQUE INDEX uq_invoices_invoice_number ON invoices(invoice_number);

CREATE INDEX idx_invoices_subscription_id ON invoices(subscription_id);
CREATE INDEX idx_invoices_user_id ON invoices(user_id);
CREATE INDEX idx_invoices_payment_status ON invoices(payment_status);
CREATE INDEX idx_invoices_invoice_number ON invoices(invoice_number);
CREATE INDEX idx_invoices_issued_at ON invoices(issued_at);

COMMIT;
