-- Migration 002: Identity Module (Refactored)
-- Purpose: Create authentication, authorization, and unified user management
-- Tables: roles, permissions, role_permissions, users, user_roles, user_sessions, refresh_tokens, user_devices, user_preferences, login_history, password_reset_tokens, email_verification_tokens
-- Architecture: Unified Users table with expanded profile, preferences, and device management

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: roles
-- ============================================================================
-- Core role definitions for RBAC system
-- Roles are assigned to users via user_roles junction table

CREATE TABLE roles (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    CONSTRAINT chk_roles_name_not_empty CHECK (name != '' AND length(name) <= 100)
);

CREATE INDEX idx_roles_name ON roles(name);
CREATE INDEX idx_roles_is_active ON roles(is_active);
CREATE INDEX idx_roles_deleted_at ON roles(deleted_at);

-- ============================================================================
-- TABLE: permissions
-- ============================================================================
-- Granular permission definitions
-- Permissions are assigned to roles via role_permissions junction table

CREATE TABLE permissions (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    key TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    description TEXT,
    category TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    CONSTRAINT chk_permissions_key_not_empty CHECK (key != '' AND length(key) <= 255),
    CONSTRAINT chk_permissions_name_not_empty CHECK (name != '' AND length(name) <= 255),
    CONSTRAINT chk_permissions_category_length CHECK (category IS NULL OR length(category) <= 100)
);

CREATE UNIQUE INDEX idx_permissions_key ON permissions(key);
CREATE INDEX idx_permissions_category ON permissions(category);
CREATE INDEX idx_permissions_is_active ON permissions(is_active);
CREATE INDEX idx_permissions_deleted_at ON permissions(deleted_at);

-- ============================================================================
-- TABLE: role_permissions
-- ============================================================================
-- Junction table: Links roles to permissions (many-to-many)

CREATE TABLE role_permissions (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    role_id INTEGER NOT NULL,
    permission_id INTEGER NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_role_permissions_role FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
    CONSTRAINT fk_role_permissions_permission FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE,
    CONSTRAINT uq_role_permissions_unique UNIQUE (role_id, permission_id)
);

CREATE INDEX idx_role_permissions_role_id ON role_permissions(role_id);
CREATE INDEX idx_role_permissions_permission_id ON role_permissions(permission_id);

-- ============================================================================
-- TABLE: users
-- ============================================================================
-- Unified User Account Table - Single Source of Truth for all user information
-- Combines authentication, authorization, and profile data
-- Soft delete enabled (deleted_at)
--
-- RESPONSIBILITY:
--   - Authentication credentials and status
--   - User profile information (name, contact, location)
--   - Verification status (email, phone)
--   - Account status and activity tracking
--   - User identity and contact information
--
-- NOT RESPONSIBLE FOR:
--   - Preferences/settings (stored in user_preferences)
--   - Device information (stored in user_devices)
--   - Session tokens (stored in user_sessions)
--   - Refresh tokens (stored in refresh_tokens)

CREATE TABLE users (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- AUTHENTICATION
    email TEXT NOT NULL UNIQUE,
    phone TEXT UNIQUE,
    username TEXT UNIQUE,
    password_hash TEXT NOT NULL,
    
    -- PROFILE INFORMATION
    full_name TEXT,
    display_name TEXT,
    first_name TEXT,
    last_name TEXT,
    gender TEXT,
    birth_date DATE,
    profile_image_url TEXT,
    
    -- LOCATION & LANGUAGE
    country_id INTEGER,
    city_id INTEGER,
    language_id INTEGER,
    currency_id INTEGER,
    
    -- VERIFICATION STATUS
    email_verified BOOLEAN NOT NULL DEFAULT false,
    email_verified_at TIMESTAMP,
    phone_verified BOOLEAN NOT NULL DEFAULT false,
    phone_verified_at TIMESTAMP,
    
    -- ACCOUNT STATUS
    is_active BOOLEAN NOT NULL DEFAULT true,
    is_verified BOOLEAN NOT NULL DEFAULT false,
    
    -- ACTIVITY TRACKING
    last_login_at TIMESTAMP,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_users_country FOREIGN KEY (country_id) REFERENCES countries(id) ON DELETE SET NULL,
    CONSTRAINT fk_users_city FOREIGN KEY (city_id) REFERENCES cities(id) ON DELETE SET NULL,
    CONSTRAINT fk_users_language FOREIGN KEY (language_id) REFERENCES languages(id) ON DELETE SET NULL,
    CONSTRAINT fk_users_currency FOREIGN KEY (currency_id) REFERENCES currencies(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_users_email_not_empty CHECK (email != '' AND length(email) <= 255),
    CONSTRAINT chk_users_phone_format CHECK (phone IS NULL OR length(phone) >= 7),
    CONSTRAINT chk_users_username_not_empty CHECK (username IS NULL OR (username != '' AND length(username) <= 100)),
    CONSTRAINT chk_users_password_hash_not_empty CHECK (password_hash != '' AND length(password_hash) >= 40),
    CONSTRAINT chk_users_first_name CHECK (first_name IS NULL OR length(first_name) <= 100),
    CONSTRAINT chk_users_last_name CHECK (last_name IS NULL OR length(last_name) <= 100),
    CONSTRAINT chk_users_full_name CHECK (full_name IS NULL OR length(full_name) <= 200),
    CONSTRAINT chk_users_display_name CHECK (display_name IS NULL OR length(display_name) <= 100),
    CONSTRAINT chk_users_gender CHECK (gender IS NULL OR gender IN ('male', 'female', 'other', 'prefer_not_to_say'))
);

-- CRITICAL INDEXES
CREATE UNIQUE INDEX idx_users_email ON users(email);
CREATE UNIQUE INDEX idx_users_phone ON users(phone) WHERE phone IS NOT NULL;
CREATE UNIQUE INDEX idx_users_username ON users(username) WHERE username IS NOT NULL;

-- LOOKUP INDEXES
CREATE INDEX idx_users_country_id ON users(country_id);
CREATE INDEX idx_users_city_id ON users(city_id);
CREATE INDEX idx_users_language_id ON users(language_id);
CREATE INDEX idx_users_currency_id ON users(currency_id);

-- STATUS INDEXES
CREATE INDEX idx_users_is_active ON users(is_active);
CREATE INDEX idx_users_email_verified ON users(email_verified);
CREATE INDEX idx_users_phone_verified ON users(phone_verified);
CREATE INDEX idx_users_last_login_at ON users(last_login_at);

-- SOFT DELETE
CREATE INDEX idx_users_deleted_at ON users(deleted_at);

-- ============================================================================
-- TABLE: user_preferences
-- ============================================================================
-- User configurable settings and preferences (1:1 with users)
-- Stores user display preferences, notification settings, search preferences
--
-- RESPONSIBILITY:
--   - User display preferences (theme, language, currency)
--   - Notification settings
--   - Search preferences (default sort, results per page)
--
-- NOT RESPONSIBLE FOR:
--   - User profile information (stored in users table)
--   - Authentication (stored in users table)
--   - Device information (stored in user_devices)

CREATE TABLE user_preferences (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- LINK TO USER (1:1 relationship)
    user_id INTEGER NOT NULL UNIQUE,
    
    -- DISPLAY PREFERENCES
    language_id INTEGER,
    currency_id INTEGER,
    theme TEXT NOT NULL DEFAULT 'light',
    
    -- NOTIFICATION SETTINGS
    notifications_enabled BOOLEAN NOT NULL DEFAULT true,
    notifications_price_drops BOOLEAN NOT NULL DEFAULT true,
    notifications_new_offers BOOLEAN NOT NULL DEFAULT true,
    notifications_order_updates BOOLEAN NOT NULL DEFAULT true,
    notifications_promotional BOOLEAN NOT NULL DEFAULT false,
    
    -- SEARCH PREFERENCES
    search_default_sort TEXT NOT NULL DEFAULT 'newest',
    search_results_per_page INTEGER NOT NULL DEFAULT 20,
    
    -- DISPLAY SETTINGS
    dark_mode BOOLEAN NOT NULL DEFAULT false,
    show_prices BOOLEAN NOT NULL DEFAULT true,
    show_discounts BOOLEAN NOT NULL DEFAULT true,
    compact_view BOOLEAN NOT NULL DEFAULT false,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_user_preferences_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_preferences_language FOREIGN KEY (language_id) REFERENCES languages(id) ON DELETE SET NULL,
    CONSTRAINT fk_user_preferences_currency FOREIGN KEY (currency_id) REFERENCES currencies(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_user_preferences_theme CHECK (theme IN ('light', 'dark', 'auto')),
    CONSTRAINT chk_user_preferences_sort CHECK (search_default_sort IN ('price_asc', 'price_desc', 'name_asc', 'name_desc', 'discount_desc', 'newest', 'rating_desc')),
    CONSTRAINT chk_user_preferences_results_per_page CHECK (search_results_per_page >= 1 AND search_results_per_page <= 100)
);

-- CRITICAL INDEXES
CREATE UNIQUE INDEX idx_user_preferences_user_id ON user_preferences(user_id);

-- LOOKUP INDEXES
CREATE INDEX idx_user_preferences_language_id ON user_preferences(language_id);
CREATE INDEX idx_user_preferences_currency_id ON user_preferences(currency_id);

-- ============================================================================
-- TABLE: user_roles
-- ============================================================================
-- Junction table: Links users to roles (many-to-many)

CREATE TABLE user_roles (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    role_id INTEGER NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_roles_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_roles_role FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
    CONSTRAINT uq_user_roles_unique UNIQUE (user_id, role_id)
);

CREATE INDEX idx_user_roles_user_id ON user_roles(user_id);
CREATE INDEX idx_user_roles_role_id ON user_roles(role_id);

-- ============================================================================
-- TABLE: user_sessions
-- ============================================================================
-- Active user sessions
-- Tracks logged-in users and their session tokens
-- Sessions expire after defined duration

CREATE TABLE user_sessions (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    access_token TEXT NOT NULL UNIQUE,
    token_type TEXT NOT NULL DEFAULT 'Bearer',
    expires_at TIMESTAMP NOT NULL,
    user_agent TEXT,
    ip_address TEXT,
    device_id INTEGER,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    revoked_at TIMESTAMP,
    CONSTRAINT fk_user_sessions_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT chk_user_sessions_token_not_empty CHECK (access_token != '' AND length(access_token) >= 32),
    CONSTRAINT chk_user_sessions_token_type CHECK (token_type IN ('Bearer', 'Basic'))
);

CREATE INDEX idx_user_sessions_user_id ON user_sessions(user_id);
CREATE UNIQUE INDEX idx_user_sessions_access_token ON user_sessions(access_token);
CREATE INDEX idx_user_sessions_expires_at ON user_sessions(expires_at);
CREATE INDEX idx_user_sessions_is_active ON user_sessions(is_active);
CREATE INDEX idx_user_sessions_revoked_at ON user_sessions(revoked_at);

-- ============================================================================
-- TABLE: refresh_tokens
-- ============================================================================
-- Long-lived refresh tokens for obtaining new access tokens
-- Immutable log: appends only

CREATE TABLE refresh_tokens (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    refresh_token TEXT NOT NULL UNIQUE,
    access_token_id INTEGER,
    expires_at TIMESTAMP NOT NULL,
    used_at TIMESTAMP,
    is_revoked BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_refresh_tokens_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT chk_refresh_tokens_token_not_empty CHECK (refresh_token != '' AND length(refresh_token) >= 32)
);

CREATE INDEX idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE UNIQUE INDEX idx_refresh_tokens_token ON refresh_tokens(refresh_token);
CREATE INDEX idx_refresh_tokens_expires_at ON refresh_tokens(expires_at);
CREATE INDEX idx_refresh_tokens_is_revoked ON refresh_tokens(is_revoked);

-- ============================================================================
-- TABLE: user_devices
-- ============================================================================
-- Track user devices for multi-device sessions and push notifications
-- Stores device information for targeted notifications and security
--
-- RESPONSIBILITY:
--   - Store device metadata for multi-device support
--   - Push notification tokens for delivery
--   - Device activity tracking
--   - Device security and verification
--
-- NOT RESPONSIBLE FOR:
--   - User profile (stored in users table)
--   - Session tokens (stored in user_sessions)

CREATE TABLE user_devices (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIP
    user_id INTEGER NOT NULL,
    
    -- DEVICE INFORMATION
    device_name TEXT,
    device_type TEXT NOT NULL,
    device_id TEXT UNIQUE,
    operating_system TEXT,
    
    -- CONNECTION INFORMATION
    user_agent TEXT,
    ip_address TEXT,
    push_token TEXT,
    
    -- STATUS
    is_active BOOLEAN NOT NULL DEFAULT true,
    
    -- ACTIVITY TRACKING
    last_activity_at TIMESTAMP,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_user_devices_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_user_devices_device_type CHECK (device_type IN ('web', 'mobile', 'tablet', 'desktop', 'other')),
    CONSTRAINT chk_user_devices_push_token CHECK (push_token IS NULL OR length(push_token) > 0)
);

-- CRITICAL INDEXES
CREATE INDEX idx_user_devices_user_id ON user_devices(user_id);

-- LOOKUP INDEXES
CREATE UNIQUE INDEX idx_user_devices_device_id ON user_devices(device_id) WHERE device_id IS NOT NULL;
CREATE INDEX idx_user_devices_push_token ON user_devices(push_token) WHERE push_token IS NOT NULL;

-- STATUS INDEXES
CREATE INDEX idx_user_devices_is_active ON user_devices(is_active);

-- SOFT DELETE
CREATE INDEX idx_user_devices_deleted_at ON user_devices(deleted_at);

-- ============================================================================
-- TABLE: login_history
-- ============================================================================
-- Immutable audit log of all login attempts
-- Records successful and failed logins for security monitoring

CREATE TABLE login_history (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER,
    email TEXT,
    login_type TEXT NOT NULL DEFAULT 'email',
    is_successful BOOLEAN NOT NULL DEFAULT true,
    failure_reason TEXT,
    user_agent TEXT,
    ip_address TEXT,
    device_id INTEGER,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_login_history_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    CONSTRAINT chk_login_history_login_type CHECK (login_type IN ('email', 'phone', 'username', 'social', 'mfa')),
    CONSTRAINT chk_login_history_email CHECK (email IS NULL OR length(email) <= 255)
);

CREATE INDEX idx_login_history_user_id ON login_history(user_id);
CREATE INDEX idx_login_history_email ON login_history(email);
CREATE INDEX idx_login_history_is_successful ON login_history(is_successful);
CREATE INDEX idx_login_history_ip_address ON login_history(ip_address);
CREATE INDEX idx_login_history_created_at ON login_history(created_at);

-- ============================================================================
-- TABLE: password_reset_tokens
-- ============================================================================
-- Secure tokens for password reset workflow
-- Tokens expire after defined duration
-- Single-use tokens

CREATE TABLE password_reset_tokens (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    token TEXT NOT NULL UNIQUE,
    email TEXT NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    used_at TIMESTAMP,
    is_used BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_password_reset_tokens_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT chk_password_reset_tokens_token_not_empty CHECK (token != '' AND length(token) >= 32),
    CONSTRAINT chk_password_reset_tokens_email CHECK (email != '' AND length(email) <= 255)
);

CREATE INDEX idx_password_reset_tokens_user_id ON password_reset_tokens(user_id);
CREATE UNIQUE INDEX idx_password_reset_tokens_token ON password_reset_tokens(token);
CREATE INDEX idx_password_reset_tokens_email ON password_reset_tokens(email);
CREATE INDEX idx_password_reset_tokens_is_used ON password_reset_tokens(is_used);
CREATE INDEX idx_password_reset_tokens_expires_at ON password_reset_tokens(expires_at);

-- ============================================================================
-- TABLE: email_verification_tokens
-- ============================================================================
-- Secure tokens for email verification workflow
-- Tokens expire after defined duration
-- Single-use tokens

CREATE TABLE email_verification_tokens (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    token TEXT NOT NULL UNIQUE,
    email TEXT NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    verified_at TIMESTAMP,
    is_verified BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_email_verification_tokens_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT chk_email_verification_tokens_token_not_empty CHECK (token != '' AND length(token) >= 32),
    CONSTRAINT chk_email_verification_tokens_email CHECK (email != '' AND length(email) <= 255)
);

CREATE INDEX idx_email_verification_tokens_user_id ON email_verification_tokens(user_id);
CREATE UNIQUE INDEX idx_email_verification_tokens_token ON email_verification_tokens(token);
CREATE INDEX idx_email_verification_tokens_email ON email_verification_tokens(email);
CREATE INDEX idx_email_verification_tokens_is_verified ON email_verification_tokens(is_verified);
CREATE INDEX idx_email_verification_tokens_expires_at ON email_verification_tokens(expires_at);

-- ============================================================================
-- TRIGGERS: Auto-update timestamps
-- ============================================================================

CREATE TRIGGER trig_roles_on_update
AFTER UPDATE ON roles
FOR EACH ROW
BEGIN
    UPDATE roles SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_permissions_on_update
AFTER UPDATE ON permissions
FOR EACH ROW
BEGIN
    UPDATE permissions SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_users_on_update
AFTER UPDATE ON users
FOR EACH ROW
BEGIN
    UPDATE users SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_user_preferences_on_update
AFTER UPDATE ON user_preferences
FOR EACH ROW
BEGIN
    UPDATE user_preferences SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_user_sessions_on_update
AFTER UPDATE ON user_sessions
FOR EACH ROW
BEGIN
    UPDATE user_sessions SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_user_devices_on_update
AFTER UPDATE ON user_devices
FOR EACH ROW
BEGIN
    UPDATE user_devices SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

COMMIT;

-- End of Migration 002
