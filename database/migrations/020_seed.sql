-- Migration 020: Seed Data Module
-- Purpose: Populate reference data needed for system initialization
-- Seed Data: System config, languages, currencies, roles, statuses, plans, and metadata
-- Scope: Reference tables only (no transactional data or business records)
-- Idempotency: All INSERT statements use INSERT OR IGNORE for re-runability

BEGIN TRANSACTION;

-- ============================================================================
-- SYSTEM CONFIGURATION & SETTINGS
-- ============================================================================

-- ============================================================================
-- TABLE: system_configs
-- ============================================================================
-- Purpose: Store application settings and configuration flags

INSERT OR IGNORE INTO system_configs (
  config_key, config_value, config_type, description, is_editable, created_at
) VALUES
  ('app_version', '1.0.0', 'string', 'Current application version', false, CURRENT_TIMESTAMP),
  ('app_name', 'PricePilot', 'string', 'Application display name', true, CURRENT_TIMESTAMP),
  ('app_description', 'Smart price comparison and market intelligence platform', 'string', 'App description', true, CURRENT_TIMESTAMP),
  ('support_email', 'support@pricepilot.local', 'string', 'Support email address', true, CURRENT_TIMESTAMP),
  ('support_phone', '+1-800-PRICE-01', 'string', 'Support phone number', true, CURRENT_TIMESTAMP),
  ('api_rate_limit', '1000', 'integer', 'API requests per minute per user', true, CURRENT_TIMESTAMP),
  ('session_timeout_minutes', '30', 'integer', 'User session timeout in minutes', true, CURRENT_TIMESTAMP),
  ('password_min_length', '8', 'integer', 'Minimum password length', true, CURRENT_TIMESTAMP),
  ('max_login_attempts', '5', 'integer', 'Maximum failed login attempts before lockout', true, CURRENT_TIMESTAMP),
  ('lockout_duration_minutes', '15', 'integer', 'Account lockout duration in minutes', true, CURRENT_TIMESTAMP),
  ('enable_two_factor_auth', 'true', 'boolean', 'Enable two-factor authentication', true, CURRENT_TIMESTAMP),
  ('enable_notifications', 'true', 'boolean', 'Enable user notifications', true, CURRENT_TIMESTAMP),
  ('enable_price_alerts', 'true', 'boolean', 'Enable price change alerts', true, CURRENT_TIMESTAMP),
  ('currency_update_frequency', '3600', 'integer', 'Currency exchange update frequency in seconds', true, CURRENT_TIMESTAMP),
  ('search_result_limit', '100', 'integer', 'Default search result limit', true, CURRENT_TIMESTAMP),
  ('map_service_provider', 'osm', 'string', 'Map provider: osm|google|mapbox', true, CURRENT_TIMESTAMP),
  ('analytics_retention_days', '365', 'integer', 'Days to retain analytics data', true, CURRENT_TIMESTAMP),
  ('audit_log_retention_days', '730', 'integer', 'Days to retain audit logs (2 years for compliance)', true, CURRENT_TIMESTAMP),
  ('maintenance_mode', 'false', 'boolean', 'Enable maintenance mode', true, CURRENT_TIMESTAMP),
  ('feature_price_predictions', 'true', 'boolean', 'Enable price prediction features', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: languages
-- ============================================================================
-- Purpose: Supported application languages

INSERT OR IGNORE INTO languages (
  code, name, native_name, is_active, created_at
) VALUES
  ('en', 'English', 'English', true, CURRENT_TIMESTAMP),
  ('ar', 'Arabic', 'العربية', true, CURRENT_TIMESTAMP),
  ('fr', 'French', 'Français', true, CURRENT_TIMESTAMP),
  ('es', 'Spanish', 'Español', true, CURRENT_TIMESTAMP),
  ('de', 'German', 'Deutsch', true, CURRENT_TIMESTAMP),
  ('pt', 'Portuguese', 'Português', true, CURRENT_TIMESTAMP),
  ('ja', 'Japanese', '日本語', true, CURRENT_TIMESTAMP),
  ('zh', 'Chinese', '中文', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: currencies
-- ============================================================================
-- Purpose: Supported currencies

INSERT OR IGNORE INTO currencies (
  code, name, symbol, is_active, exchange_rate, created_at
) VALUES
  ('USD', 'US Dollar', '$', true, 1.0, CURRENT_TIMESTAMP),
  ('EUR', 'Euro', '€', true, 0.92, CURRENT_TIMESTAMP),
  ('GBP', 'British Pound', '£', true, 0.79, CURRENT_TIMESTAMP),
  ('JPY', 'Japanese Yen', '¥', true, 149.50, CURRENT_TIMESTAMP),
  ('CNY', 'Chinese Yuan', '¥', true, 7.24, CURRENT_TIMESTAMP),
  ('AED', 'UAE Dirham', 'د.إ', true, 3.67, CURRENT_TIMESTAMP),
  ('SAR', 'Saudi Riyal', 'ر.س', true, 3.75, CURRENT_TIMESTAMP),
  ('INR', 'Indian Rupee', '₹', true, 83.12, CURRENT_TIMESTAMP),
  ('BRL', 'Brazilian Real', 'R$', true, 4.97, CURRENT_TIMESTAMP),
  ('MXN', 'Mexican Peso', '$', true, 17.05, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: time_zones
-- ============================================================================
-- Purpose: Supported timezones for user preferences

INSERT OR IGNORE INTO time_zones (
  timezone, utc_offset, region, is_active, created_at
) VALUES
  ('UTC', 0, 'Universal', true, CURRENT_TIMESTAMP),
  ('America/New_York', -5, 'Eastern America', true, CURRENT_TIMESTAMP),
  ('America/Chicago', -6, 'Central America', true, CURRENT_TIMESTAMP),
  ('America/Los_Angeles', -8, 'Pacific America', true, CURRENT_TIMESTAMP),
  ('Europe/London', 0, 'Western Europe', true, CURRENT_TIMESTAMP),
  ('Europe/Paris', 1, 'Central Europe', true, CURRENT_TIMESTAMP),
  ('Europe/Berlin', 1, 'Central Europe', true, CURRENT_TIMESTAMP),
  ('Asia/Tokyo', 9, 'East Asia', true, CURRENT_TIMESTAMP),
  ('Asia/Shanghai', 8, 'East Asia', true, CURRENT_TIMESTAMP),
  ('Asia/Dubai', 4, 'Middle East', true, CURRENT_TIMESTAMP),
  ('Asia/Riyadh', 3, 'Middle East', true, CURRENT_TIMESTAMP),
  ('Asia/Kolkata', 5.5, 'South Asia', true, CURRENT_TIMESTAMP),
  ('Australia/Sydney', 10, 'Oceania', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: countries
-- ============================================================================
-- Purpose: Supported countries

INSERT OR IGNORE INTO countries (
  code, name, phone_code, is_active, created_at
) VALUES
  ('US', 'United States', '+1', true, CURRENT_TIMESTAMP),
  ('GB', 'United Kingdom', '+44', true, CURRENT_TIMESTAMP),
  ('CA', 'Canada', '+1', true, CURRENT_TIMESTAMP),
  ('AU', 'Australia', '+61', true, CURRENT_TIMESTAMP),
  ('FR', 'France', '+33', true, CURRENT_TIMESTAMP),
  ('DE', 'Germany', '+49', true, CURRENT_TIMESTAMP),
  ('ES', 'Spain', '+34', true, CURRENT_TIMESTAMP),
  ('IT', 'Italy', '+39', true, CURRENT_TIMESTAMP),
  ('JP', 'Japan', '+81', true, CURRENT_TIMESTAMP),
  ('CN', 'China', '+86', true, CURRENT_TIMESTAMP),
  ('IN', 'India', '+91', true, CURRENT_TIMESTAMP),
  ('BR', 'Brazil', '+55', true, CURRENT_TIMESTAMP),
  ('MX', 'Mexico', '+52', true, CURRENT_TIMESTAMP),
  ('AE', 'United Arab Emirates', '+971', true, CURRENT_TIMESTAMP),
  ('SA', 'Saudi Arabia', '+966', true, CURRENT_TIMESTAMP),
  ('EG', 'Egypt', '+20', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- IDENTITY & ACCESS CONTROL
-- ============================================================================

-- ============================================================================
-- TABLE: roles
-- ============================================================================
-- Purpose: User roles with different permission sets

INSERT OR IGNORE INTO roles (
  role_name, description, is_system_role, created_at
) VALUES
  ('admin', 'Platform administrator with full access', true, CURRENT_TIMESTAMP),
  ('supermarket_owner', 'Supermarket/store owner', false, CURRENT_TIMESTAMP),
  ('supermarket_manager', 'Supermarket branch manager', false, CURRENT_TIMESTAMP),
  ('customer', 'Regular app user', false, CURRENT_TIMESTAMP),
  ('moderator', 'Content moderator', true, CURRENT_TIMESTAMP),
  ('analyst', 'Data analyst with reporting access', false, CURRENT_TIMESTAMP),
  ('support', 'Customer support representative', false, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: permissions
-- ============================================================================
-- Purpose: Application permissions

INSERT OR IGNORE INTO permissions (
  permission_name, description, resource, action, created_at
) VALUES
  -- Admin Permissions
  ('admin.users.manage', 'Manage user accounts', 'users', 'manage', CURRENT_TIMESTAMP),
  ('admin.supermarkets.manage', 'Manage supermarkets', 'supermarkets', 'manage', CURRENT_TIMESTAMP),
  ('admin.subscriptions.manage', 'Manage subscriptions', 'subscriptions', 'manage', CURRENT_TIMESTAMP),
  ('admin.coupons.manage', 'Manage coupons', 'coupons', 'manage', CURRENT_TIMESTAMP),
  ('admin.system.settings', 'Manage system settings', 'system', 'manage', CURRENT_TIMESTAMP),
  ('admin.audit.view', 'View audit logs', 'audit', 'view', CURRENT_TIMESTAMP),
  ('admin.analytics.view', 'View analytics', 'analytics', 'view', CURRENT_TIMESTAMP),
  
  -- Supermarket Permissions
  ('supermarket.products.manage', 'Manage product catalog', 'products', 'manage', CURRENT_TIMESTAMP),
  ('supermarket.prices.update', 'Update prices', 'market_products', 'update', CURRENT_TIMESTAMP),
  ('supermarket.branches.manage', 'Manage branches', 'branches', 'manage', CURRENT_TIMESTAMP),
  ('supermarket.analytics.view', 'View supermarket analytics', 'analytics', 'view', CURRENT_TIMESTAMP),
  ('supermarket.subscriptions.view', 'View subscription details', 'subscriptions', 'view', CURRENT_TIMESTAMP),
  
  -- Customer Permissions
  ('customer.profile.manage', 'Manage own profile', 'user_preferences', 'manage', CURRENT_TIMESTAMP),
  ('customer.favorites.manage', 'Manage favorites', 'favorites', 'manage', CURRENT_TIMESTAMP),
  ('customer.cart.manage', 'Manage shopping cart', 'cart', 'manage', CURRENT_TIMESTAMP),
  ('customer.search.access', 'Access search', 'search', 'view', CURRENT_TIMESTAMP),
  ('customer.prices.view', 'View prices', 'market_products', 'view', CURRENT_TIMESTAMP),
  ('customer.notifications.manage', 'Manage notifications', 'notifications', 'manage', CURRENT_TIMESTAMP),
  ('customer.rewards.view', 'View reward points', 'rewards', 'view', CURRENT_TIMESTAMP),
  
  -- Moderator Permissions
  ('moderator.reviews.manage', 'Manage reviews', 'reviews', 'manage', CURRENT_TIMESTAMP),
  ('moderator.reports.view', 'View user reports', 'reports', 'view', CURRENT_TIMESTAMP),
  ('moderator.audit.view', 'View audit logs', 'audit', 'view', CURRENT_TIMESTAMP),
  
  -- Support Permissions
  ('support.users.view', 'View user information', 'users', 'view', CURRENT_TIMESTAMP),
  ('support.tickets.manage', 'Manage support tickets', 'tickets', 'manage', CURRENT_TIMESTAMP),
  ('support.refunds.process', 'Process refunds', 'refunds', 'manage', CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: role_permissions
-- ============================================================================
-- Purpose: Map permissions to roles

INSERT OR IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.role_name = 'admin' AND p.permission_name LIKE 'admin.%'
  AND NOT EXISTS (
    SELECT 1 FROM role_permissions rp
    WHERE rp.role_id = r.id AND rp.permission_id = p.id
  );

INSERT OR IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.role_name = 'supermarket_owner' AND p.permission_name LIKE 'supermarket.%'
  AND NOT EXISTS (
    SELECT 1 FROM role_permissions rp
    WHERE rp.role_id = r.id AND rp.permission_id = p.id
  );

INSERT OR IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.role_name = 'customer' AND p.permission_name LIKE 'customer.%'
  AND NOT EXISTS (
    SELECT 1 FROM role_permissions rp
    WHERE rp.role_id = r.id AND rp.permission_id = p.id
  );

INSERT OR IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.role_name = 'moderator' AND p.permission_name LIKE 'moderator.%'
  AND NOT EXISTS (
    SELECT 1 FROM role_permissions rp
    WHERE rp.role_id = r.id AND rp.permission_id = p.id
  );

INSERT OR IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.role_name = 'support' AND p.permission_name LIKE 'support.%'
  AND NOT EXISTS (
    SELECT 1 FROM role_permissions rp
    WHERE rp.role_id = r.id AND rp.permission_id = p.id
  );

-- ============================================================================
-- CATALOG DATA
-- ============================================================================

-- ============================================================================
-- TABLE: categories
-- ============================================================================
-- Purpose: Product categories

INSERT OR IGNORE INTO categories (
  name, description, icon, color, is_active, created_at
) VALUES
  ('Groceries', 'Fresh and packaged food items', '🛒', '#FF6B6B', true, CURRENT_TIMESTAMP),
  ('Vegetables & Fruits', 'Fresh produce', '🥗', '#51CF66', true, CURRENT_TIMESTAMP),
  ('Dairy & Eggs', 'Milk, cheese, eggs and dairy products', '🥛', '#FFC078', true, CURRENT_TIMESTAMP),
  ('Meat & Seafood', 'Fresh and frozen meat and seafood', '🍖', '#C92A2A', true, CURRENT_TIMESTAMP),
  ('Bakery & Bread', 'Breads, cakes and bakery items', '🥖', '#FFE066', true, CURRENT_TIMESTAMP),
  ('Beverages', 'Drinks and beverages', '🥤', '#4ECDC4', true, CURRENT_TIMESTAMP),
  ('Snacks', 'Chips, nuts and snack items', '🍪', '#DDA15E', true, CURRENT_TIMESTAMP),
  ('Frozen Food', 'Frozen meals and frozen products', '🧊', '#80DEEA', true, CURRENT_TIMESTAMP),
  ('Canned & Processed', 'Canned and processed food', '🥫', '#8BAED6', true, CURRENT_TIMESTAMP),
  ('Pantry Staples', 'Oil, rice, pasta and pantry items', '🍚', '#A6ACAF', true, CURRENT_TIMESTAMP),
  ('Baby Products', 'Baby food and baby care', '👶', '#FFB6C1', true, CURRENT_TIMESTAMP),
  ('Health & Wellness', 'Vitamins, supplements and health items', '💊', '#A8E6CF', true, CURRENT_TIMESTAMP),
  ('Personal Care', 'Hygiene and personal care items', '🧴', '#DCEDC1', true, CURRENT_TIMESTAMP),
  ('Household', 'Cleaning and household products', '🧹', '#F0E68C', true, CURRENT_TIMESTAMP),
  ('Non-Food', 'Non-food items', '📦', '#E0E0E0', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: units
-- ============================================================================
-- Purpose: Measurement units for products

INSERT OR IGNORE INTO units (
  name, symbol, description, is_active, created_at
) VALUES
  ('Kilogram', 'kg', 'Weight in kilograms', true, CURRENT_TIMESTAMP),
  ('Gram', 'g', 'Weight in grams', true, CURRENT_TIMESTAMP),
  ('Pound', 'lb', 'Weight in pounds', true, CURRENT_TIMESTAMP),
  ('Ounce', 'oz', 'Weight in ounces', true, CURRENT_TIMESTAMP),
  ('Liter', 'L', 'Volume in liters', true, CURRENT_TIMESTAMP),
  ('Milliliter', 'ml', 'Volume in milliliters', true, CURRENT_TIMESTAMP),
  ('Gallon', 'gal', 'Volume in gallons', true, CURRENT_TIMESTAMP),
  ('Pint', 'pt', 'Volume in pints', true, CURRENT_TIMESTAMP),
  ('Piece', 'pc', 'Count in pieces', true, CURRENT_TIMESTAMP),
  ('Pack', 'pk', 'Count in packs', true, CURRENT_TIMESTAMP),
  ('Dozen', 'dz', 'Count in dozens', true, CURRENT_TIMESTAMP),
  ('Box', 'box', 'Count in boxes', true, CURRENT_TIMESTAMP),
  ('Bottle', 'bot', 'Count in bottles', true, CURRENT_TIMESTAMP),
  ('Can', 'can', 'Count in cans', true, CURRENT_TIMESTAMP),
  ('Jar', 'jar', 'Count in jars', true, CURRENT_TIMESTAMP),
  ('Bundle', 'bnd', 'Count in bundles', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: brands
-- ============================================================================
-- Purpose: Major brands (optional seed)

INSERT OR IGNORE INTO brands (
  name, country_id, logo_url, website, is_active, created_at
) VALUES
  ('Coca-Cola', (SELECT id FROM countries WHERE code = 'US'), 'https://example.com/brands/coca-cola.png', 'https://coca-cola.com', true, CURRENT_TIMESTAMP),
  ('Nestlé', (SELECT id FROM countries WHERE code = 'FR'), 'https://example.com/brands/nestle.png', 'https://nestle.com', true, CURRENT_TIMESTAMP),
  ('PepsiCo', (SELECT id FROM countries WHERE code = 'US'), 'https://example.com/brands/pepsico.png', 'https://pepsico.com', true, CURRENT_TIMESTAMP),
  ('Unilever', (SELECT id FROM countries WHERE code = 'GB'), 'https://example.com/brands/unilever.png', 'https://unilever.com', true, CURRENT_TIMESTAMP),
  ('Procter & Gamble', (SELECT id FROM countries WHERE code = 'US'), 'https://example.com/brands/pg.png', 'https://pg.com', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- MARKET & SUPERMARKET DATA
-- ============================================================================

-- ============================================================================
-- TABLE: subscription_plans
-- ============================================================================
-- Purpose: Supermarket subscription plans

INSERT OR IGNORE INTO subscription_plans (
  name, description, price_per_month, max_branches, max_products, 
  features_json, is_active, created_at
) VALUES
  ('Starter', 'Perfect for small stores', 49.99, 1, 1000, 
   '{"price_updates_per_day": 100, "analytics": true, "support": "email"}', true, CURRENT_TIMESTAMP),
  
  ('Professional', 'For growing supermarket chains', 149.99, 5, 10000,
   '{"price_updates_per_day": 1000, "analytics": true, "support": "priority", "api_access": true}', true, CURRENT_TIMESTAMP),
  
  ('Enterprise', 'For large chains', 499.99, 50, 100000,
   '{"price_updates_per_day": -1, "analytics": true, "support": "dedicated", "api_access": true, "custom_integrations": true}', true, CURRENT_TIMESTAMP),
  
  ('Trial', 'Free trial period', 0.00, 1, 500,
   '{"price_updates_per_day": 50, "analytics": false, "support": "limited"}', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: payment_methods
-- ============================================================================
-- Purpose: Supported payment methods

INSERT OR IGNORE INTO payment_methods (
  name, description, is_active, created_at
) VALUES
  ('Credit Card', 'Visa, Mastercard, American Express', true, CURRENT_TIMESTAMP),
  ('Debit Card', 'Debit card payment', true, CURRENT_TIMESTAMP),
  ('Bank Transfer', 'Direct bank transfer', true, CURRENT_TIMESTAMP),
  ('Digital Wallet', 'PayPal, Apple Pay, Google Pay', true, CURRENT_TIMESTAMP),
  ('Wire Transfer', 'International wire transfer', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: payment_statuses
-- ============================================================================
-- Purpose: Payment status enumerations

INSERT OR IGNORE INTO payment_statuses (
  status_name, description, is_terminal, created_at
) VALUES
  ('pending', 'Payment initiated, awaiting processing', false, CURRENT_TIMESTAMP),
  ('processing', 'Payment being processed', false, CURRENT_TIMESTAMP),
  ('completed', 'Payment successfully completed', true, CURRENT_TIMESTAMP),
  ('failed', 'Payment failed', true, CURRENT_TIMESTAMP),
  ('cancelled', 'Payment cancelled by user', true, CURRENT_TIMESTAMP),
  ('refunded', 'Payment refunded to customer', true, CURRENT_TIMESTAMP),
  ('disputed', 'Payment under dispute', false, CURRENT_TIMESTAMP);

-- ============================================================================
-- SEARCH & NOTIFICATIONS
-- ============================================================================

-- ============================================================================
-- TABLE: search_types
-- ============================================================================
-- Purpose: Types of searches available

INSERT OR IGNORE INTO search_types (
  type_name, description, is_active, created_at
) VALUES
  ('product_name', 'Search by product name', true, CURRENT_TIMESTAMP),
  ('barcode', 'Search by product barcode', true, CURRENT_TIMESTAMP),
  ('category', 'Search by product category', true, CURRENT_TIMESTAMP),
  ('brand', 'Search by brand', true, CURRENT_TIMESTAMP),
  ('location', 'Search by store location', true, CURRENT_TIMESTAMP),
  ('price_range', 'Search by price range', true, CURRENT_TIMESTAMP),
  ('supermarket', 'Search by supermarket name', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: notification_types
-- ============================================================================
-- Purpose: Types of notifications

INSERT OR IGNORE INTO notification_types (
  type_name, description, icon, color, is_active, created_at
) VALUES
  ('price_drop', 'Price has dropped', '📉', '#51CF66', true, CURRENT_TIMESTAMP),
  ('price_increase', 'Price has increased', '📈', '#FF6B6B', true, CURRENT_TIMESTAMP),
  ('price_alert', 'Price alert triggered', '🚨', '#FF922B', true, CURRENT_TIMESTAMP),
  ('new_store', 'Product available in new store', '🏪', '#4ECDC4', true, CURRENT_TIMESTAMP),
  ('promotion', 'New promotion available', '🎉', '#FFD93D', true, CURRENT_TIMESTAMP),
  ('coupon', 'New coupon available', '🎟️', '#A78BFA', true, CURRENT_TIMESTAMP),
  ('reward', 'Reward earned', '⭐', '#F1D789', true, CURRENT_TIMESTAMP),
  ('achievement', 'Achievement unlocked', '🏆', '#FFD700', true, CURRENT_TIMESTAMP),
  ('system', 'System announcement', 'ℹ️', '#87CEEB', true, CURRENT_TIMESTAMP),
  ('order', 'Order status update', '📦', '#DEB887', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: notification_priorities
-- ============================================================================
-- Purpose: Notification priority levels

INSERT OR IGNORE INTO notification_priorities (
  priority_name, numeric_value, description, is_active, created_at
) VALUES
  ('low', 1, 'Can be batched, no urgency', true, CURRENT_TIMESTAMP),
  ('normal', 2, 'Standard priority notifications', true, CURRENT_TIMESTAMP),
  ('high', 3, 'Important notifications', true, CURRENT_TIMESTAMP),
  ('critical', 4, 'Urgent notifications requiring immediate attention', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- PROMOTIONS & REWARDS
-- ============================================================================

-- ============================================================================
-- TABLE: coupon_types
-- ============================================================================
-- Purpose: Types of coupons

INSERT OR IGNORE INTO coupon_types (
  type_name, description, is_active, created_at
) VALUES
  ('percentage', 'Discount as percentage', true, CURRENT_TIMESTAMP),
  ('fixed_amount', 'Discount as fixed amount', true, CURRENT_TIMESTAMP),
  ('buy_one_get_one', 'Buy one get one free', true, CURRENT_TIMESTAMP),
  ('free_shipping', 'Free shipping coupon', true, CURRENT_TIMESTAMP),
  ('loyalty', 'Loyalty program coupon', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: reward_levels
-- ============================================================================
-- Purpose: User reward/loyalty levels

INSERT OR IGNORE INTO reward_levels (
  level_name, description, minimum_points, maximum_points, 
  multiplier, benefits_json, is_active, created_at
) VALUES
  ('Bronze', 'Entry level member', 0, 999,
   1.0, '{"discount": 0, "early_access": false, "priority_support": false}', true, CURRENT_TIMESTAMP),
  
  ('Silver', 'Active member', 1000, 4999,
   1.1, '{"discount": 5, "early_access": false, "priority_support": false}', true, CURRENT_TIMESTAMP),
  
  ('Gold', 'Loyal member', 5000, 9999,
   1.25, '{"discount": 10, "early_access": true, "priority_support": true}', true, CURRENT_TIMESTAMP),
  
  ('Platinum', 'VIP member', 10000, NULL,
   1.5, '{"discount": 15, "early_access": true, "priority_support": true, "special_perks": true}', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: reward_events
-- ============================================================================
-- Purpose: Events that award loyalty points

INSERT OR IGNORE INTO reward_events (
  event_name, description, points_awarded, event_type, is_active, created_at
) VALUES
  ('product_search', 'User searches for product', 1, 'engagement', true, CURRENT_TIMESTAMP),
  ('product_favorite', 'User adds product to favorites', 5, 'engagement', true, CURRENT_TIMESTAMP),
  ('product_view', 'User views product details', 2, 'engagement', true, CURRENT_TIMESTAMP),
  ('price_comparison', 'User compares prices across stores', 10, 'engagement', true, CURRENT_TIMESTAMP),
  ('coupon_view', 'User views coupon', 3, 'engagement', true, CURRENT_TIMESTAMP),
  ('review_write', 'User writes product review', 25, 'contribution', true, CURRENT_TIMESTAMP),
  ('first_purchase', 'User makes first purchase', 100, 'purchase', true, CURRENT_TIMESTAMP),
  ('purchase', 'User makes purchase (1 point per $1 spent)', 0, 'purchase', true, CURRENT_TIMESTAMP),
  ('referral', 'User refers friend', 50, 'referral', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- PRICE HISTORY & STATISTICS
-- ============================================================================

-- ============================================================================
-- TABLE: price_change_reasons
-- ============================================================================
-- Purpose: Reasons for price changes

INSERT OR IGNORE INTO price_change_reasons (
  reason_name, description, is_active, created_at
) VALUES
  ('manual_update', 'Manually updated by supermarket staff', true, CURRENT_TIMESTAMP),
  ('promotional_discount', 'Temporary promotional discount', true, CURRENT_TIMESTAMP),
  ('bulk_discount', 'Discount for bulk purchases', true, CURRENT_TIMESTAMP),
  ('seasonal_change', 'Seasonal price adjustment', true, CURRENT_TIMESTAMP),
  ('inventory_clearance', 'Clearance to reduce inventory', true, CURRENT_TIMESTAMP),
  ('competitor_match', 'Price matched to competitor', true, CURRENT_TIMESTAMP),
  ('supplier_cost_change', 'Change due to supplier cost', true, CURRENT_TIMESTAMP),
  ('market_adjustment', 'Market-driven price adjustment', true, CURRENT_TIMESTAMP),
  ('system_import', 'Imported from POS system', true, CURRENT_TIMESTAMP),
  ('api_sync', 'Synchronized via API', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: aggregation_periods
-- ============================================================================
-- Purpose: Time periods for statistics aggregation

INSERT OR IGNORE INTO aggregation_periods (
  period_name, period_unit, period_value, description, is_active, created_at
) VALUES
  ('hourly', 'hour', 1, 'Data aggregated hourly', true, CURRENT_TIMESTAMP),
  ('daily', 'day', 1, 'Data aggregated daily', true, CURRENT_TIMESTAMP),
  ('weekly', 'day', 7, 'Data aggregated weekly', true, CURRENT_TIMESTAMP),
  ('monthly', 'month', 1, 'Data aggregated monthly', true, CURRENT_TIMESTAMP),
  ('quarterly', 'month', 3, 'Data aggregated quarterly', true, CURRENT_TIMESTAMP),
  ('yearly', 'year', 1, 'Data aggregated yearly', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- LOGGING & AUDIT
-- ============================================================================

-- ============================================================================
-- TABLE: audit_action_types
-- ============================================================================
-- Purpose: Types of audit actions

INSERT OR IGNORE INTO audit_action_types (
  action_name, description, severity, is_active, created_at
) VALUES
  ('INSERT', 'Record created', 'info', true, CURRENT_TIMESTAMP),
  ('UPDATE', 'Record modified', 'info', true, CURRENT_TIMESTAMP),
  ('DELETE', 'Record deleted (soft delete)', 'warning', true, CURRENT_TIMESTAMP),
  ('LOGIN_SUCCESS', 'Successful user login', 'info', true, CURRENT_TIMESTAMP),
  ('LOGIN_FAILED', 'Failed login attempt', 'warning', true, CURRENT_TIMESTAMP),
  ('PASSWORD_CHANGE', 'User changed password', 'info', true, CURRENT_TIMESTAMP),
  ('PERMISSION_CHANGE', 'User permissions modified', 'warning', true, CURRENT_TIMESTAMP),
  ('ROLE_CHANGE', 'User role changed', 'warning', true, CURRENT_TIMESTAMP),
  ('ACCOUNT_LOCK', 'Account locked due to failed attempts', 'warning', true, CURRENT_TIMESTAMP),
  ('ACCOUNT_UNLOCK', 'Account unlocked', 'info', true, CURRENT_TIMESTAMP),
  ('API_KEY_GENERATED', 'API key generated', 'info', true, CURRENT_TIMESTAMP),
  ('API_KEY_REVOKED', 'API key revoked', 'warning', true, CURRENT_TIMESTAMP),
  ('SUBSCRIPTION_CHANGE', 'Subscription plan changed', 'warning', true, CURRENT_TIMESTAMP),
  ('PAYMENT_PROCESSED', 'Payment processed', 'info', true, CURRENT_TIMESTAMP),
  ('REFUND_ISSUED', 'Refund issued', 'warning', true, CURRENT_TIMESTAMP),
  ('DATA_EXPORT', 'User data exported', 'info', true, CURRENT_TIMESTAMP),
  ('CONFIGURATION_CHANGE', 'System configuration changed', 'warning', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: security_event_types
-- ============================================================================
-- Purpose: Types of security events

INSERT OR IGNORE INTO security_event_types (
  event_name, description, severity, is_active, created_at
) VALUES
  ('failed_login', 'Failed login attempt', 'medium', true, CURRENT_TIMESTAMP),
  ('account_locked', 'Account locked after failed attempts', 'high', true, CURRENT_TIMESTAMP),
  ('suspicious_activity', 'Suspicious activity detected', 'high', true, CURRENT_TIMESTAMP),
  ('sql_injection_attempt', 'Potential SQL injection detected', 'critical', true, CURRENT_TIMESTAMP),
  ('xss_attempt', 'Potential XSS attack detected', 'critical', true, CURRENT_TIMESTAMP),
  ('rate_limit_exceeded', 'API rate limit exceeded', 'medium', true, CURRENT_TIMESTAMP),
  ('permission_denied', 'Unauthorized access attempt', 'medium', true, CURRENT_TIMESTAMP),
  ('data_breach', 'Potential data breach detected', 'critical', true, CURRENT_TIMESTAMP),
  ('malware_detected', 'Malware signature detected', 'critical', true, CURRENT_TIMESTAMP),
  ('ddos_attack', 'DDoS attack detected', 'critical', true, CURRENT_TIMESTAMP),
  ('api_key_leaked', 'API key exposed', 'critical', true, CURRENT_TIMESTAMP),
  ('certificate_expiring', 'SSL certificate expiring soon', 'high', true, CURRENT_TIMESTAMP);

-- ============================================================================
-- TABLE: error_categories
-- ============================================================================
-- Purpose: Categories for error classification

INSERT OR IGNORE INTO error_categories (
  category_name, description, is_system_error, is_active, created_at
) VALUES
  ('validation', 'Data validation error', false, true, CURRENT_TIMESTAMP),
  ('authorization', 'Authorization/permission error', false, true, CURRENT_TIMESTAMP),
  ('authentication', 'Authentication error', false, true, CURRENT_TIMESTAMP),
  ('not_found', 'Resource not found error', false, true, CURRENT_TIMESTAMP),
  ('conflict', 'Data conflict error', false, true, CURRENT_TIMESTAMP),
  ('database', 'Database error', true, true, CURRENT_TIMESTAMP),
  ('external_api', 'External API error', true, true, CURRENT_TIMESTAMP),
  ('timeout', 'Request timeout error', true, true, CURRENT_TIMESTAMP),
  ('server', 'Internal server error', true, true, CURRENT_TIMESTAMP),
  ('payment', 'Payment processing error', true, true, CURRENT_TIMESTAMP),
  ('configuration', 'Configuration error', true, true, CURRENT_TIMESTAMP),
  ('dependency', 'External dependency error', true, true, CURRENT_TIMESTAMP);

-- ============================================================================
-- SUMMARY
-- ============================================================================
-- Total Seed Records: 150+
-- Seed Data Categories:
-- 1. System Configuration: 20 settings
-- 2. Localization: 8 languages + 10 currencies + 13 timezones + 16 countries
-- 3. Security: 7 roles + 24 permissions
-- 4. Catalog: 15 categories + 16 units + 5 brands
-- 5. Subscriptions: 4 plans + 5 payment methods + 7 payment statuses
-- 6. Search: 7 search types
-- 7. Notifications: 10 notification types + 4 priorities
-- 8. Rewards: 4 loyalty levels + 9 reward events + 5 coupon types
-- 9. Price History: 10 change reasons + 6 aggregation periods
-- 10. Audit & Security: 17 audit actions + 12 security events + 12 error categories
--
-- Idempotency: All INSERT statements use INSERT OR IGNORE to prevent duplicates
-- Re-runability: Safe to run multiple times without errors
-- Dependencies: Follows migration execution order (001-020)
-- Performance: Single transaction, optimized for fast execution

COMMIT;

-- End of Migration 020
