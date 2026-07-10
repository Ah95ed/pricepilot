-- Migration 013: Coupons & Promotions Module
-- Purpose: Create coupons, promotions, assignments, and redemption tracking tables
-- Tables: coupons, coupon_assignments, coupon_redemptions, promotions, promotion_products, promotion_supermarkets
-- Scope: Coupon and promotion campaign management (NO pricing logic execution)

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: coupons
-- ============================================================================
-- Coupon definitions - discount rules and terms
-- Defines all coupon codes available in the system
--
-- RESPONSIBILITY:
--   - Store coupon rules and terms
--   - Track usage count and limits
--   - Define discount parameters
--   - Store validity dates
--
-- NOT RESPONSIBLE FOR:
--   - Pricing calculations (handled by backend)
--   - User eligibility (stored in coupon_assignments)
--   - Coupon usage history (stored in coupon_redemptions)
--   - Product selection (handled by backend)
--
-- DESIGN PRINCIPLE:
--   - Coupons define RULES, not apply discounts
--   - Code is immutable and unique
--   - Status prevents usage of inactive coupons
--   - Usage limit enforced by backend
--   - Expiration prevents post-expiry modifications
--
-- DISCOUNT TYPES:
--   - percentage: Discount as percentage (e.g., 20%)
--   - fixed_amount: Discount as fixed amount (e.g., $5 off)
--   - free_shipping: Free shipping on order
--   - buy_one_get_one: BOGO deal
--
-- COUPON STATUS:
--   - active: Available for use
--   - inactive: Disabled but not deleted
//   - expired: Passed end_date (auto-managed)
--
-- USE CASES:
--   - "Validate coupon code"
--   - "Get coupon discount rules"
--   - "Check if coupon is active"
--   - "Get coupon usage count"
--   - "Apply coupon discount"

CREATE TABLE coupons (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- COUPON IDENTIFIER
    code TEXT NOT NULL UNIQUE,
    
    -- COUPON DETAILS
    name TEXT NOT NULL,
    description TEXT,
    
    -- DISCOUNT CONFIGURATION
    discount_type TEXT NOT NULL,
    discount_value DECIMAL(10, 2) NOT NULL,
    maximum_discount DECIMAL(10, 2),
    
    -- ORDER REQUIREMENTS
    minimum_order_amount DECIMAL(10, 2),
    
    -- VALIDITY DATES
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP NOT NULL,
    
    -- USAGE LIMITS
    usage_limit INTEGER,
    current_usage INTEGER NOT NULL DEFAULT 0,
    
    -- SCOPE: NULL means all
    product_id INTEGER,
    supermarket_id INTEGER,
    
    -- STATUS
    status TEXT NOT NULL DEFAULT 'active',
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_coupons_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL,
    CONSTRAINT fk_coupons_supermarket FOREIGN KEY (supermarket_id) REFERENCES supermarkets(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_coupons_code_not_empty CHECK (code != '' AND length(code) <= 50),
    CONSTRAINT chk_coupons_name_not_empty CHECK (name != '' AND length(name) <= 200),
    CONSTRAINT chk_coupons_discount_type CHECK (discount_type IN ('percentage', 'fixed_amount', 'free_shipping', 'buy_one_get_one')),
    CONSTRAINT chk_coupons_discount_value CHECK (discount_value > 0),
    CONSTRAINT chk_coupons_maximum_discount CHECK (maximum_discount IS NULL OR maximum_discount > 0),
    CONSTRAINT chk_coupons_minimum_order CHECK (minimum_order_amount IS NULL OR minimum_order_amount >= 0),
    CONSTRAINT chk_coupons_dates CHECK (start_date <= end_date),
    CONSTRAINT chk_coupons_usage_limit CHECK (usage_limit IS NULL OR usage_limit > 0),
    CONSTRAINT chk_coupons_current_usage CHECK (current_usage >= 0),
    CONSTRAINT chk_coupons_status CHECK (status IN ('active', 'inactive', 'expired'))
);

-- CRITICAL INDEXES
CREATE UNIQUE INDEX idx_coupons_code ON coupons(code);

-- STATUS
CREATE INDEX idx_coupons_status ON coupons(status);

-- DATES (for active coupons query)
CREATE INDEX idx_coupons_start_date ON coupons(start_date);
CREATE INDEX idx_coupons_end_date ON coupons(end_date);

-- LOOKUP
CREATE INDEX idx_coupons_product_id ON coupons(product_id) WHERE product_id IS NOT NULL;
CREATE INDEX idx_coupons_supermarket_id ON coupons(supermarket_id) WHERE supermarket_id IS NOT NULL;

-- COMPOSITE: Active valid coupons
CREATE INDEX idx_coupons_active_valid ON coupons(status, start_date, end_date) WHERE status IN ('active', 'inactive');

-- ============================================================================
-- TABLE: coupon_assignments
-- ============================================================================
-- Define who is eligible to use a coupon
-- Can be: all users, specific user, or user group
--
-- RESPONSIBILITY:
--   - Define coupon eligibility
--   - Track user assignments
--   - Support different assignment types
--
-- NOT RESPONSIBLE FOR:
--   - Coupon rules (stored in coupons table)
--   - Usage history (stored in coupon_redemptions)
--
-- DESIGN PRINCIPLE:
--   - Assignment type determines scope
--   - all_users: No record needed (implicit)
--   - specific_user: One record per user
//   - can be expanded for user groups/segments (future)
--
-- ASSIGNMENT TYPES:
--   - all_users: Available to everyone (NULL user_id)
--   - specific_user: Only this user (has user_id)
//   - vip_users: VIP tier (future)
--   - new_users: New users only (future)
--   - loyalty_tier: Based on loyalty level (future)
//
// USE CASES:
--   - "Is user eligible for this coupon?"
--   - "Get all coupons for user"
--   - "Check coupon assignment"

CREATE TABLE coupon_assignments (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIP
    coupon_id INTEGER NOT NULL,
    user_id INTEGER,
    
    -- ASSIGNMENT TYPE
    assignment_type TEXT NOT NULL DEFAULT 'all_users',
    
    -- VALIDITY
    is_active BOOLEAN NOT NULL DEFAULT true,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_coupon_assignments_coupon FOREIGN KEY (coupon_id) REFERENCES coupons(id) ON DELETE CASCADE,
    CONSTRAINT fk_coupon_assignments_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_coupon_assignments_type CHECK (assignment_type IN ('all_users', 'specific_user', 'vip_users', 'new_users', 'loyalty_tier')),
    CONSTRAINT chk_coupon_assignments_consistency CHECK (
        (assignment_type = 'all_users' AND user_id IS NULL) OR
        (assignment_type != 'all_users')
    )
);

-- LOOKUP
CREATE INDEX idx_coupon_assignments_coupon_id ON coupon_assignments(coupon_id);
CREATE INDEX idx_coupon_assignments_user_id ON coupon_assignments(user_id) WHERE user_id IS NOT NULL;

-- ASSIGNMENT TYPE
CREATE INDEX idx_coupon_assignments_type ON coupon_assignments(assignment_type);

-- STATUS
CREATE INDEX idx_coupon_assignments_is_active ON coupon_assignments(is_active);

-- COMPOSITE: Active assignments for user
CREATE INDEX idx_coupon_assignments_user_active ON coupon_assignments(user_id, is_active) WHERE user_id IS NOT NULL AND is_active = true;

-- ============================================================================
-- TABLE: coupon_redemptions
-- ============================================================================
-- Immutable log of coupon usage
// Records every redemption attempt (success/failure)
--
-- RESPONSIBILITY:
--   - Record every coupon usage
--   - Track redemption status
--   - Maintain audit trail
--   - Store order reference
//
// NOT RESPONSIBLE FOR:
--   - Applying discount (backend responsibility)
--   - Validating eligibility (stored in coupon_assignments)
--
-- DESIGN PRINCIPLE:
--   - Redemptions are immutable (never updated)
--   - Complete history of all attempts
--   - Status tracks outcome
--   - Reference links to order/transaction
//   - Foundation for analytics and fraud detection
//
-- REDEMPTION STATUS:
//   - pending: Redeemed but not yet confirmed
--   - success: Successfully applied
--   - failed: Validation failed
--   - reversed: Redemption reversed (refund/cancellation)
//
// USE CASES:
--   - "Show coupon usage history"
--   - "How many times used?"
--   - "Get order for redemption"
--   - "Track redemption status"

CREATE TABLE coupon_redemptions (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIPS
    coupon_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,
    
    -- REDEMPTION DETAILS
    status TEXT NOT NULL DEFAULT 'success',
    
    -- REFERENCE
    order_reference_id TEXT,
    cart_id INTEGER,
    
    -- DISCOUNT APPLIED
    discount_amount DECIMAL(10, 2),
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reversed_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_coupon_redemptions_coupon FOREIGN KEY (coupon_id) REFERENCES coupons(id) ON DELETE CASCADE,
    CONSTRAINT fk_coupon_redemptions_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_coupon_redemptions_cart FOREIGN KEY (cart_id) REFERENCES shopping_carts(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_coupon_redemptions_status CHECK (status IN ('pending', 'success', 'failed', 'reversed')),
    CONSTRAINT chk_coupon_redemptions_order_ref CHECK (order_reference_id IS NULL OR length(order_reference_id) <= 100),
    CONSTRAINT chk_coupon_redemptions_discount CHECK (discount_amount IS NULL OR discount_amount > 0)
);

-- LOOKUP
CREATE INDEX idx_coupon_redemptions_coupon_id ON coupon_redemptions(coupon_id);
CREATE INDEX idx_coupon_redemptions_user_id ON coupon_redemptions(user_id);

-- STATUS
CREATE INDEX idx_coupon_redemptions_status ON coupon_redemptions(status);

-- TIME-BASED
CREATE INDEX idx_coupon_redemptions_created_at ON coupon_redemptions(created_at DESC);

-- REFERENCE TRACKING
CREATE INDEX idx_coupon_redemptions_order_ref ON coupon_redemptions(order_reference_id) WHERE order_reference_id IS NOT NULL;

-- COMPOSITE: User's coupon usage
CREATE INDEX idx_coupon_redemptions_user_coupon ON coupon_redemptions(user_id, coupon_id);

-- COMPOSITE: Coupon usage count
CREATE INDEX idx_coupon_redemptions_coupon_created ON coupon_redemptions(coupon_id, created_at DESC);

-- ============================================================================
-- TABLE: promotions
-- ============================================================================
-- Marketing campaign/promotion definitions
// Broader than coupons - entire campaigns
--
-- RESPONSIBILITY:
--   - Define promotion campaigns
--   - Store campaign metadata
--   - Track validity dates
//   - Store campaign type
//
// USE CASES:
--   - "Get active promotions"
--   - "Show summer sale details"
--   - "List Ramadan offers"
//

CREATE TABLE promotions (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- PROMOTION DETAILS
    name TEXT NOT NULL,
    description TEXT,
    promotion_type TEXT NOT NULL,
    
    -- VALIDITY DATES
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP NOT NULL,
    
    -- STATUS
    is_active BOOLEAN NOT NULL DEFAULT true,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_promotions_name_not_empty CHECK (name != '' AND length(name) <= 200),
    CONSTRAINT chk_promotions_type_not_empty CHECK (promotion_type != '' AND length(promotion_type) <= 100),
    CONSTRAINT chk_promotions_dates CHECK (start_date <= end_date)
);

-- STATUS
CREATE INDEX idx_promotions_is_active ON promotions(is_active);

-- DATES (for active promotions)
CREATE INDEX idx_promotions_start_date ON promotions(start_date);
CREATE INDEX idx_promotions_end_date ON promotions(end_date);

-- TYPE (for filtering)
CREATE INDEX idx_promotions_type ON promotions(promotion_type);

-- ============================================================================
-- TABLE: promotion_products
-- ============================================================================
-- Link promotions to products (many-to-many)
//
// RESPONSIBILITY:
--   - Associate promotions with products
--   - Define product participation in promotion
--

CREATE TABLE promotion_products (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIPS
    promotion_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    
    -- UNIQUENESS
    -- Prevent duplicate promotion-product pairs
    -- (UNIQUE constraint below)
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_promotion_products_promotion FOREIGN KEY (promotion_id) REFERENCES promotions(id) ON DELETE CASCADE,
    CONSTRAINT fk_promotion_products_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    
    -- UNIQUE: Each promotion-product pair once
    CONSTRAINT uq_promotion_products UNIQUE (promotion_id, product_id)
);

-- LOOKUP
CREATE INDEX idx_promotion_products_promotion_id ON promotion_products(promotion_id);
CREATE INDEX idx_promotion_products_product_id ON promotion_products(product_id);

-- ============================================================================
-- TABLE: promotion_supermarkets
-- ============================================================================
-- Link promotions to supermarkets/branches (many-to-many)
//
// RESPONSIBILITY:
--   - Associate promotions with supermarkets
--   - Define supermarket participation in promotion
--

CREATE TABLE promotion_supermarkets (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIPS
    promotion_id INTEGER NOT NULL,
    supermarket_id INTEGER NOT NULL,
    
    -- UNIQUENESS
    -- (UNIQUE constraint below)
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_promotion_supermarkets_promotion FOREIGN KEY (promotion_id) REFERENCES promotions(id) ON DELETE CASCADE,
    CONSTRAINT fk_promotion_supermarkets_supermarket FOREIGN KEY (supermarket_id) REFERENCES supermarkets(id) ON DELETE CASCADE,
    
    -- UNIQUE: Each promotion-supermarket pair once
    CONSTRAINT uq_promotion_supermarkets UNIQUE (promotion_id, supermarket_id)
);

-- LOOKUP
CREATE INDEX idx_promotion_supermarkets_promotion_id ON promotion_supermarkets(promotion_id);
CREATE INDEX idx_promotion_supermarkets_supermarket_id ON promotion_supermarkets(supermarket_id);

-- ============================================================================
-- VALIDATION & BUSINESS RULES
-- ============================================================================
--
-- COUPON CREATION RULES:
--   1. Code must be unique and immutable
--   2. Code cannot be modified after creation
--   3. Discount type must be valid (percentage/fixed_amount/free_shipping/bogo)
--   4. Discount value must be positive
--   5. Start date must be <= end date
--   6. Usage limit optional (NULL means unlimited)
//   7. Current usage must be <= usage limit (backend check)
--   8. Status can be active/inactive/expired
//   9. Once expired (end_date passed), cannot modify
//
-- COUPON ELIGIBILITY RULES:
//   1. Check coupon status is active
//   2. Check current date within start_date and end_date
//   3. Check coupon_assignments for user eligibility
//   4. Check usage_limit not exceeded (if limit exists)
//   5. Check order minimum if required
--
-- COUPON REDEMPTION RULES:
//   1. Every redemption logged (success or failure)
//   2. Immutable record (never updated)
//   3. Status: pending → success/failed
//   4. References order/cart for traceability
//   5. Discount amount recorded for audit
//
-- PROMOTION RULES:
//   1. Broader campaigns than coupons
//   2. Can span multiple products
//   3. Can span multiple supermarkets
//   4. Status tracked (active/inactive)
//   5. Dates define validity period
//
-- QUERY PATTERNS:
//   1. Validate coupon:
//      SELECT * FROM coupons 
//      WHERE code = ? AND status = 'active' 
//      AND CURRENT_TIMESTAMP >= start_date 
//      AND CURRENT_TIMESTAMP <= end_date
--
//   2. Check user eligibility:
//      SELECT * FROM coupon_assignments 
//      WHERE coupon_id = ? 
//      AND (user_id IS NULL OR user_id = ?)
//      AND is_active = true
//
//   3. Get coupon usage count:
//      SELECT COUNT(*) FROM coupon_redemptions 
//      WHERE coupon_id = ? AND status = 'success'
--
//   4. Get active promotions:
//      SELECT * FROM promotions 
//      WHERE is_active = true 
//      AND CURRENT_TIMESTAMP >= start_date 
//      AND CURRENT_TIMESTAMP <= end_date
//
//   5. Get promotion products:
//      SELECT p.* FROM products p
//      JOIN promotion_products pp ON p.id = pp.product_id
//      WHERE pp.promotion_id = ?
//
-- SECURITY RULES:
//   1. Cannot modify coupon after end_date (expiration)
//   2. Cannot modify coupon after first usage
//   3. All redemptions immutable (no updates)
//   4. All changes logged in audit logs
//   5. Sensitive data in coupon_redemptions
//
-- PERFORMANCE:
//   1. Coupon code lookup CRITICAL (UNIQUE index)
//   2. Status filter for active coupons
//   3. Date range queries optimized (indexes)
//   4. Usage count aggregation (composite index)
//   5. User eligibility check (composite index)
//
-- FUTURE EXPANSION:
//   1. Referral coupons (referrer/referee tracking)
//   2. Birthday coupons (user DOB-based)
//   3. Location-based promotions (geo-targeting)
//   4. AI personalized coupons (ML recommendations)
//   5. Loyalty campaigns (tier-based promotions)
//   6. Seasonal promotions (auto-trigger by date)
//   7. Partner campaigns (collaborative offers)
//   8. A/B testing (variant promotions)
//   9. Gamification (achievement-based coupons)
//   10. Dynamic pricing (algorithm-driven)

-- ============================================================================
-- TRIGGERS: Auto-update timestamps
-- ============================================================================

CREATE TRIGGER trig_coupons_on_update
AFTER UPDATE ON coupons
FOR EACH ROW
BEGIN
    UPDATE coupons SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_coupon_assignments_on_update
AFTER UPDATE ON coupon_assignments
FOR EACH ROW
BEGIN
    UPDATE coupon_assignments SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_promotions_on_update
AFTER UPDATE ON promotions
FOR EACH ROW
BEGIN
    UPDATE promotions SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

COMMIT;

-- End of Migration 013
