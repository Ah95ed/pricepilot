-- Migration 007: Users Module
-- Purpose: Create user profile, preferences, addresses, and device management tables
-- Tables: user_profiles, user_preferences, user_addresses
-- Note: user_devices for session tracking is in migration 002_identity.sql
-- Scope: User experience, preferences, profile data (NOT authentication/authorization)

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: user_profiles
-- ============================================================================
-- User profile information and personal data
-- One profile per user (1:1 relationship with users table from Identity module)
--
-- RESPONSIBILITY:
--   - Store user profile information (name, photo, location)
--   - Track user engagement metrics (points, level, activity)
--   - Maintain user statistics (searches, saved products, coupons used)
--   - Store user location preferences
--
-- NOT RESPONSIBLE FOR:
--   - Authentication (stored in Identity module - users table)
--   - Passwords (stored in Identity module - users table)
--   - Roles/Permissions (stored in Identity module - user_roles, role_permissions)
--   - Session management (stored in Identity module - user_sessions)
--
-- RELATIONSHIPS:
--   - 1:1 with users (Identity module)
--   - 1:* with user_addresses (multiple addresses)
--   - 1:* with favorites (wishlist)
--   - 1:* with shopping_lists
--   - 1:* with notifications
--   - 1:1 with user_preferences

CREATE TABLE user_profiles (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- LINK TO IDENTITY
    user_id INTEGER NOT NULL UNIQUE,
    
    -- PERSONAL INFORMATION
    bio TEXT,
    gender TEXT,
    date_of_birth DATE,
    avatar_url TEXT,
    
    -- LOCATION INFORMATION
    country_id INTEGER,
    city_id INTEGER,
    governorate TEXT,
    
    -- ENGAGEMENT METRICS
    total_points INTEGER DEFAULT 0,
    loyalty_level TEXT DEFAULT 'bronze',
    
    -- ACTIVITY STATISTICS
    total_searches INTEGER DEFAULT 0,
    total_favorites INTEGER DEFAULT 0,
    total_coupons_used INTEGER DEFAULT 0,
    
    -- LAST ACTIVITY
    last_activity_at TIMESTAMP,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_user_profiles_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_profiles_country FOREIGN KEY (country_id) REFERENCES countries(id) ON DELETE SET NULL,
    CONSTRAINT fk_user_profiles_city FOREIGN KEY (city_id) REFERENCES cities(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_user_profiles_bio_length CHECK (bio IS NULL OR length(bio) <= 500),
    CONSTRAINT chk_user_profiles_gender CHECK (gender IS NULL OR gender IN ('male', 'female', 'other', 'prefer_not_to_say')),
    CONSTRAINT chk_user_profiles_points CHECK (total_points >= 0),
    CONSTRAINT chk_user_profiles_loyalty_level CHECK (loyalty_level IN ('bronze', 'silver', 'gold', 'platinum')),
    CONSTRAINT chk_user_profiles_searches CHECK (total_searches >= 0),
    CONSTRAINT chk_user_profiles_favorites CHECK (total_favorites >= 0),
    CONSTRAINT chk_user_profiles_coupons CHECK (total_coupons_used >= 0)
);

-- ============================================================================
-- INDEXES: User Profiles (CRITICAL for Performance)
-- ============================================================================

-- CRITICAL: User lookup (1:1 relationship)
CREATE UNIQUE INDEX idx_user_profiles_user_id ON user_profiles(user_id);

-- Location filtering (find users in city)
CREATE INDEX idx_user_profiles_city_id ON user_profiles(city_id);

-- Location filtering (find users in country)
CREATE INDEX idx_user_profiles_country_id ON user_profiles(country_id);

-- Loyalty level filtering
CREATE INDEX idx_user_profiles_loyalty_level ON user_profiles(loyalty_level);

-- Activity tracking
CREATE INDEX idx_user_profiles_last_activity_at ON user_profiles(last_activity_at);

-- Soft delete support
CREATE INDEX idx_user_profiles_deleted_at ON user_profiles(deleted_at);

-- ============================================================================
-- TABLE: user_preferences
-- ============================================================================
-- User application settings and preferences
-- One preferences record per user (1:1 relationship)
--
-- RESPONSIBILITY:
--   - Store user language preference
--   - Store user currency preference
--   - Store notification settings
--   - Store display preferences
--   - Store search/sorting preferences

CREATE TABLE user_preferences (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- LINK TO USER PROFILE
    user_id INTEGER NOT NULL UNIQUE,
    
    -- LANGUAGE & LOCALIZATION
    language_id INTEGER,
    currency_id INTEGER,
    
    -- NOTIFICATION PREFERENCES
    notifications_enabled BOOLEAN NOT NULL DEFAULT true,
    price_drop_notifications BOOLEAN NOT NULL DEFAULT true,
    new_offer_notifications BOOLEAN NOT NULL DEFAULT true,
    order_status_notifications BOOLEAN NOT NULL DEFAULT true,
    promotional_notifications BOOLEAN NOT NULL DEFAULT false,
    
    -- DISPLAY PREFERENCES
    dark_mode BOOLEAN NOT NULL DEFAULT false,
    show_prices BOOLEAN NOT NULL DEFAULT true,
    show_discounts BOOLEAN NOT NULL DEFAULT true,
    compact_view BOOLEAN NOT NULL DEFAULT false,
    
    -- SEARCH & SORTING PREFERENCES
    default_sort_by TEXT DEFAULT 'price_asc',
    results_per_page INTEGER DEFAULT 20,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_user_preferences_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_preferences_language FOREIGN KEY (language_id) REFERENCES languages(id) ON DELETE SET NULL,
    CONSTRAINT fk_user_preferences_currency FOREIGN KEY (currency_id) REFERENCES currencies(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_user_preferences_default_sort CHECK (default_sort_by IN ('price_asc', 'price_desc', 'name_asc', 'name_desc', 'discount_desc', 'newest', 'rating_desc')),
    CONSTRAINT chk_user_preferences_results_per_page CHECK (results_per_page > 0 AND results_per_page <= 100)
);

-- ============================================================================
-- INDEXES: User Preferences (CRITICAL for Performance)
-- ============================================================================

-- CRITICAL: User lookup (1:1 relationship)
CREATE UNIQUE INDEX idx_user_preferences_user_id ON user_preferences(user_id);

-- Language filtering
CREATE INDEX idx_user_preferences_language_id ON user_preferences(language_id);

-- Currency filtering
CREATE INDEX idx_user_preferences_currency_id ON user_preferences(currency_id);

-- ============================================================================
-- TABLE: user_addresses
-- ============================================================================
-- Multiple addresses per user (delivery addresses, billing addresses, etc.)
-- Each user can have multiple addresses
--
-- RESPONSIBILITY:
--   - Store user delivery addresses
--   - Store user billing addresses
--   - Store address preferences
--   - Support multiple address types

CREATE TABLE user_addresses (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- LINK TO USER PROFILE
    user_id INTEGER NOT NULL,
    
    -- ADDRESS INFORMATION
    address_type TEXT NOT NULL DEFAULT 'delivery',
    label TEXT,
    street_address TEXT NOT NULL,
    city_id INTEGER,
    governorate TEXT,
    postal_code TEXT,
    country_id INTEGER,
    
    -- COORDINATES (for delivery routing)
    latitude REAL,
    longitude REAL,
    
    -- CONTACT AT ADDRESS
    phone TEXT,
    recipient_name TEXT,
    
    -- ADDRESS MANAGEMENT
    is_default BOOLEAN NOT NULL DEFAULT false,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_user_addresses_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_addresses_city FOREIGN KEY (city_id) REFERENCES cities(id) ON DELETE SET NULL,
    CONSTRAINT fk_user_addresses_country FOREIGN KEY (country_id) REFERENCES countries(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_user_addresses_type CHECK (address_type IN ('delivery', 'billing', 'home', 'work', 'temporary')),
    CONSTRAINT chk_user_addresses_street CHECK (street_address != '' AND length(street_address) <= 500),
    CONSTRAINT chk_user_addresses_label CHECK (label IS NULL OR length(label) <= 50),
    CONSTRAINT chk_user_addresses_postal CHECK (postal_code IS NULL OR length(postal_code) <= 20),
    CONSTRAINT chk_user_addresses_phone CHECK (phone IS NULL OR length(phone) >= 7),
    CONSTRAINT chk_user_addresses_recipient CHECK (recipient_name IS NULL OR length(recipient_name) <= 100),
    CONSTRAINT chk_user_addresses_latitude CHECK (latitude IS NULL OR (latitude >= -90 AND latitude <= 90)),
    CONSTRAINT chk_user_addresses_longitude CHECK (longitude IS NULL OR (longitude >= -180 AND longitude <= 180))
);

-- ============================================================================
-- INDEXES: User Addresses (CRITICAL for Performance)
-- ============================================================================

-- CRITICAL: User lookup (find addresses for user)
CREATE INDEX idx_user_addresses_user_id ON user_addresses(user_id);

-- Address type filtering (show delivery addresses, billing addresses, etc.)
CREATE INDEX idx_user_addresses_type ON user_addresses(address_type);

-- Default address lookup
CREATE INDEX idx_user_addresses_is_default ON user_addresses(is_default);

-- Location lookup (for delivery zone queries)
CREATE INDEX idx_user_addresses_city_id ON user_addresses(city_id);

-- Geospatial lookup (for delivery routing)
CREATE INDEX idx_user_addresses_geo ON user_addresses(latitude, longitude);

-- Soft delete support
CREATE INDEX idx_user_addresses_deleted_at ON user_addresses(deleted_at);

-- Composite: User + Default (find default address for user)
CREATE INDEX idx_user_addresses_user_default ON user_addresses(user_id, is_default);

-- ============================================================================
-- TRIGGERS: Auto-update timestamps
-- ============================================================================

CREATE TRIGGER trig_user_profiles_on_update
AFTER UPDATE ON user_profiles
FOR EACH ROW
BEGIN
    UPDATE user_profiles SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_user_preferences_on_update
AFTER UPDATE ON user_preferences
FOR EACH ROW
BEGIN
    UPDATE user_preferences SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_user_addresses_on_update
AFTER UPDATE ON user_addresses
FOR EACH ROW
BEGIN
    UPDATE user_addresses SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

-- ============================================================================
-- VALIDATION & BUSINESS RULES (Enforced via Triggers & Constraints)
-- ============================================================================
--
-- USER PROFILE RULES:
--   1. Each user has exactly ONE profile (unique constraint on user_id)
--   2. Profile is created when user is created (cascade from identity module)
--   3. Profile is deleted when user is deleted (cascade delete)
--   4. Gender must be: male, female, other, prefer_not_to_say
--   5. Loyalty level must be: bronze, silver, gold, platinum
--   6. All metrics (points, searches, favorites, coupons) must be >= 0
--   7. Soft delete supported via deleted_at
--
-- USER PREFERENCES RULES:
--   1. Each user has exactly ONE preferences record (unique constraint)
--   2. Notification preferences control push notifications
--   3. Display preferences control app appearance
--   4. Sort preference must be one of: price_asc, price_desc, name_asc, name_desc, discount_desc, newest, rating_desc
--   5. Results per page must be 1-100
--   6. Default language/currency can be NULL (fall back to app defaults)
--
-- USER ADDRESSES RULES:
--   1. Each user can have multiple addresses (no unique constraint)
--   2. Address type must be: delivery, billing, home, work, temporary
--   3. Street address is required and max 500 chars
--   4. Label is optional (for user's own naming: "home", "work", etc.)
--   5. Only ONE default address per user should be active (enforced by application layer)
--   6. Coordinates optional but recommended for delivery routing
--   7. Postal code max 20 chars (varies by country)
--   8. Phone must be at least 7 digits if provided
--   9. Recipient name optional but recommended for delivery
--   10. Soft delete supported via deleted_at
--
-- SEARCH SUPPORT:
--   1. By user_id: UNIQUE index for profile/preferences, regular index for addresses
--   2. By location: Index on city_id, country_id for geographic filtering
--   3. By address type: Index on address_type
--   4. By default: Index on is_default for quick lookup
--   5. By coordinates: Geospatial index for delivery zone queries
--
-- SCALABILITY:
--   1. Supports 10M+ users
--   2. Each user can have unlimited addresses
--   3. Partitioning by country_id or city_id can be implemented for 100M+ records
--
-- FUTURE EXPANSION:
--   1. Multiple languages support (user_profiles_i18n table)
--   2. Avatar gallery and history
--   3. Social login preferences (OAuth integrations)
--   4. Biometric authentication settings
--   5. Referral system and codes
--   6. Loyalty tiers with benefits
--   7. Achievement badges
--   8. AI recommendations preferences
--   9. Shopping habits analysis opt-in
--   10. Privacy controls and data export

COMMIT;

-- End of Migration 007
