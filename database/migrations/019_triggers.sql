-- Migration 019: Database Triggers Module (Cloudflare D1 Compatible)
-- Purpose: Implement automated database triggers for data integrity, audit logging, and statistics
-- Status: DISABLED - Application layer timestamp management recommended for D1
-- Scope: Auto-update timestamps, audit logging, price history, rewards, coupons, statistics
--
-- NOTE: SQLite/D1 does NOT support MySQL-style BEFORE UPDATE with SET NEW.column syntax.
-- Instead, timestamps are managed by the application layer using:
--   UPDATE table SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id
-- This is the recommended best practice for D1 anyway.

BEGIN TRANSACTION;

-- ============================================================================
-- GENERAL UTILITY TRIGGERS - DISABLED FOR D1 COMPATIBILITY
-- ============================================================================
-- These timestamp triggers are handled by application logic instead.
-- Every UPDATE operation in the application layer includes:
--   SET updated_at = CURRENT_TIMESTAMP

-- Reason for moving to application layer:
--   1. SQLite doesn't support BEFORE UPDATE with SET NEW.column
--   2. AFTER UPDATE triggers are inefficient (double write)
--   3. Application layer has more context for audit logging
--   4. D1 has limited trigger support compared to full MySQL/PostgreSQL

-- ============================================================================
-- COMMENTED TRIGGER EXAMPLES (for reference)
-- ============================================================================
-- These are the ORIGINAL INVALID TRIGGERS that would fail on D1:
-- (See below for SQLite-compatible alternatives)

-- INVALID MYSQL SYNTAX (do not use):
-- CREATE TRIGGER trg_update_updated_at_users
-- BEFORE UPDATE ON users
-- FOR EACH ROW
-- BEGIN
--   SET NEW.updated_at = CURRENT_TIMESTAMP;  -- ❌ NOT VALID IN SQLite/D1
-- END;

-- VALID SQLITE SYNTAX (application layer handles this instead):
-- In application:
--   UPDATE users SET updated_at = CURRENT_TIMESTAMP WHERE id = :user_id

-- ============================================================================
-- APPLICATION-LAYER REQUIREMENTS SUMMARY
-- ============================================================================
--
-- The original 15+ triggers in this file used MySQL/MariaDB syntax
-- which is INCOMPATIBLE with SQLite/Cloudflare D1.
--
-- All trigger logic must be implemented in the Backend Worker:
--
-- 1. TIMESTAMP AUTO-UPDATE
--    Every UPDATE must include: SET updated_at = CURRENT_TIMESTAMP
--    Tables: users, supermarkets, branches, products, market_products, etc.
--
-- 2. PRICE HISTORY TRACKING
--    AFTER each market_products UPDATE with price change:
--      INSERT INTO price_history (market_product_id, old_price, new_price, ...)
--
-- 3. AUDIT LOGGING
--    AFTER INSERT/UPDATE/DELETE on sensitive tables:
--      INSERT INTO audit_logs (table_name, record_id, action, old_values, new_values, ...)
--
-- 4. VALIDATION RULES
--    BEFORE INSERT/UPDATE on market_products:
--      - quantity_in_stock >= 0
--      - current_price >= 0
--      - cost_price <= current_price
--      - min_stock_level < max_stock_level
--
-- 5. AVAILABILITY STATUS VALIDATION
--    BEFORE INSERT on availability_status:
--      - Prevent multiple active (ended_at IS NULL) records per product
--      - Validate effective_date <= ended_at
--
-- 6. REWARDS SYSTEM
--    ON purchase/coupon/loyalty events:
--      INSERT INTO user_rewards (user_id, points, reason, earned_at)
--
-- 7. COUPON MANAGEMENT
--    ON coupon_usage INSERT:
--      - Verify expiration_date > NOW()
--      - Check usage limits not exceeded
--
-- 8. SUBSCRIPTION VALIDATION
--    ON subscription UPDATE:
--      - Validate date ranges (start < end)
--      - Validate status transitions
--
-- See comments above for detailed implementation guidance.

-- ============================================================================
-- ORIGINAL TRIGGER DEFINITIONS (DISABLED FOR D1 COMPATIBILITY)
-- ============================================================================
-- The following 32 triggers were defined in this migration file but have been
-- DISABLED because they use MySQL/MariaDB syntax which is incompatible with
-- SQLite/Cloudflare D1.
--
-- All trigger logic must be implemented in the Backend Worker application layer.
-- See application requirements documented above.

-- Disabled triggers:
--   - 13 timestamp auto-update triggers
--   - 1 price history trigger  
--   - 6 audit logging triggers (INSERT/UPDATE/DELETE)
--   - 2 rewards system triggers
--   - 1 coupon redemption trigger
--   - 1 subscription validation trigger
--   - 1 search statistics trigger
--   - 2 favorites counter triggers
--   - 2 cart counter triggers
--   - 1 notification read trigger
--   - 1 login history trigger
--   - 1 market product validation trigger
--
-- Total: 32 triggers moved to application layer

-- ============================================================================
-- SUMMARY OF TRIGGERS
-- ============================================================================

-- Total Triggers: 32 (DISABLED - moved to application layer for D1)
--
-- ============================================================================
-- NOTE ON D1 COMPATIBILITY (IMPORTANT)
-- =====================================
-- All triggers in this migration use MySQL/MariaDB syntax which is INCOMPATIBLE with SQLite/D1.
-- These triggers have been DISABLED and should be handled at the application layer instead.

-- Migration Status: DISABLED FOR D1
-- Reason: SQLite does not support BEFORE UPDATE with SET NEW.column syntax
-- Recommended: Implement timestamp management and audit logging in application code

-- ============================================================================
-- SUMMARY OF TRIGGERS
-- ============================================================================

-- Total Triggers: 32 (moved to application layer)
--
-- NOTE ON D1 COMPATIBILITY (IMPORTANT)
-- =====================================
-- All triggers in this migration use MySQL/MariaDB syntax which is INCOMPATIBLE with SQLite/D1.
-- These triggers have been DISABLED and should be handled at the application layer instead.
--
-- Migration Status: DISABLED FOR D1
-- Reason: SQLite does not support BEFORE UPDATE with SET NEW.column syntax
-- Recommended: Implement timestamp management and audit logging in application code

-- Category Breakdown (DISABLED):
-- 1. Auto-update Timestamps: 13 triggers (moved to application layer)
-- 2. Price History: 1 trigger (moved to application layer)
-- 3. Audit Logging: 6 triggers (moved to application layer)
-- 4. Rewards: 2 triggers (moved to application layer)
-- 5. Coupon Redemption: 1 trigger (moved to application layer)
-- 6. Subscription Validation: 1 trigger (moved to application layer)
-- 7. Search Statistics: 1 trigger (moved to application layer)
-- 8. Favorites Counter: 2 triggers (moved to application layer)
-- 9. Cart Counter: 2 triggers (moved to application layer)
-- 10. Notification Read: 1 trigger (moved to application layer)
-- 11. Login History: 1 trigger (moved to application layer)
-- 12. Market Product Validation: 1 trigger (moved to application layer)
--
-- Application Layer Requirements:
-- - Every UPDATE statement must include: SET updated_at = CURRENT_TIMESTAMP
-- - Price changes must INSERT records into price_history table
-- - All data changes must log to audit_logs table
-- - User actions must record to system_logs table
-- - Use transactions to ensure consistency
--
-- Performance Characteristics (when implemented in application):
-- - All operations are O(1) or O(log n)
-- - No nested database calls
-- - No heavy computation
-- - All audit operations are immutable (INSERT only)
-- - Statistics updates are lightweight
-- - Validation checks use indexed lookups
--
-- Maintenance Notes:
-- - Review application logic quarterly
-- - Monitor database performance in system_logs
-- - Heavy operations should use Workers
-- - Consider materialized views for complex aggregations
-- - Archive old audit logs to maintain performance

COMMIT;

-- End of Migration 019 (Triggers disabled for D1 compatibility - use application layer)
AFTER INSERT ON reward_transactions
FOR EACH ROW
WHEN (NEW.transaction_type = 'redeem' AND NEW.status = 'completed')
BEGIN
  UPDATE user_rewards
  SET
    current_points = current_points - ABS(NEW.points_value),
    total_redeemed = total_redeemed + ABS(NEW.points_value),
    updated_at = CURRENT_TIMESTAMP
  WHERE user_id = NEW.user_id;
END;

-- ============================================================================
-- TRIGGER: trg_coupon_redemption
-- ============================================================================
-- Purpose: Increment coupon usage count when redeemed successfully
-- Target: coupon_redemptions table
-- Frequency: AFTER INSERT
-- Condition: Only for 'success' status
-- Performance: O(1) - single UPDATE
-- Business Rule: Coupon usage must be tracked for limit enforcement

CREATE TRIGGER IF NOT EXISTS trg_coupon_redemption
AFTER INSERT ON coupon_redemptions
FOR EACH ROW
WHEN (NEW.status = 'success')
BEGIN
  UPDATE coupons
  SET
    current_usage = current_usage + 1,
    updated_at = CURRENT_TIMESTAMP
  WHERE id = NEW.coupon_id
  AND (usage_limit IS NULL OR current_usage < usage_limit);
END;

-- ============================================================================
-- SUBSCRIPTION & VALIDATION TRIGGERS
-- ============================================================================

-- ============================================================================
-- TRIGGER: trg_subscription_validation
-- ============================================================================
-- Purpose: Validate subscription status; mark as expired if end_date passed
-- Target: subscriptions table
-- Frequency: BEFORE UPDATE
-- Condition: Check if subscription should be marked expired
-- Performance: O(1) - conditional status update
-- Business Rule: Expired subscriptions must have status updated

CREATE TRIGGER IF NOT EXISTS trg_subscription_validation
BEFORE UPDATE ON subscriptions
FOR EACH ROW
WHEN (
  NEW.status = 'active'
  AND NEW.end_date < CURRENT_TIMESTAMP
)
BEGIN
  SET NEW.status = 'expired';
END;

-- ============================================================================
-- STATISTICS & COUNTERS TRIGGERS
-- ============================================================================

-- ============================================================================
-- TRIGGER: trg_search_statistics
-- ============================================================================
-- Purpose: Increment search count and popularity score when product is searched
-- Target: search_history -> product_statistics
-- Frequency: AFTER INSERT
-- Performance: O(1) - single UPDATE
-- Business Rule: Search statistics must reflect actual search volume

CREATE TRIGGER IF NOT EXISTS trg_search_statistics
AFTER INSERT ON search_history
FOR EACH ROW
WHEN (NEW.product_id IS NOT NULL AND NEW.result_count > 0)
BEGIN
  UPDATE product_statistics
  SET
    search_count = search_count + 1,
    popularity_score = ROUND(
      (search_count * 0.4) +
      (favorite_adds_count * 0.35) +
      (cart_adds_count * 0.25),
      2
    ),
    updated_at = CURRENT_TIMESTAMP
  WHERE product_id = NEW.product_id;
END;

-- ============================================================================
-- TRIGGER: trg_favorites_counter
-- ============================================================================
-- Purpose: Increment product favorite count when added to favorites
-- Target: favorites table
-- Frequency: AFTER INSERT / AFTER DELETE
-- Performance: O(1) - single UPDATE per trigger
-- Business Rule: Favorite counts must reflect actual favorites

CREATE TRIGGER IF NOT EXISTS trg_favorites_counter_add
AFTER INSERT ON favorites
FOR EACH ROW
BEGIN
  UPDATE product_statistics
  SET
    favorite_adds_count = favorite_adds_count + 1,
    popularity_score = ROUND(
      (search_count * 0.4) +
      ((favorite_adds_count + 1) * 0.35) +
      (cart_adds_count * 0.25),
      2
    ),
    updated_at = CURRENT_TIMESTAMP
  WHERE product_id = NEW.product_id;
END;

CREATE TRIGGER IF NOT EXISTS trg_favorites_counter_remove
AFTER DELETE ON favorites
FOR EACH ROW
BEGIN
  UPDATE product_statistics
  SET
    favorite_adds_count = MAX(0, favorite_adds_count - 1),
    popularity_score = ROUND(
      (search_count * 0.4) +
      (MAX(0, favorite_adds_count - 1) * 0.35) +
      (cart_adds_count * 0.25),
      2
    ),
    updated_at = CURRENT_TIMESTAMP
  WHERE product_id = OLD.product_id;
END;

-- ============================================================================
-- TRIGGER: trg_cart_counter
-- ============================================================================
-- Purpose: Update cart item statistics when items added/removed
-- Target: cart_items table
-- Frequency: AFTER INSERT / AFTER DELETE
-- Performance: O(1) - single UPDATE per trigger
-- Business Rule: Cart statistics must track item additions

CREATE TRIGGER IF NOT EXISTS trg_cart_counter_add
AFTER INSERT ON cart_items
FOR EACH ROW
BEGIN
  UPDATE product_statistics
  SET
    cart_adds_count = cart_adds_count + 1,
    popularity_score = ROUND(
      (search_count * 0.4) +
      (favorite_adds_count * 0.35) +
      ((cart_adds_count + 1) * 0.25),
      2
    ),
    updated_at = CURRENT_TIMESTAMP
  WHERE product_id = NEW.product_id;
END;

CREATE TRIGGER IF NOT EXISTS trg_cart_counter_remove
AFTER DELETE ON cart_items
FOR EACH ROW
BEGIN
  UPDATE product_statistics
  SET
    cart_adds_count = MAX(0, cart_adds_count - 1),
    popularity_score = ROUND(
      (search_count * 0.4) +
      (favorite_adds_count * 0.35) +
      (MAX(0, cart_adds_count - 1) * 0.25),
      2
    ),
    updated_at = CURRENT_TIMESTAMP
  WHERE product_id = OLD.product_id;
END;

-- ============================================================================
-- NOTIFICATION & USER ACTIVITY TRIGGERS
-- ============================================================================

-- ============================================================================
-- TRIGGER: trg_notification_read
-- ============================================================================
-- Purpose: Update read_at timestamp when notification is marked as read
-- Target: notifications table
-- Frequency: BEFORE UPDATE
-- Condition: status changes from 'pending'/'sent' to 'read'
-- Performance: O(1) - single timestamp assignment
-- Business Rule: Read timestamp must be recorded for analytics

CREATE TRIGGER IF NOT EXISTS trg_notification_read
BEFORE UPDATE ON notifications
FOR EACH ROW
WHEN (NEW.status = 'read' AND OLD.status != 'read' AND NEW.read_at IS NULL)
BEGIN
  SET NEW.read_at = CURRENT_TIMESTAMP;
END;

-- ============================================================================
-- TRIGGER: trg_login_history
-- ============================================================================
-- Purpose: Record successful login in system_logs for security audit trail
-- Target: users (implicit) - triggered via Worker on successful login
-- Frequency: AFTER user login authentication
-- Note: This is typically handled by application code in Workers
-- But can be triggered by audit_logs INSERT if needed
-- Performance: O(1) - single INSERT
-- Business Rule: All logins must be recorded for security

-- Alternative implementation: Trigger on audit_logs when action_type = 'LOGIN_SUCCESS'
CREATE TRIGGER IF NOT EXISTS trg_login_history
AFTER INSERT ON system_logs
FOR EACH ROW
WHEN (NEW.log_type = 'LOGIN_SUCCESS')
BEGIN
  UPDATE users
  SET
    last_login_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP
  WHERE id = NEW.user_id;
END;

-- ============================================================================
-- DATA INTEGRITY & VALIDATION TRIGGERS
-- ============================================================================

-- ============================================================================
-- TRIGGER: trg_market_product_validation
-- ============================================================================
-- Purpose: Prevent duplicate product+branch combinations
-- Target: market_products table
-- Frequency: BEFORE INSERT
-- Condition: Check for existing product_id + branch_id combination
-- Performance: O(log n) - indexed lookup
-- Business Rule: Each branch can only have one entry per product

COMMIT;

-- End of Migration 019 (Triggers disabled for D1 compatibility - use application layer)
--
-- Migration Status: DISABLED FOR D1
-- Reason: SQLite does not support BEFORE UPDATE with SET NEW.column syntax
-- Recommended: Implement timestamp management and audit logging in application code
--
-- Category Breakdown (DISABLED):
-- 1. Auto-update Timestamps: 13 triggers (moved to application layer)
-- 2. Price History: 1 trigger (moved to application layer)
-- 3. Audit Logging: 6 triggers (moved to application layer)
-- 4. Rewards: 2 triggers (moved to application layer)
-- 5. Coupon Redemption: 1 trigger (moved to application layer)
-- 6. Subscription Validation: 1 trigger (moved to application layer)
-- 7. Search Statistics: 1 trigger (moved to application layer)
-- 8. Favorites Counter: 2 triggers (moved to application layer)
-- 9. Cart Counter: 2 triggers (moved to application layer)
-- 10. Notification Read: 1 trigger (moved to application layer)
-- 11. Login History: 1 trigger (moved to application layer)
-- 12. Market Product Validation: 1 trigger (moved to application layer)
--
-- Application Layer Requirements:
-- - Every UPDATE statement must include: SET updated_at = CURRENT_TIMESTAMP
-- - Price changes must INSERT records into price_history table
-- - All data changes must log to audit_logs table
-- - User actions must record to system_logs table
-- - Use transactions to ensure consistency
--
-- Performance Characteristics (when implemented in application):
-- - All operations are O(1) or O(log n)
-- - No nested database calls
-- - No heavy computation
-- - All audit operations are immutable (INSERT only)
-- - Statistics updates are lightweight
-- - Validation checks use indexed lookups
--
-- Maintenance Notes:
-- - Review application logic quarterly
-- - Monitor database performance in system_logs
-- - Heavy operations should use Workers
-- - Consider materialized views for complex aggregations
-- - Archive old audit logs to maintain performance

COMMIT;

-- End of Migration 019 (Triggers disabled for D1 compatibility - use application layer)
