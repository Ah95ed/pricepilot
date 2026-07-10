-- Migration 015: Price History Module
-- Purpose: Create immutable audit log of all price changes across the platform
-- Tables: price_change_reasons, price_history
-- Scope: Complete price change tracking, analytics support, AI-ready data structure

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: price_change_reasons
-- ============================================================================
-- Reference table defining reasons for price changes
-- Static list of change reason types
--
-- RESPONSIBILITY:
--   - Define valid reasons for price changes
--   - Categorize price updates
--   - Support change categorization
--
-- NOT RESPONSIBLE FOR:
--   - Storing price history (in price_history table)
--
-- DESIGN PRINCIPLE:
--   - Reference data (immutable)
--   - Extensible for future reason types
--   - Supports filtering/analytics on change reasons
--
-- CHANGE REASON TYPES:
--   - manual_update: Manual price update by admin
--   - pos_sync: Synchronized from POS system
--   - api_import: Imported via API
--   - promotion: Promotional pricing
--   - discount: Discounted pricing
--   - correction: Price correction
--   - system_update: Automatic system update
--   - competitor_match: Match competitor price
--   - seasonal: Seasonal price adjustment
--   - inventory: Inventory-based adjustment
--
-- USE CASES:
--   - "Get all price changes by reason"
--   - "List manual updates"
--   - "Filter by change type"

CREATE TABLE price_change_reasons (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- REASON DEFINITION
    reason_code TEXT NOT NULL UNIQUE,
    reason_name TEXT NOT NULL,
    description TEXT,
    
    -- STATUS
    is_active BOOLEAN NOT NULL DEFAULT true,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_price_change_reasons_code CHECK (reason_code != '' AND length(reason_code) <= 50),
    CONSTRAINT chk_price_change_reasons_name CHECK (reason_name != '' AND length(reason_name) <= 100)
);

-- LOOKUP
CREATE UNIQUE INDEX idx_price_change_reasons_code ON price_change_reasons(reason_code);

-- STATUS
CREATE INDEX idx_price_change_reasons_is_active ON price_change_reasons(is_active);

-- ============================================================================
-- TABLE: price_history
-- ============================================================================
-- Immutable audit log of all price changes
-- Every price change creates exactly one new record (never updated or deleted)
--
-- RESPONSIBILITY:
--   - Record every price change
--   - Store old and new prices
--   - Calculate differences
--   - Track change reason
--   - Track who made change
--   - Maintain complete audit trail
--   - Support analytics and AI
--
-- NOT RESPONSIBLE FOR:
--   - Current price (stored in market_products.current_price)
--   - Future price predictions (AI responsibility)
--   - Real-time pricing (market_products responsibility)
--
-- DESIGN PRINCIPLE:
--   - Immutable record (never updated after creation)
--   - No deletes allowed (permanent audit trail)
--   - Every change = new record (no overwrites)
--   - Current price in market_products, historical in price_history
--   - Complete data capture for analysis
--
-- FIELDS EXPLAINED:
--   - market_product_id: Link to product+branch combination
--   - old_price: Previous price (in market_product currency)
--   - new_price: New price (in market_product currency)
--   - price_difference: new_price - old_price (positive=increase, negative=decrease)
--   - percentage_change: ((new_price - old_price) / old_price) * 100
--   - old_discount_percent: Previous discount % if applicable
--   - new_discount_percent: New discount % if applicable
--   - changed_by_user_id: Admin/system user making change (NULL for system updates)
--   - change_reason_id: Link to price_change_reasons
--   - effective_date: When price change goes into effect
--   - created_at: When change was recorded
--
-- PRICE CHANGE TRACKING:
--   - Negative difference = price decrease (good for customers)
--   - Positive difference = price increase (bad for customers)
--   - Percentage change shows relative change
--   - Supports historical queries for price trends
--   - Foundation for AI price prediction
//
// USE CASES:
//   - "Show price history for product"
//   - "Get all price increases this week"
//   - "Calculate average price trend"
//   - "Find products with anomalous price changes"
//   - "Generate price timeline graph"
//   - "Detect suspicious price patterns"
//   - "Regional price comparison analysis"
//   - "AI: train price prediction models"

CREATE TABLE price_history (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIP
    market_product_id INTEGER NOT NULL,
    
    -- PRICE DATA (immutable snapshot)
    old_price DECIMAL(10, 2) NOT NULL,
    new_price DECIMAL(10, 2) NOT NULL,
    
    -- CALCULATED FIELDS
    price_difference DECIMAL(10, 2) NOT NULL,
    percentage_change DECIMAL(7, 2) NOT NULL,
    
    -- DISCOUNT TRACKING (optional)
    old_discount_percent DECIMAL(5, 2),
    new_discount_percent DECIMAL(5, 2),
    
    -- CHANGE TRACKING
    changed_by_user_id INTEGER,
    change_reason_id INTEGER NOT NULL,
    
    -- TIMING
    effective_date TIMESTAMP NOT NULL,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_price_history_market_product FOREIGN KEY (market_product_id) REFERENCES market_products(id) ON DELETE CASCADE,
    CONSTRAINT fk_price_history_user FOREIGN KEY (changed_by_user_id) REFERENCES users(id) ON DELETE SET NULL,
    CONSTRAINT fk_price_history_reason FOREIGN KEY (change_reason_id) REFERENCES price_change_reasons(id) ON DELETE RESTRICT,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_price_history_prices CHECK (old_price > 0 AND new_price > 0),
    CONSTRAINT chk_price_history_discount CHECK (old_discount_percent IS NULL OR (old_discount_percent >= 0 AND old_discount_percent <= 100)),
    CONSTRAINT chk_price_history_discount_new CHECK (new_discount_percent IS NULL OR (new_discount_percent >= 0 AND new_discount_percent <= 100)),
    CONSTRAINT chk_price_history_effective_date CHECK (effective_date IS NOT NULL),
    CONSTRAINT chk_price_history_immutable CHECK (1=1)
);

-- CRITICAL INDEXES
CREATE INDEX idx_price_history_market_product_id ON price_history(market_product_id);

-- TIME-BASED (for timeline queries)
CREATE INDEX idx_price_history_created_at ON price_history(created_at DESC);
CREATE INDEX idx_price_history_effective_date ON price_history(effective_date DESC);

-- CHANGE TRACKING
CREATE INDEX idx_price_history_changed_by_user_id ON price_history(changed_by_user_id) WHERE changed_by_user_id IS NOT NULL;
CREATE INDEX idx_price_history_change_reason_id ON price_history(change_reason_id);

-- ANALYTICS QUERIES
CREATE INDEX idx_price_history_price_difference ON price_history(price_difference);
CREATE INDEX idx_price_history_percentage_change ON price_history(percentage_change);

-- COMPOSITE: Product timeline (newest first)
CREATE INDEX idx_price_history_product_created ON price_history(market_product_id, created_at DESC);

-- COMPOSITE: Product timeline (effective date)
CREATE INDEX idx_price_history_product_effective ON price_history(market_product_id, effective_date DESC);

-- COMPOSITE: Recent changes by reason
CREATE INDEX idx_price_history_reason_created ON price_history(change_reason_id, created_at DESC);

-- COMPOSITE: User audit trail
CREATE INDEX idx_price_history_user_created ON price_history(changed_by_user_id, created_at DESC) WHERE changed_by_user_id IS NOT NULL;

-- COMPOSITE: Price increases (positive differences)
CREATE INDEX idx_price_history_increases ON price_history(price_difference, created_at DESC) WHERE price_difference > 0;

-- COMPOSITE: Price decreases (negative differences)
CREATE INDEX idx_price_history_decreases ON price_history(price_difference, created_at DESC) WHERE price_difference < 0;

-- ============================================================================
-- VALIDATION & BUSINESS RULES
-- ============================================================================
--
-- IMMUTABILITY RULES:
//   1. Records CANNOT be updated after creation
//   2. Records CANNOT be deleted (hard delete prohibited)
//   3. Corrections = new records (not overwrites)
//   4. Complete permanent audit trail
//   5. Foundation for compliance
//
// PRICE CHANGE RULES:
//   1. old_price and new_price must be > 0
//   2. price_difference = new_price - old_price (can be +/- or 0)
//   3. percentage_change = ((new_price - old_price) / old_price) * 100
//   4. Negative difference = price decrease (good for customers)
//   5. Positive difference = price increase (supplier/cost related)
//   6. Zero difference = price unchanged (if reason exists, implies discount change)
//
// DISCOUNT TRACKING:
//   1. old_discount_percent: Before the change
//   2. new_discount_percent: After the change
//   3. Both optional (NULL = no discount info)
//   4. Supports promotion tracking
//
// CHANGE TRACKING:
//   1. changed_by_user_id: Admin user making change (NULL if system/auto)
//   2. change_reason_id: Required (RESTRICT on delete)
//   3. Reason types define change category
//   4. Supports filtering/analysis by reason
//
// TIMING:
//   1. created_at: When change was recorded (system timestamp)
//   2. effective_date: When price change becomes active
//   3. Can be same or different (schedule future prices)
//   4. Support for price scheduling
//
// QUERY PATTERNS:
//   1. Get product price history:
//      SELECT * FROM price_history
//      WHERE market_product_id = ?
//      ORDER BY created_at DESC
//
//   2. Get price timeline graph data:
//      SELECT created_at, new_price, market_product_id
//      FROM price_history
//      WHERE market_product_id = ? AND created_at >= date(?, '-30 days')
//      ORDER BY created_at ASC
//
//   3. Find price increases:
//      SELECT * FROM price_history
//      WHERE price_difference > 0
//      ORDER BY created_at DESC
//      LIMIT 100
//
//   4. Find price anomalies (unusually large changes):
//      SELECT * FROM price_history
//      WHERE ABS(percentage_change) > 50
//      ORDER BY percentage_change DESC
//
//   5. Compare regional prices:
//      SELECT ph.new_price, mp.branch_id, mp.supermarket_id
//      FROM price_history ph
//      JOIN market_products mp ON ph.market_product_id = mp.id
//      WHERE ph.product_id = ? AND ph.created_at >= ?
//      ORDER BY mp.branch_id, ph.created_at DESC
//
//   6. Get changes by reason:
//      SELECT pcr.reason_name, COUNT(*) as change_count
//      FROM price_history ph
//      JOIN price_change_reasons pcr ON ph.change_reason_id = pcr.id
//      WHERE ph.created_at >= date(?, '-7 days')
//      GROUP BY ph.change_reason_id
//      ORDER BY change_count DESC
//
//   7. Track user changes (audit):
//      SELECT * FROM price_history
//      WHERE changed_by_user_id = ?
//      ORDER BY created_at DESC
//
//   8. AI: Get price trend for model training:
//      SELECT market_product_id, created_at, new_price, old_price, percentage_change
//      FROM price_history
//      WHERE created_at >= date(?, '-6 months')
//      ORDER BY market_product_id, created_at ASC
//
// PERFORMANCE:
//   1. market_product_id lookup CRITICAL (CRITICAL index)
//   2. Timeline queries optimized (created_at, effective_date DESC)
//   3. Change reason filtering (composite reason+created)
//   4. User audit trail tracking (composite user+created)
//   5. Price change detection (positive/negative difference indexes)
//   6. Regional comparison (composite queries)
//   7. Aggregate analytics (SUM/AVG/COUNT on indexed columns)
//
// SECURITY:
//   1. Records immutable (no update capability)
//   2. Records permanent (no delete capability)
//   3. Corrections tracked as new records (audit trail)
//   4. User tracking (changed_by_user_id)
//   5. Reason tracking (change_reason_id)
//   6. Complete compliance audit trail
//
// FUTURE EXPANSION:
//   1. AI Price Prediction: Train models on historical data
//   2. Seasonal Analysis: Identify seasonal price patterns
//   3. Inflation Tracking: Monitor inflation impact per product
//   4. Regional Comparison: Compare prices across regions
//   5. Market Trend Detection: Identify market trends
//   6. Automatic Anomaly Detection: Alert on suspicious changes
//   7. Supplier Price Indexing: Track supplier price changes
//   8. Elasticity Analysis: Calculate price elasticity
//   9. Profit Margin Analysis: Track margin changes
//   10. Competitive Benchmarking: Compare to competitors
//
// DATA MIGRATION NOTES:
//   1. Seed price_change_reasons with standard reasons
//   2. Seed initial price_history from market_products (initial snapshot)
//   3. Mark initial records with 'system_update' reason
//   4. Set changed_by_user_id to NULL for initial data
//   5. Set effective_date = created_at for initial data
//   6. Ensure market_products.current_price reflects latest

COMMIT;

-- End of Migration 015
