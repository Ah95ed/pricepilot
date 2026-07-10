-- Migration 018: Database Views Module
-- Purpose: Create read-only database views for simplified queries and API development
-- Views: 18 read-only views covering supermarkets, products, users, dashboards, analytics
-- Scope: Query simplification, API acceleration, result standardization

BEGIN TRANSACTION;

-- ============================================================================
-- SUPERMARKET & MARKET VIEWS
-- ============================================================================

-- ============================================================================
-- VIEW: v_active_supermarkets
-- ============================================================================
-- Active, subscribed supermarkets with subscription details
-- Used for: Showing available supermarkets to users, market browsing
CREATE VIEW v_active_supermarkets AS
SELECT
    s.id as supermarket_id,
    s.name as supermarket_name,
    s.description,
    s.website,
    s.phone,
    s.email,
    s.logo_url,
    s.latitude,
    s.longitude,
    c.name as country,
    ci.name as city,
    s.is_verified,
    sub.id as subscription_id,
    sp.name as subscription_plan,
    sub.status as subscription_status,
    sub.end_date as subscription_end_date,
    (SELECT COUNT(*) FROM branches b WHERE b.supermarket_id = s.id AND b.is_active = true) as active_branches_count
FROM supermarkets s
LEFT JOIN countries c ON s.country_id = c.id
LEFT JOIN cities ci ON s.city_id = ci.id
LEFT JOIN subscriptions sub ON s.id = sub.supermarket_id AND sub.status IN ('active', 'trial')
LEFT JOIN subscription_plans sp ON sub.subscription_plan_id = sp.id
WHERE s.is_active = true AND s.deleted_at IS NULL
AND (sub.status IN ('active', 'trial') OR sub.id IS NULL)
ORDER BY s.name;

-- ============================================================================
-- VIEW: v_active_branches
-- ============================================================================
-- Active branches with supermarket details and location info
-- Used for: Store locator, location-based searches
CREATE VIEW v_active_branches AS
SELECT
    b.id as branch_id,
    b.supermarket_id,
    s.name as supermarket_name,
    b.branch_name,
    b.address,
    b.latitude,
    b.longitude,
    ci.name as city,
    c.name as country,
    b.phone,
    b.opening_time,
    b.closing_time,
    b.is_active,
    (SELECT COUNT(*) FROM market_products mp WHERE mp.branch_id = b.id) as product_count
FROM branches b
JOIN supermarkets s ON b.supermarket_id = s.id
LEFT JOIN cities ci ON b.city_id = ci.id
LEFT JOIN countries c ON ci.country_id = c.id
WHERE b.is_active = true AND b.deleted_at IS NULL
AND s.is_active = true AND s.deleted_at IS NULL
ORDER BY s.name, b.branch_name;

-- ============================================================================
-- PRODUCT CATALOG VIEWS
-- ============================================================================

-- ============================================================================
-- VIEW: v_product_catalog
-- ============================================================================
-- Complete product information with category, brand, and unit
-- Used for: Product browsing, search results, filtering
CREATE VIEW v_product_catalog AS
SELECT
    p.id as product_id,
    p.barcode,
    p.name as product_name,
    p.description,
    cat.id as category_id,
    cat.name as category_name,
    br.id as brand_id,
    br.name as brand_name,
    br.country_id as brand_country_id,
    u.id as unit_id,
    u.name as unit_name,
    u.symbol as unit_symbol,
    p.is_active,
    p.created_at,
    p.updated_at
FROM products p
LEFT JOIN categories cat ON p.category_id = cat.id
LEFT JOIN brands br ON p.brand_id = br.id
LEFT JOIN units u ON p.unit_id = u.id
WHERE p.is_active = true AND p.deleted_at IS NULL
ORDER BY p.name;

-- ============================================================================
-- VIEW: v_market_products
-- ============================================================================
-- Product availability with pricing at specific branches
-- Used for: Price comparison, availability checking, branch product browsing
CREATE VIEW v_market_products AS
SELECT
    mp.id as market_product_id,
    mp.product_id,
    p.name as product_name,
    p.barcode,
    mp.branch_id,
    b.branch_name,
    b.supermarket_id,
    s.name as supermarket_name,
    mp.current_price,
    mp.currency,
    mp.discount_percent,
    ROUND(mp.current_price * (1 - mp.discount_percent / 100.0), 2) as discounted_price,
    mp.stock_available,
    mp.last_price_update,
    mp.is_available,
    b.latitude,
    b.longitude,
    ci.name as city
FROM market_products mp
JOIN products p ON mp.product_id = p.id
JOIN branches b ON mp.branch_id = b.id
JOIN supermarkets s ON b.supermarket_id = s.id
LEFT JOIN cities ci ON b.city_id = ci.id
WHERE p.is_active = true AND p.deleted_at IS NULL
AND b.is_active = true AND b.deleted_at IS NULL
AND s.is_active = true AND s.deleted_at IS NULL
AND mp.is_available = true
ORDER BY mp.current_price ASC;

-- ============================================================================
-- VIEW: v_cheapest_products
-- ============================================================================
-- Lowest available price per product across all branches
-- Used for: Finding best deals, price comparison
CREATE VIEW v_cheapest_products AS
SELECT
    p.product_id,
    p.product_name,
    p.barcode,
    MIN(p.current_price) as cheapest_price,
    MIN(ROUND(p.current_price * (1 - p.discount_percent / 100.0), 2)) as cheapest_discounted_price,
    (SELECT branch_name FROM market_products mp2
     JOIN branches b2 ON mp2.branch_id = b2.id
     WHERE mp2.product_id = p.product_id
     ORDER BY ROUND(mp2.current_price * (1 - mp2.discount_percent / 100.0), 2) ASC LIMIT 1) as available_at_branch,
    (SELECT supermarket_name FROM market_products mp3
     JOIN branches b3 ON mp3.branch_id = b3.id
     JOIN supermarkets s3 ON b3.supermarket_id = s3.id
     WHERE mp3.product_id = p.product_id
     ORDER BY ROUND(mp3.current_price * (1 - mp3.discount_percent / 100.0), 2) ASC LIMIT 1) as available_at_supermarket,
    COUNT(DISTINCT p.branch_id) as stores_available
FROM v_market_products p
GROUP BY p.product_id, p.product_name, p.barcode
ORDER BY cheapest_price ASC;

-- ============================================================================
-- VIEW: v_product_price_history
-- ============================================================================
-- Product price trends with current vs previous price
-- Used for: Price trend analysis, price tracking
CREATE VIEW v_product_price_history AS
SELECT
    mp.product_id,
    mp.branch_id,
    b.branch_name,
    s.name as supermarket_name,
    mp.current_price as current_price,
    (SELECT old_price FROM price_history ph
     WHERE ph.market_product_id = mp.id
     ORDER BY ph.created_at DESC LIMIT 1) as last_price,
    (SELECT COUNT(*) FROM price_history ph
     WHERE ph.market_product_id = mp.id) as total_price_changes,
    (SELECT percentage_change FROM price_history ph
     WHERE ph.market_product_id = mp.id
     ORDER BY ph.created_at DESC LIMIT 1) as last_change_percent,
    mp.last_price_update,
    (SELECT created_at FROM price_history ph
     WHERE ph.market_product_id = mp.id
     ORDER BY ph.created_at DESC LIMIT 1) as last_change_date
FROM market_products mp
JOIN branches b ON mp.branch_id = b.id
JOIN supermarkets s ON b.supermarket_id = s.id
WHERE mp.is_available = true
ORDER BY mp.last_price_update DESC;

-- ============================================================================
-- PRODUCT ANALYTICS VIEWS
-- ============================================================================

-- ============================================================================
-- VIEW: v_popular_products
-- ============================================================================
-- Most searched products with search frequency
-- Used for: Trending on dashboard, recommendations
CREATE VIEW v_popular_products AS
SELECT
    ps.product_id,
    p.name as product_name,
    p.barcode,
    ps.search_count,
    ps.popularity_score,
    (SELECT ROUND(AVG(current_price), 2) FROM market_products WHERE product_id = ps.product_id) as avg_price,
    (SELECT COUNT(*) FROM favorites WHERE product_id = ps.product_id) as favorite_count,
    (SELECT COUNT(*) FROM cart_items WHERE product_id = ps.product_id) as in_carts_count
FROM product_statistics ps
JOIN products p ON ps.product_id = p.id
WHERE p.is_active = true AND p.deleted_at IS NULL
ORDER BY ps.popularity_score DESC, ps.search_count DESC;

-- ============================================================================
-- VIEW: v_trending_products
-- ============================================================================
-- Most active products (favorites + cart adds)
-- Used for: Trending section, recommendations
CREATE VIEW v_trending_products AS
SELECT
    ps.product_id,
    p.name as product_name,
    p.barcode,
    ps.search_count,
    ps.favorite_adds_count,
    ps.cart_adds_count,
    (ps.search_count + ps.favorite_adds_count + ps.cart_adds_count) as total_activity,
    ps.popularity_score,
    (SELECT ROUND(AVG(current_price), 2) FROM market_products WHERE product_id = ps.product_id) as avg_price
FROM product_statistics ps
JOIN products p ON ps.product_id = p.id
WHERE p.is_active = true AND p.deleted_at IS NULL
ORDER BY total_activity DESC;

-- ============================================================================
-- USER DASHBOARD VIEWS
-- ============================================================================

-- ============================================================================
-- VIEW: v_user_dashboard
-- ============================================================================
-- User's personalized dashboard summary
-- Used for: User dashboard display
CREATE VIEW v_user_dashboard AS
SELECT
    u.id as user_id,
    u.username,
    u.email,
    u.display_name,
    (SELECT COUNT(*) FROM favorites WHERE user_id = u.id) as favorites_count,
    (SELECT COUNT(*) FROM cart_items ci
     JOIN shopping_carts sc ON ci.cart_id = sc.id
     WHERE sc.user_id = u.id AND ci.deleted_at IS NULL) as cart_items_count,
    uw.current_points as reward_points,
    uw.current_level_id,
    rl.level_name as reward_level,
    (SELECT COUNT(*) FROM user_achievements WHERE user_id = u.id) as achievements_count,
    (SELECT COUNT(*) FROM coupon_assignments ca
     WHERE (ca.user_id = u.id OR ca.user_id IS NULL)
     AND ca.is_active = true) as available_coupons_count,
    u.last_login_at,
    u.updated_at
FROM users u
LEFT JOIN user_rewards uw ON u.id = uw.user_id
LEFT JOIN reward_levels rl ON uw.current_level_id = rl.id
WHERE u.is_active = true AND u.deleted_at IS NULL;

-- ============================================================================
-- VIEW: v_user_favorites
-- ============================================================================
-- User's favorite products with pricing
-- Used for: Favorites list, price monitoring
CREATE VIEW v_user_favorites AS
SELECT
    f.id as favorite_id,
    f.user_id,
    f.product_id,
    p.name as product_name,
    p.barcode,
    (SELECT MIN(current_price) FROM market_products WHERE product_id = f.product_id) as cheapest_price,
    (SELECT AVG(current_price) FROM market_products WHERE product_id = f.product_id) as avg_price,
    (SELECT COUNT(*) FROM market_products WHERE product_id = f.product_id AND is_available = true) as stores_available,
    f.created_at as added_at
FROM favorites f
JOIN products p ON f.product_id = p.id
WHERE p.is_active = true AND p.deleted_at IS NULL
ORDER BY f.created_at DESC;

-- ============================================================================
-- SUPERMARKET & ADMIN DASHBOARD VIEWS
-- ============================================================================

-- ============================================================================
-- VIEW: v_supermarket_dashboard
-- ============================================================================
-- Supermarket's key metrics and operational data
-- Used for: Supermarket dashboard
CREATE VIEW v_supermarket_dashboard AS
SELECT
    s.id as supermarket_id,
    s.name as supermarket_name,
    (SELECT COUNT(*) FROM branches b WHERE b.supermarket_id = s.id AND b.is_active = true) as active_branches,
    (SELECT COUNT(*) FROM market_products mp
     JOIN branches b ON mp.branch_id = b.id
     WHERE b.supermarket_id = s.id AND mp.is_available = true) as total_products,
    (SELECT COUNT(*) FROM price_history ph
     JOIN market_products mp ON ph.market_product_id = mp.id
     JOIN branches b ON mp.branch_id = b.id
     WHERE b.supermarket_id = s.id
     AND DATE(ph.created_at) = DATE('now')) as price_updates_today,
    sub.subscription_plan_id,
    sp.name as subscription_plan,
    sub.status as subscription_status,
    sub.end_date as subscription_end_date,
    sub.auto_renew,
    (SELECT AVG(current_price) FROM market_products mp
     JOIN branches b ON mp.branch_id = b.id
     WHERE b.supermarket_id = s.id AND mp.is_available = true) as avg_product_price
FROM supermarkets s
LEFT JOIN subscriptions sub ON s.id = sub.supermarket_id
LEFT JOIN subscription_plans sp ON sub.subscription_plan_id = sp.id
WHERE s.is_active = true AND s.deleted_at IS NULL;

-- ============================================================================
-- VIEW: v_admin_dashboard
-- ============================================================================
-- Platform-wide administrative metrics
-- Used for: Admin dashboard
CREATE VIEW v_admin_dashboard AS
SELECT
    (SELECT COUNT(*) FROM users WHERE is_active = true AND deleted_at IS NULL) as total_active_users,
    (SELECT COUNT(*) FROM users WHERE created_at >= DATE('now', '-1 day') AND deleted_at IS NULL) as new_users_today,
    (SELECT COUNT(*) FROM products WHERE is_active = true AND deleted_at IS NULL) as total_products,
    (SELECT COUNT(*) FROM supermarkets WHERE is_active = true AND deleted_at IS NULL) as total_active_supermarkets,
    (SELECT COUNT(*) FROM branches WHERE is_active = true AND deleted_at IS NULL) as total_active_branches,
    (SELECT COUNT(*) FROM search_history WHERE DATE(created_at) = DATE('now')) as searches_today,
    (SELECT COUNT(*) FROM price_history WHERE DATE(created_at) = DATE('now')) as price_updates_today,
    (SELECT COUNT(*) FROM coupon_redemptions WHERE status = 'success' AND DATE(created_at) = DATE('now')) as coupons_used_today,
    (SELECT COUNT(*) FROM notifications WHERE status IN ('pending', 'sent') AND deleted_at IS NULL) as pending_notifications,
    (SELECT SUM(amount) FROM reward_transactions WHERE status = 'completed' AND transaction_type = 'earn') as total_rewards_distributed;

-- ============================================================================
-- PROMOTION & COUPON VIEWS
-- ============================================================================

-- ============================================================================
-- VIEW: v_active_coupons
-- ============================================================================
-- Currently valid coupons available to users
-- Used for: Coupon listing, user eligibility checking
CREATE VIEW v_active_coupons AS
SELECT
    c.id as coupon_id,
    c.code,
    c.name as coupon_name,
    c.description,
    c.discount_type,
    c.discount_value,
    c.maximum_discount,
    c.minimum_order_amount,
    c.start_date,
    c.end_date,
    c.usage_limit,
    c.current_usage,
    c.status,
    (c.usage_limit - c.current_usage) as remaining_uses,
    (CASE WHEN c.usage_limit IS NULL THEN 'Unlimited'
           ELSE ROUND((c.current_usage * 100.0 / c.usage_limit), 1) || '%' END) as usage_percent,
    COUNT(DISTINCT ca.user_id) as assigned_users
FROM coupons c
LEFT JOIN coupon_assignments ca ON c.id = ca.coupon_id AND ca.is_active = true
WHERE c.status = 'active'
AND DATETIME('now') >= c.start_date
AND DATETIME('now') <= c.end_date
AND (c.usage_limit IS NULL OR c.current_usage < c.usage_limit)
GROUP BY c.id
ORDER BY c.start_date DESC;

-- ============================================================================
-- VIEW: v_active_promotions
-- ============================================================================
-- Currently active promotions with product and supermarket coverage
-- Used for: Promotion browsing, featured offers
CREATE VIEW v_active_promotions AS
SELECT
    p.id as promotion_id,
    p.name as promotion_name,
    p.description,
    p.promotion_type,
    p.start_date,
    p.end_date,
    p.is_active,
    (SELECT COUNT(*) FROM promotion_products WHERE promotion_id = p.id) as product_count,
    (SELECT COUNT(*) FROM promotion_supermarkets WHERE promotion_id = p.id) as supermarket_count,
    (SELECT COUNT(*) FROM promotion_products pp
     JOIN market_products mp ON pp.product_id = mp.product_id
     WHERE pp.promotion_id = p.id) as total_items_promoted
FROM promotions p
WHERE p.is_active = true
AND DATETIME('now') >= p.start_date
AND DATETIME('now') <= p.end_date
ORDER BY p.start_date DESC;

-- ============================================================================
-- REWARDS VIEWS
-- ============================================================================

-- ============================================================================
-- VIEW: v_reward_summary
-- ============================================================================
-- User's reward status and progress
-- Used for: Rewards dashboard
CREATE VIEW v_reward_summary AS
SELECT
    ur.user_id,
    u.username,
    u.display_name,
    ur.current_points,
    ur.current_level_id,
    rl.level_name,
    rl.minimum_points as level_minimum_points,
    rl.maximum_points as level_maximum_points,
    CASE WHEN rl.maximum_points IS NULL THEN NULL
           ELSE ROUND(((ur.current_points - rl.minimum_points) * 100.0 / (rl.maximum_points - rl.minimum_points)), 1)
           END as progress_to_next_level,
    (SELECT COUNT(*) FROM user_achievements WHERE user_id = ur.user_id) as achievements_unlocked,
    ur.total_earned,
    ur.total_redeemed,
    (ur.total_earned - ur.total_redeemed) as net_points_earned
FROM user_rewards ur
JOIN users u ON ur.user_id = u.id
LEFT JOIN reward_levels rl ON ur.current_level_id = rl.id
WHERE u.is_active = true AND u.deleted_at IS NULL
ORDER BY ur.current_points DESC;

-- ============================================================================
-- PRICE ANALYSIS VIEWS
-- ============================================================================

-- ============================================================================
-- VIEW: v_price_changes_today
-- ============================================================================
-- All price changes that occurred today
-- Used for: Today's price updates report, trending prices
CREATE VIEW v_price_changes_today AS
SELECT
    ph.id as change_id,
    p.name as product_name,
    p.barcode,
    b.branch_name,
    s.name as supermarket_name,
    ph.old_price,
    ph.new_price,
    ph.price_difference,
    ph.percentage_change,
    ph.old_discount_percent,
    ph.new_discount_percent,
    pcr.reason_name as change_reason,
    u.username as changed_by,
    ph.created_at,
    ph.effective_date
FROM price_history ph
JOIN market_products mp ON ph.market_product_id = mp.id
JOIN products p ON mp.product_id = p.id
JOIN branches b ON mp.branch_id = b.id
JOIN supermarkets s ON b.supermarket_id = s.id
JOIN price_change_reasons pcr ON ph.change_reason_id = pcr.id
LEFT JOIN users u ON ph.changed_by_user_id = u.id
WHERE DATE(ph.created_at) = DATE('now')
ORDER BY ph.created_at DESC;

-- ============================================================================
-- VIEW: v_latest_price_updates
-- ============================================================================
-- Most recent price updates across the platform
-- Used for: Activity feed, recent updates
CREATE VIEW v_latest_price_updates AS
SELECT
    ph.id as change_id,
    p.name as product_name,
    p.barcode,
    b.branch_name,
    s.name as supermarket_name,
    ph.old_price,
    ph.new_price,
    ph.price_difference,
    CASE WHEN ph.price_difference < 0 THEN '📉 Price Down'
         WHEN ph.price_difference > 0 THEN '📈 Price Up'
         ELSE '➡️ Price Same' END as change_type,
    ph.percentage_change,
    pcr.reason_name as change_reason,
    ph.created_at,
    DATE(ph.created_at) as change_date
FROM price_history ph
JOIN market_products mp ON ph.market_product_id = mp.id
JOIN products p ON mp.product_id = p.id
JOIN branches b ON mp.branch_id = b.id
JOIN supermarkets s ON b.supermarket_id = s.id
JOIN price_change_reasons pcr ON ph.change_reason_id = pcr.id
ORDER BY ph.created_at DESC
LIMIT 100;

COMMIT;

-- End of Migration 018
