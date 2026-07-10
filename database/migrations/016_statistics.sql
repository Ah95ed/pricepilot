-- Migration 016: Statistics & Analytics Module
-- Purpose: Create analytics and derived metrics tables for dashboards and reporting
-- Tables: daily_statistics, monthly_statistics, product_statistics, market_statistics, user_statistics, search_statistics
-- Scope: Read-only analytics data derived from operational tables (can always be rebuilt)

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: daily_statistics
-- ============================================================================
-- Daily aggregate metrics for platform-wide analytics
// Calculated daily - can be rebuilt anytime
--
-- RESPONSIBILITY:
--   - Store daily platform metrics
--   - Support dashboard with daily trends
--   - Track platform activity by day
--   - Foundation for monthly aggregates
--
-- NOT RESPONSIBLE FOR:
//   - Operational tracking (that's in transaction tables)
--   - Real-time metrics (can be delayed)
--   - Real-time dashboards (separate concern)
--
-- DESIGN PRINCIPLE:
//   - Derived data (rebuilt daily)
//   - Not required for operations
//   - Always can be recalculated
//   - Historical snapshots by date
--
// METRICS CAPTURED:
//   - active_users_count: Unique users active that day
//   - total_searches: All search operations
//   - total_products: Products in catalog
//   - price_updates_count: Price change records created
//   - notifications_sent: Notifications delivered
//   - coupons_used: Coupon redemptions
//   - user_logins: Login events
//   - total_supermarkets: Active supermarkets
//   - branches_active: Active branches
//
// USE CASES:
//   - "Show daily activity trend"
//   - "Generate daily report"
//   - "Compare day-over-day metrics"
//   - "Dashboard daily view"

CREATE TABLE daily_statistics (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- DATE (key for grouping)
    stat_date DATE NOT NULL UNIQUE,
    
    -- USER METRICS
    active_users_count INTEGER NOT NULL DEFAULT 0,
    new_users_count INTEGER NOT NULL DEFAULT 0,
    
    -- ACTIVITY METRICS
    total_searches INTEGER NOT NULL DEFAULT 0,
    total_products INTEGER NOT NULL DEFAULT 0,
    price_updates_count INTEGER NOT NULL DEFAULT 0,
    
    -- ENGAGEMENT METRICS
    notifications_sent INTEGER NOT NULL DEFAULT 0,
    coupons_used INTEGER NOT NULL DEFAULT 0,
    user_logins INTEGER NOT NULL DEFAULT 0,
    
    -- MARKETPLACE METRICS
    total_supermarkets INTEGER NOT NULL DEFAULT 0,
    branches_active INTEGER NOT NULL DEFAULT 0,
    
    -- AUDIT TRAIL
    calculated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_daily_statistics_stat_date CHECK (stat_date IS NOT NULL),
    CONSTRAINT chk_daily_statistics_counts CHECK (
        active_users_count >= 0 AND
        new_users_count >= 0 AND
        total_searches >= 0 AND
        total_products >= 0 AND
        price_updates_count >= 0 AND
        notifications_sent >= 0 AND
        coupons_used >= 0 AND
        user_logins >= 0 AND
        total_supermarkets >= 0 AND
        branches_active >= 0
    )
);

-- CRITICAL INDEX
CREATE UNIQUE INDEX idx_daily_statistics_stat_date ON daily_statistics(stat_date);

-- TIME-BASED (for range queries)
CREATE INDEX idx_daily_statistics_stat_date_desc ON daily_statistics(stat_date DESC);

-- ============================================================================
-- TABLE: monthly_statistics
-- ============================================================================
-- Monthly aggregate metrics for reporting and dashboard
// Calculated from daily_statistics or directly aggregated
--
-- RESPONSIBILITY:
//   - Store monthly platform metrics
//   - Support monthly reports
//   - Track trend over months
//
-- NOT RESPONSIBLE FOR:
//   - Daily details (in daily_statistics)
--
// DESIGN PRINCIPLE:
//   - Derived data (rebuilt monthly)
//   - Aggregated from daily metrics
--
// USE CASES:
//   - "Show monthly trends"
//   - "Compare month-over-month"
//   - "Monthly dashboard view"

CREATE TABLE monthly_statistics (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- MONTH (year-month, e.g., 2024-01)
    stat_year_month TEXT NOT NULL UNIQUE,
    
    -- USER METRICS
    active_users_count INTEGER NOT NULL DEFAULT 0,
    new_users_count INTEGER NOT NULL DEFAULT 0,
    total_user_logins INTEGER NOT NULL DEFAULT 0,
    
    -- ACTIVITY METRICS
    total_searches INTEGER NOT NULL DEFAULT 0,
    average_searches_per_user DECIMAL(10, 2) NOT NULL DEFAULT 0,
    total_price_updates INTEGER NOT NULL DEFAULT 0,
    
    -- ENGAGEMENT METRICS
    total_notifications_sent INTEGER NOT NULL DEFAULT 0,
    total_coupons_used INTEGER NOT NULL DEFAULT 0,
    favorite_adds_count INTEGER NOT NULL DEFAULT 0,
    cart_adds_count INTEGER NOT NULL DEFAULT 0,
    
    -- MARKETPLACE METRICS
    total_supermarkets INTEGER NOT NULL DEFAULT 0,
    branches_active INTEGER NOT NULL DEFAULT 0,
    
    -- AUDIT TRAIL
    calculated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_monthly_statistics_year_month CHECK (stat_year_month LIKE '____-__'),
    CONSTRAINT chk_monthly_statistics_counts CHECK (
        active_users_count >= 0 AND
        new_users_count >= 0 AND
        total_user_logins >= 0 AND
        total_searches >= 0 AND
        average_searches_per_user >= 0 AND
        total_price_updates >= 0 AND
        total_notifications_sent >= 0 AND
        total_coupons_used >= 0 AND
        favorite_adds_count >= 0 AND
        cart_adds_count >= 0 AND
        total_supermarkets >= 0 AND
        branches_active >= 0
    )
);

-- LOOKUP
CREATE UNIQUE INDEX idx_monthly_statistics_year_month ON monthly_statistics(stat_year_month);

-- TIME-BASED
CREATE INDEX idx_monthly_statistics_year_month_desc ON monthly_statistics(stat_year_month DESC);

-- ============================================================================
-- TABLE: product_statistics
-- ============================================================================
-- Per-product analytics metrics
// Aggregated metrics for each product
--
-- RESPONSIBILITY:
//   - Store product-level analytics
//   - Track product performance
//   - Support product ranking/trending
//
-- NOT RESPONSIBLE FOR:
//   - Product operational data (in products table)
--
// DESIGN PRINCIPLE:
//   - Derived from product interactions
//   - Rebuilt periodically (daily/weekly)
--
// METRICS CAPTURED:
//   - search_count: How many times searched
//   - view_count: How many times viewed
//   - favorite_adds: Added to favorites
//   - cart_adds: Added to shopping cart
//   - price_drops: Number of price decreases
//
// USE CASES:
//   - "Top searched products"
//   - "Trending products"
//   - "Product performance metrics"

CREATE TABLE product_statistics (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIP
    product_id INTEGER NOT NULL,
    
    -- ACTIVITY METRICS
    search_count INTEGER NOT NULL DEFAULT 0,
    view_count INTEGER NOT NULL DEFAULT 0,
    favorite_adds_count INTEGER NOT NULL DEFAULT 0,
    cart_adds_count INTEGER NOT NULL DEFAULT 0,
    price_drops_count INTEGER NOT NULL DEFAULT 0,
    
    -- DERIVED METRICS
    popularity_score DECIMAL(10, 2) NOT NULL DEFAULT 0,
    
    -- AUDIT TRAIL
    last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_product_statistics_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_product_statistics_counts CHECK (
        search_count >= 0 AND
        view_count >= 0 AND
        favorite_adds_count >= 0 AND
        cart_adds_count >= 0 AND
        price_drops_count >= 0 AND
        popularity_score >= 0
    )
);

-- CRITICAL INDEX
CREATE UNIQUE INDEX idx_product_statistics_product_id ON product_statistics(product_id);

-- POPULARITY RANKING
CREATE INDEX idx_product_statistics_popularity_score ON product_statistics(popularity_score DESC);

-- METRIC-BASED RANKING
CREATE INDEX idx_product_statistics_search_count ON product_statistics(search_count DESC);
CREATE INDEX idx_product_statistics_view_count ON product_statistics(view_count DESC);
CREATE INDEX idx_product_statistics_favorite_adds ON product_statistics(favorite_adds_count DESC);
CREATE INDEX idx_product_statistics_cart_adds ON product_statistics(cart_adds_count DESC);

-- ============================================================================
-- TABLE: market_statistics
-- ============================================================================
-- Per-supermarket/market analytics
// Aggregated metrics for each supermarket
--
-- RESPONSIBILITY:
//   - Store supermarket-level analytics
//   - Track market performance
--
// NOT RESPONSIBLE FOR:
//   - Supermarket operational data (in supermarkets table)
--
// METRICS CAPTURED:
//   - product_count: Number of products offered
//   - price_updates_count: Price change updates
//   - visits_count: User visits to market
//   - views_count: Product views
//   - average_price: Average product price
//   - discounts_active: Active discount count
//
// USE CASES:
//   - "Market performance dashboard"
//   - "Compare supermarkets"
//   - "Market activity trends"

CREATE TABLE market_statistics (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIP
    supermarket_id INTEGER NOT NULL,
    
    -- MARKET METRICS
    product_count INTEGER NOT NULL DEFAULT 0,
    price_updates_count INTEGER NOT NULL DEFAULT 0,
    visits_count INTEGER NOT NULL DEFAULT 0,
    views_count INTEGER NOT NULL DEFAULT 0,
    
    -- PRICE METRICS
    average_price DECIMAL(10, 2) NOT NULL DEFAULT 0,
    median_price DECIMAL(10, 2) NOT NULL DEFAULT 0,
    price_range_min DECIMAL(10, 2) NOT NULL DEFAULT 0,
    price_range_max DECIMAL(10, 2) NOT NULL DEFAULT 0,
    
    -- DISCOUNT METRICS
    discounts_active_count INTEGER NOT NULL DEFAULT 0,
    
    -- AUDIT TRAIL
    last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_market_statistics_supermarket FOREIGN KEY (supermarket_id) REFERENCES supermarkets(id) ON DELETE CASCADE,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_market_statistics_counts CHECK (
        product_count >= 0 AND
        price_updates_count >= 0 AND
        visits_count >= 0 AND
        views_count >= 0 AND
        average_price >= 0 AND
        median_price >= 0 AND
        price_range_min >= 0 AND
        price_range_max >= 0 AND
        discounts_active_count >= 0
    ),
    CONSTRAINT chk_market_statistics_price_range CHECK (price_range_min <= price_range_max)
);

-- CRITICAL INDEX
CREATE UNIQUE INDEX idx_market_statistics_supermarket_id ON market_statistics(supermarket_id);

-- ACTIVITY-BASED RANKING
CREATE INDEX idx_market_statistics_visits_count ON market_statistics(visits_count DESC);
CREATE INDEX idx_market_statistics_views_count ON market_statistics(views_count DESC);
CREATE INDEX idx_market_statistics_product_count ON market_statistics(product_count DESC);

-- PRICE-BASED QUERIES
CREATE INDEX idx_market_statistics_average_price ON market_statistics(average_price);

-- ============================================================================
-- TABLE: user_statistics
-- ============================================================================
-- Per-user analytics and behavior metrics
// Aggregated metrics for each user
--
-- RESPONSIBILITY:
//   - Store user-level analytics
//   - Track user engagement
//   - Support personalization
//
// NOT RESPONSIBLE FOR:
//   - User transactional data (in users table)
--
// METRICS CAPTURED:
//   - search_count: How many searches performed
//   - favorites_count: Saved favorites
//   - cart_items_count: Items in cart
//   - coupons_used: Coupons redeemed
//   - rewards_earned: Total points earned
//   - last_activity_at: Last user activity
//
// USE CASES:
//   - "User engagement metrics"
//   - "User behavior analysis"
//   - "Personalization decisions"

CREATE TABLE user_statistics (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIP
    user_id INTEGER NOT NULL,
    
    -- ACTIVITY METRICS
    search_count INTEGER NOT NULL DEFAULT 0,
    favorites_count INTEGER NOT NULL DEFAULT 0,
    cart_items_count INTEGER NOT NULL DEFAULT 0,
    
    -- ENGAGEMENT METRICS
    coupons_used_count INTEGER NOT NULL DEFAULT 0,
    rewards_earned INTEGER NOT NULL DEFAULT 0,
    
    -- TIME METRICS
    last_activity_at TIMESTAMP,
    
    -- AUDIT TRAIL
    last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_user_statistics_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_user_statistics_counts CHECK (
        search_count >= 0 AND
        favorites_count >= 0 AND
        cart_items_count >= 0 AND
        coupons_used_count >= 0 AND
        rewards_earned >= 0
    )
);

-- CRITICAL INDEX
CREATE UNIQUE INDEX idx_user_statistics_user_id ON user_statistics(user_id);

-- ACTIVITY-BASED
CREATE INDEX idx_user_statistics_search_count ON user_statistics(search_count DESC);
CREATE INDEX idx_user_statistics_favorites_count ON user_statistics(favorites_count DESC);

-- ENGAGEMENT-BASED
CREATE INDEX idx_user_statistics_last_activity_at ON user_statistics(last_activity_at DESC) WHERE last_activity_at IS NOT NULL;

-- ============================================================================
-- TABLE: search_statistics
-- ============================================================================
-- Search behavior and trending analytics
// Aggregated search metrics for trending/autocomplete
--
-- RESPONSIBILITY:
--   - Store top search terms
//   - Track search trends
//   - Support search autocomplete
//   - Trending products/categories
//
// NOT RESPONSIBLE FOR:
//   - Transactional search records (in search_history table)
--
// METRICS CAPTURED:
//   - search_term: What was searched
//   - search_count: How many times
//   - product_id: Most common product result
//   - category_id: Most common category result
//   - peak_hour: Hour with most searches
//
// USE CASES:
//   - "Show trending searches"
//   - "Autocomplete suggestions"
//   - "Search trending products"
//   - "Search trending categories"

CREATE TABLE search_statistics (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- SEARCH TERM
    search_term TEXT NOT NULL,
    
    -- METRICS
    search_count INTEGER NOT NULL DEFAULT 0,
    
    -- RELATED DATA
    top_product_id INTEGER,
    top_category_id INTEGER,
    
    -- TIME METRICS
    peak_hour INTEGER,
    last_searched_at TIMESTAMP,
    
    -- AUDIT TRAIL
    last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_search_statistics_product FOREIGN KEY (top_product_id) REFERENCES products(id) ON DELETE SET NULL,
    CONSTRAINT fk_search_statistics_category FOREIGN KEY (top_category_id) REFERENCES categories(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_search_statistics_term CHECK (search_term != '' AND length(search_term) <= 500),
    CONSTRAINT chk_search_statistics_count CHECK (search_count > 0),
    CONSTRAINT chk_search_statistics_peak_hour CHECK (peak_hour IS NULL OR (peak_hour >= 0 AND peak_hour < 24))
);

-- LOOKUP
CREATE UNIQUE INDEX idx_search_statistics_search_term ON search_statistics(search_term);

-- TRENDING QUERIES
CREATE INDEX idx_search_statistics_search_count ON search_statistics(search_count DESC);

-- TIME-BASED
CREATE INDEX idx_search_statistics_last_searched_at ON search_statistics(last_searched_at DESC) WHERE last_searched_at IS NOT NULL;

-- CATEGORY-BASED
CREATE INDEX idx_search_statistics_top_category_id ON search_statistics(top_category_id) WHERE top_category_id IS NOT NULL;

-- ============================================================================
-- VALIDATION & BUSINESS RULES
-- ============================================================================
--
// ANALYTICS PRINCIPLES:
//   1. All data is READ-ONLY (no application writes directly)
//   2. Data is DERIVED from operational tables
//   3. Can ALWAYS be rebuilt/recalculated
//   4. NEVER used for operational decisions
//   5. NEVER replaces transactional data
--
// UPDATE STRATEGY:
//   1. Daily statistics: Calculated daily (e.g., midnight UTC)
//   2. Monthly statistics: Calculated daily from daily_statistics
//   3. Product statistics: Updated hourly/daily
//   4. Market statistics: Updated hourly/daily
//   5. User statistics: Updated on user activity
//   6. Search statistics: Updated on each search
//
// DATA INTEGRITY:
//   1. All counters >= 0 (no negative metrics)
//   2. Date fields validated
//   3. Derived metrics calculated from source data
//   4. No manual updates allowed (only automated jobs)
//
// QUERY PATTERNS:
//   1. Daily dashboard:
//      SELECT * FROM daily_statistics
//      WHERE stat_date >= date('now', '-30 days')
//      ORDER BY stat_date DESC
//
//   2. Monthly trends:
//      SELECT * FROM monthly_statistics
//      WHERE stat_year_month >= '2024-01'
//      ORDER BY stat_year_month DESC
//
//   3. Top products:
//      SELECT * FROM product_statistics
//      ORDER BY popularity_score DESC LIMIT 10
//
//   4. Top searches:
//      SELECT * FROM search_statistics
//      ORDER BY search_count DESC LIMIT 20
//
//   5. Market comparison:
//      SELECT * FROM market_statistics
//      ORDER BY visits_count DESC
//
//   6. User engagement:
//      SELECT * FROM user_statistics
//      ORDER BY last_activity_at DESC
//
// PERFORMANCE:
//   1. Date-based queries (CRITICAL indexes on dates)
//   2. Ranking queries (DESC indexes on metrics)
//   3. Product/market/user lookups (UNIQUE indexes)
//   4. Trend analysis (time-based composite indexes)
//   5. Aggregation queries (efficient group-by on indexed columns)
//
// SECURITY:
//   1. Read-only tables (no direct updates from application)
//   2. Updates only from analytics jobs
//   3. Audit logged (calculated_at/last_updated timestamps)
//   4. Foreign key constraints maintain data integrity
//
// FUTURE EXPANSION:
//   1. Forecasting models (using historical data)
//   2. Demand prediction (ML models)
//   3. AI insights (anomaly detection)
//   4. Heat maps (geographic data)
//   5. Business intelligence (advanced analytics)
//   6. Machine learning models (data foundation)
//
// DATA MIGRATION NOTES:
//   1. Initial population from existing transactional data
//   2. Calculate daily_statistics from existing records
//   3. Calculate monthly_statistics from daily_statistics
//   4. Calculate product_statistics from favorite/cart/search records
//   5. Calculate market_statistics from market_products data
//   6. Calculate user_statistics from user activity records
//   7. Calculate search_statistics from search_history table
//   8. Set calculated_at/last_updated to current time

COMMIT;

-- End of Migration 016
