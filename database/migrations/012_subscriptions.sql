-- Migration 012: Subscriptions Module
-- Purpose: Create subscription plans, subscriptions, payment methods, and payment tracking tables
-- Tables: subscription_plans, subscriptions, payment_methods, payment_transactions, payment_attempts, payment_webhooks
-- Scope: Complete subscription and financial management (immutable records, audit-safe)

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: subscription_plans
-- ============================================================================
-- Reference table for subscription plan definitions
-- Defines all available subscription tiers and their features
--
-- RESPONSIBILITY:
--   - Define subscription plans
--   - Store plan pricing and duration
--   - Store plan limits (branches, users, features)
--   - Maintain plan metadata
--
-- NOT RESPONSIBLE FOR:
--   - User subscriptions (stored in subscriptions table)
--   - Payment transactions (stored in payment_transactions)
--   - User or supermarket data
--
-- DESIGN PRINCIPLE:
--   - Plans are immutable reference data
--   - Once created, never modified (except to mark as archived)
--   - Defines access levels and feature limits
--
-- PLANS:
--   - Free: Trial/freemium plan (limited features, 1 branch max)
--   - Basic: Entry-level paid plan (small supermarket)
--   - Pro: Mid-tier plan (medium supermarket)
--   - Enterprise: High-tier plan (large chain/custom)
--   - Custom: Custom plan for special deals (future)
--
-- USE CASES:
--   - "Get all available plans"
--   - "What features does Pro plan have?"
--   - "What's the price for annual billing?"

CREATE TABLE subscription_plans (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- PLAN INFORMATION
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    
    -- PRICING
    price_monthly DECIMAL(10, 2) NOT NULL,
    price_annual DECIMAL(10, 2),
    currency TEXT NOT NULL DEFAULT 'USD',
    
    -- DURATION
    billing_cycle TEXT NOT NULL,
    
    -- FEATURE LIMITS
    max_branches INTEGER NOT NULL DEFAULT 1,
    max_users INTEGER NOT NULL DEFAULT 5,
    
    -- FEATURES
    is_active BOOLEAN NOT NULL DEFAULT true,
    has_api_access BOOLEAN NOT NULL DEFAULT false,
    has_advanced_analytics BOOLEAN NOT NULL DEFAULT false,
    has_priority_support BOOLEAN NOT NULL DEFAULT false,
    
    -- TRIAL SUPPORT
    trial_days INTEGER,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    archived_at TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_subscription_plans_name_not_empty CHECK (name != '' AND length(name) <= 100),
    CONSTRAINT chk_subscription_plans_price_monthly CHECK (price_monthly >= 0),
    CONSTRAINT chk_subscription_plans_price_annual CHECK (price_annual IS NULL OR price_annual >= 0),
    CONSTRAINT chk_subscription_plans_currency CHECK (currency != '' AND length(currency) = 3),
    CONSTRAINT chk_subscription_plans_billing_cycle CHECK (billing_cycle IN ('monthly', 'annual', 'free')),
    CONSTRAINT chk_subscription_plans_max_branches CHECK (max_branches > 0),
    CONSTRAINT chk_subscription_plans_max_users CHECK (max_users > 0),
    CONSTRAINT chk_subscription_plans_trial_days CHECK (trial_days IS NULL OR trial_days > 0)
);

-- CRITICAL INDEXES
CREATE UNIQUE INDEX idx_subscription_plans_name ON subscription_plans(name);

-- STATUS
CREATE INDEX idx_subscription_plans_is_active ON subscription_plans(is_active);

-- ============================================================================
-- TABLE: subscriptions
-- ============================================================================
-- Active subscriptions for supermarkets
-- One active subscription per supermarket (1:1 relationship)
--
-- RESPONSIBILITY:
--   - Store current subscription for each supermarket
--   - Track subscription lifecycle (dates, status)
--   - Store auto-renewal preference
--   - Link to subscription plan
--
-- NOT RESPONSIBLE FOR:
--   - Payment records (stored in payment_transactions)
--   - Payment history (stored in payment_attempts)
--   - Webhooks (stored in payment_webhooks)
--
-- DESIGN PRINCIPLE:
--   - One active subscription per supermarket
--   - Status tracks lifecycle: trial → active → expiring → expired → cancelled
--   - Auto-renewal preference determines post-expiry behavior
--   - Immutable after payment confirmation
--
-- SUBSCRIPTION STATUS:
--   - trial: Free trial period (if applicable)
--   - active: Valid paid subscription
--   - expiring: Within 7 days of expiration
--   - expired: Subscription ended
--   - cancelled: User cancelled subscription
--   - failed: Payment failed (temporary state)
--
-- RELATIONSHIPS:
--   - Many Subscriptions → One Supermarket (1:* from supermarket side)
--   - Many Subscriptions → One Plan
--
-- USE CASES:
--   - "Get current subscription for supermarket"
--   - "Check subscription status"
--   - "Verify subscription is active"
--   - "Get renewal date"
--   - "Check if auto-renewing"

CREATE TABLE subscriptions (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- LINK TO SUPERMARKET
    supermarket_id INTEGER NOT NULL UNIQUE,
    
    -- LINK TO PLAN
    subscription_plan_id INTEGER NOT NULL,
    
    -- SUBSCRIPTION DATES
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP NOT NULL,
    next_renewal_date TIMESTAMP,
    
    -- AUTO RENEWAL
    auto_renew BOOLEAN NOT NULL DEFAULT true,
    
    -- SUBSCRIPTION STATUS
    status TEXT NOT NULL DEFAULT 'active',
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_subscriptions_supermarket FOREIGN KEY (supermarket_id) REFERENCES supermarkets(id) ON DELETE CASCADE,
    CONSTRAINT fk_subscriptions_plan FOREIGN KEY (subscription_plan_id) REFERENCES subscription_plans(id) ON DELETE RESTRICT,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_subscriptions_dates CHECK (start_date <= end_date),
    CONSTRAINT chk_subscriptions_status CHECK (status IN ('trial', 'active', 'expiring', 'expired', 'cancelled', 'failed'))
);

-- CRITICAL INDEXES
CREATE UNIQUE INDEX idx_subscriptions_supermarket_id ON subscriptions(supermarket_id);

-- PLAN LOOKUP
CREATE INDEX idx_subscriptions_plan_id ON subscriptions(subscription_plan_id);

-- STATUS TRACKING
CREATE INDEX idx_subscriptions_status ON subscriptions(status);

-- RENEWAL TRACKING
CREATE INDEX idx_subscriptions_end_date ON subscriptions(end_date);
CREATE INDEX idx_subscriptions_next_renewal_date ON subscriptions(next_renewal_date) WHERE next_renewal_date IS NOT NULL;

-- ============================================================================
-- TABLE: payment_methods
-- ============================================================================
-- Reference table for payment method types
-- Defines all supported payment methods
--
-- RESPONSIBILITY:
--   - Define payment method types
--   - Store payment method metadata
--   - Track supported methods
--
-- USE CASES:
--   - "What payment methods are supported?"
--   - "Is this method active?"

CREATE TABLE payment_methods (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- METHOD INFORMATION
    name TEXT NOT NULL UNIQUE,
    code TEXT NOT NULL UNIQUE,
    description TEXT,
    
    -- STATUS
    is_active BOOLEAN NOT NULL DEFAULT true,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_payment_methods_name_not_empty CHECK (name != '' AND length(name) <= 100),
    CONSTRAINT chk_payment_methods_code_not_empty CHECK (code != '' AND length(code) <= 50)
);

-- CRITICAL INDEXES
CREATE UNIQUE INDEX idx_payment_methods_name ON payment_methods(name);
CREATE UNIQUE INDEX idx_payment_methods_code ON payment_methods(code);
CREATE INDEX idx_payment_methods_is_active ON payment_methods(is_active);

-- ============================================================================
-- TABLE: payment_transactions
-- ============================================================================
-- Immutable payment transaction records
-- Final transaction state for each payment attempt
--
-- RESPONSIBILITY:
--   - Store final payment transaction records
--   - Track transaction details (amount, currency, method)
--   - Store payment gateway reference
--   - Maintain audit trail
--   - Link to subscription
--
-- NOT RESPONSIBLE FOR:
--   - Payment attempts (stored in payment_attempts)
--   - Webhooks (stored in payment_webhooks)
--   - Supermarket or plan data
--
-- DESIGN PRINCIPLE:
--   - Transactions are immutable (no updates after creation)
--   - Never deleted (complete financial history)
--   - Status transitions: pending → processing → success/failed
--   - Gateway reference for traceability
--   - One transaction per payment attempt (1:1 initially, then 1:* via attempts)
--
-- TRANSACTION STATUS:
--   - pending: Payment initiated, awaiting gateway response
--   - processing: Payment being processed by gateway
--   - success: Payment completed successfully
--   - failed: Payment failed (permanent)
--   - refunded: Payment refunded (future)
--
-- RELATIONSHIPS:
--   - Many Transactions → One Supermarket (via subscription)
--   - Many Transactions → One Payment Method
--   - Many Transactions → One Subscription (initiating transaction)
--   - Many Transactions → Many Attempts (1:* for retries)
--
-- USE CASES:
--   - "Get transaction history for supermarket"
--   - "Look up transaction by ID"
--   - "Search transactions by status"
--   - "Generate financial reports"
//   - "Verify payment"

CREATE TABLE payment_transactions (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- TRANSACTION IDENTIFIER
    transaction_number TEXT NOT NULL UNIQUE,
    
    -- LINKS
    supermarket_id INTEGER NOT NULL,
    subscription_id INTEGER NOT NULL,
    payment_method_id INTEGER NOT NULL,
    
    -- PAYMENT DETAILS
    amount DECIMAL(12, 2) NOT NULL,
    currency TEXT NOT NULL DEFAULT 'USD',
    
    -- PAYMENT GATEWAY
    gateway_transaction_id TEXT,
    gateway_reference TEXT,
    
    -- TRANSACTION STATUS
    status TEXT NOT NULL DEFAULT 'pending',
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    confirmed_at TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT fk_payment_transactions_supermarket FOREIGN KEY (supermarket_id) REFERENCES supermarkets(id) ON DELETE RESTRICT,
    CONSTRAINT fk_payment_transactions_subscription FOREIGN KEY (subscription_id) REFERENCES subscriptions(id) ON DELETE RESTRICT,
    CONSTRAINT fk_payment_transactions_method FOREIGN KEY (payment_method_id) REFERENCES payment_methods(id) ON DELETE RESTRICT,
    
    CONSTRAINT chk_payment_transactions_number_not_empty CHECK (transaction_number != '' AND length(transaction_number) <= 50),
    CONSTRAINT chk_payment_transactions_amount CHECK (amount > 0),
    CONSTRAINT chk_payment_transactions_currency CHECK (currency != '' AND length(currency) = 3),
    CONSTRAINT chk_payment_transactions_status CHECK (status IN ('pending', 'processing', 'success', 'failed', 'refunded')),
    CONSTRAINT chk_payment_transactions_gateway_id CHECK (gateway_transaction_id IS NULL OR length(gateway_transaction_id) <= 100),
    CONSTRAINT chk_payment_transactions_confirmed_at CHECK (
        (status IN ('success', 'refunded') AND confirmed_at IS NOT NULL) OR
        (status NOT IN ('success', 'refunded') AND confirmed_at IS NULL)
    )
);

-- CRITICAL INDEXES
CREATE UNIQUE INDEX idx_payment_transactions_number ON payment_transactions(transaction_number);

-- LOOKUP
CREATE INDEX idx_payment_transactions_supermarket_id ON payment_transactions(supermarket_id);
CREATE INDEX idx_payment_transactions_subscription_id ON payment_transactions(subscription_id);
CREATE INDEX idx_payment_transactions_payment_method_id ON payment_transactions(payment_method_id);

-- STATUS
CREATE INDEX idx_payment_transactions_status ON payment_transactions(status);

-- GATEWAY REFERENCE
CREATE INDEX idx_payment_transactions_gateway_transaction_id ON payment_transactions(gateway_transaction_id) WHERE gateway_transaction_id IS NOT NULL;

-- TIME-BASED
CREATE INDEX idx_payment_transactions_created_at ON payment_transactions(created_at DESC);

-- COMPOSITE: Supermarket's recent transactions
CREATE INDEX idx_payment_transactions_supermarket_created ON payment_transactions(supermarket_id, created_at DESC);

-- ============================================================================
-- TABLE: payment_attempts
-- ============================================================================
-- Immutable log of all payment attempts
-- Preserves user intent even during network failures
--
-- RESPONSIBILITY:
--   - Record every payment attempt (success/fail/pending/timeout)
--   - Preserve intent during network failures
--   - Maintain complete history for auditing
--   - Track retry attempts
--   - Store error details
--
-- NOT RESPONSIBLE FOR:
--   - Final transaction state (stored in payment_transactions)
--   - Webhooks (stored in payment_webhooks)
--
-- DESIGN PRINCIPLE:
--   - Attempts are immutable (never updated or deleted)
--   - Complete history of all payment attempts
--   - Preserves user rights even if payment fails
--   - Foundation for subscription renewal
--   - Separate from webhooks (attempt is local, webhook is gateway response)
--
-- ATTEMPT STATUS:
--   - initiated: Request sent to gateway
--   - pending: Awaiting gateway response
--   - success: Gateway confirmed success
--   - failed: Gateway returned error
//   - timeout: No response from gateway
//   - retry_scheduled: Waiting for retry attempt
--
-- RELATIONSHIPS:
--   - Many Attempts → One Transaction
//
// USE CASES:
--   - "Get all attempts for transaction"
--   - "Why did payment fail?"
--   - "How many retries?"
--   - "What was the network issue?"

CREATE TABLE payment_attempts (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- LINK TO TRANSACTION
    payment_transaction_id INTEGER NOT NULL,
    
    -- ATTEMPT DETAILS
    attempt_number INTEGER NOT NULL,
    status TEXT NOT NULL,
    error_code TEXT,
    error_message TEXT,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_payment_attempts_transaction FOREIGN KEY (payment_transaction_id) REFERENCES payment_transactions(id) ON DELETE CASCADE,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_payment_attempts_attempt_number CHECK (attempt_number > 0),
    CONSTRAINT chk_payment_attempts_status CHECK (status IN ('initiated', 'pending', 'success', 'failed', 'timeout', 'retry_scheduled')),
    CONSTRAINT chk_payment_attempts_error_code CHECK (error_code IS NULL OR length(error_code) <= 50),
    CONSTRAINT chk_payment_attempts_error_message CHECK (error_message IS NULL OR length(error_message) <= 500)
);

-- LOOKUP
CREATE INDEX idx_payment_attempts_transaction_id ON payment_attempts(payment_transaction_id);

-- STATUS
CREATE INDEX idx_payment_attempts_status ON payment_attempts(status);

-- TIME-BASED
CREATE INDEX idx_payment_attempts_created_at ON payment_attempts(created_at DESC);

-- COMPOSITE: All attempts for a transaction
CREATE INDEX idx_payment_attempts_transaction_number ON payment_attempts(payment_transaction_id, attempt_number);

-- ============================================================================
-- TABLE: payment_webhooks
-- ============================================================================
-- Immutable log of all webhook calls from payment gateway
-- Ensures synchronization with payment provider
--
-- RESPONSIBILITY:
--   - Record every webhook from payment gateway
--   - Preserve webhook payload for verification
--   - Track webhook status (processed/verified)
--   - Maintain idempotency
--
-- NOT RESPONSIBLE FOR:
--   - Processing webhooks (done in application layer)
--   - Updating transactions (application layer responsibility)
--
-- DESIGN PRINCIPLE:
--   - Webhooks are immutable (never updated or deleted)
--   - Complete history of all gateway events
--   - Foundation for eventual consistency
--   - Allows replay for debugging
--   - Separate from attempts (attempt is local, webhook is gateway)
--
-- WEBHOOK STATUS:
--   - received: Webhook received from gateway
--   - verified: Signature verified
//   - processed: Subscription/transaction updated
--   - failed: Webhook processing failed
--   - duplicate: Duplicate webhook (idempotency)
--
-- USE CASES:
--   - "Verify webhook authenticity"
--   - "Replay webhook for debugging"
--   - "Audit payment gateway communication"
//   - "Detect missing webhooks"

CREATE TABLE payment_webhooks (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- LINK TO TRANSACTION (optional, may be null for non-payment events)
    payment_transaction_id INTEGER,
    
    -- WEBHOOK DATA
    event_type TEXT NOT NULL,
    webhook_id TEXT,
    payload_json TEXT NOT NULL,
    signature TEXT,
    
    -- STATUS
    status TEXT NOT NULL DEFAULT 'received',
    processed_at TIMESTAMP,
    error_message TEXT,
    
    -- IDEMPOTENCY
    idempotency_key TEXT,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_payment_webhooks_transaction FOREIGN KEY (payment_transaction_id) REFERENCES payment_transactions(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_payment_webhooks_event_type_not_empty CHECK (event_type != '' AND length(event_type) <= 100),
    CONSTRAINT chk_payment_webhooks_webhook_id CHECK (webhook_id IS NULL OR length(webhook_id) <= 100),
    CONSTRAINT chk_payment_webhooks_status CHECK (status IN ('received', 'verified', 'processed', 'failed', 'duplicate')),
    CONSTRAINT chk_payment_webhooks_payload CHECK (payload_json != '' AND length(payload_json) <= 5000),
    CONSTRAINT chk_payment_webhooks_signature CHECK (signature IS NULL OR length(signature) <= 500),
    CONSTRAINT chk_payment_webhooks_idempotency_key CHECK (idempotency_key IS NULL OR length(idempotency_key) <= 100)
);

-- LOOKUP
CREATE INDEX idx_payment_webhooks_transaction_id ON payment_webhooks(payment_transaction_id) WHERE payment_transaction_id IS NOT NULL;

-- EVENT TYPE
CREATE INDEX idx_payment_webhooks_event_type ON payment_webhooks(event_type);

-- IDEMPOTENCY
CREATE UNIQUE INDEX idx_payment_webhooks_idempotency_key ON payment_webhooks(idempotency_key) WHERE idempotency_key IS NOT NULL;

-- STATUS
CREATE INDEX idx_payment_webhooks_status ON payment_webhooks(status);

-- TIME-BASED
CREATE INDEX idx_payment_webhooks_created_at ON payment_webhooks(created_at DESC);

-- COMPOSITE: Unprocessed webhooks (for background job)
CREATE INDEX idx_payment_webhooks_pending ON payment_webhooks(status, created_at) WHERE status IN ('received', 'failed');

-- ============================================================================
-- TRIGGERS: Auto-update timestamps
-- ============================================================================

CREATE TRIGGER trig_subscription_plans_on_update
AFTER UPDATE ON subscription_plans
FOR EACH ROW
BEGIN
    UPDATE subscription_plans SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_subscriptions_on_update
AFTER UPDATE ON subscriptions
FOR EACH ROW
BEGIN
    UPDATE subscriptions SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_payment_methods_on_update
AFTER UPDATE ON payment_methods
FOR EACH ROW
BEGIN
    UPDATE payment_methods SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

COMMIT;

-- End of Migration 012
