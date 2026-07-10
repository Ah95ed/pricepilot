-- Migration 001: System Module
-- Purpose: Create core infrastructure tables for system reference data and configuration
-- Tables: countries, cities, currencies, languages, app_settings, system_settings, configuration, feature_flags, file_storage, media_files, audit_settings

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: countries
-- ============================================================================
-- Reference table for all countries in the system
-- Used by: cities, branches, shipping addresses

CREATE TABLE countries (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT chk_countries_code_not_empty CHECK (code != '' AND length(code) <= 10),
    CONSTRAINT chk_countries_name_not_empty CHECK (name != '' AND length(name) <= 100)
);

CREATE INDEX idx_countries_code ON countries(code);
CREATE INDEX idx_countries_is_active ON countries(is_active);

-- ============================================================================
-- TABLE: cities
-- ============================================================================
-- Reference table for cities, linked to countries
-- Used by: branches, addresses, delivery zones

CREATE TABLE cities (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    country_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    region TEXT,
    latitude REAL,
    longitude REAL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT fk_cities_country FOREIGN KEY (country_id) REFERENCES countries(id) ON DELETE CASCADE,
    CONSTRAINT chk_cities_name_not_empty CHECK (name != '' AND length(name) <= 100),
    CONSTRAINT chk_cities_region_length CHECK (region IS NULL OR length(region) <= 100),
    CONSTRAINT chk_cities_latitude CHECK (latitude IS NULL OR (latitude >= -90 AND latitude <= 90)),
    CONSTRAINT chk_cities_longitude CHECK (longitude IS NULL OR (longitude >= -180 AND longitude <= 180))
);

CREATE INDEX idx_cities_country_id ON cities(country_id);
CREATE INDEX idx_cities_name ON cities(name);
CREATE INDEX idx_cities_is_active ON cities(is_active);
CREATE INDEX idx_cities_geo ON cities(latitude, longitude);

-- ============================================================================
-- TABLE: currencies
-- ============================================================================
-- Reference table for all supported currencies
-- Used by: market_products, orders, pricing

CREATE TABLE currencies (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL UNIQUE,
    symbol TEXT,
    exchange_rate DECIMAL(12, 6),
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT chk_currencies_code_not_empty CHECK (code != '' AND length(code) = 3),
    CONSTRAINT chk_currencies_name_not_empty CHECK (name != '' AND length(name) <= 100),
    CONSTRAINT chk_currencies_symbol_length CHECK (symbol IS NULL OR length(symbol) <= 5),
    CONSTRAINT chk_currencies_exchange_rate CHECK (exchange_rate IS NULL OR exchange_rate > 0)
);

CREATE INDEX idx_currencies_code ON currencies(code);
CREATE INDEX idx_currencies_is_active ON currencies(is_active);

-- ============================================================================
-- TABLE: languages
-- ============================================================================
-- Reference table for supported languages
-- Used by: user preferences, UI localization, content translations

CREATE TABLE languages (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT chk_languages_code_not_empty CHECK (code != '' AND length(code) <= 10),
    CONSTRAINT chk_languages_name_not_empty CHECK (name != '' AND length(name) <= 100)
);

CREATE INDEX idx_languages_code ON languages(code);
CREATE INDEX idx_languages_is_active ON languages(is_active);

-- ============================================================================
-- TABLE: timezones
-- ============================================================================
-- Reference table for timezone definitions
-- Used by: market_settings for branch operating times
--
-- Purpose:
--   - Store IANA timezone identifiers
--   - Map timezone codes to UTC offsets
--   - Enable branch-specific timezone tracking
--
-- Relationships:
--   - 1 Timezone → Many MarketSettings (market_settings.timezone_id FK)

CREATE TABLE timezones (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    utc_offset TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT chk_timezones_code_not_empty CHECK (code != '' AND length(code) <= 30),
    CONSTRAINT chk_timezones_name_not_empty CHECK (name != '' AND length(name) <= 100),
    CONSTRAINT chk_timezones_offset_format CHECK (utc_offset LIKE '%:%' OR utc_offset = '00:00')
);

CREATE INDEX idx_timezones_code ON timezones(code);
CREATE INDEX idx_timezones_is_active ON timezones(is_active);
CREATE INDEX idx_timezones_utc_offset ON timezones(utc_offset);

-- ============================================================================
-- TABLE: app_settings
-- ============================================================================
-- Application-level configuration key-value pairs
-- Used by: core application logic, feature configuration

CREATE TABLE app_settings (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    key TEXT NOT NULL UNIQUE,
    value TEXT,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT chk_app_settings_key_not_empty CHECK (key != '' AND length(key) <= 255)
);

CREATE INDEX idx_app_settings_key ON app_settings(key);
CREATE INDEX idx_app_settings_is_active ON app_settings(is_active);

-- ============================================================================
-- TABLE: system_settings
-- ============================================================================
-- System-wide configuration parameters with type tracking
-- Used by: infrastructure, monitoring, governance

CREATE TABLE system_settings (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    key TEXT NOT NULL UNIQUE,
    value TEXT,
    setting_type TEXT DEFAULT 'string',
    description TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT chk_system_settings_key_not_empty CHECK (key != '' AND length(key) <= 255),
    CONSTRAINT chk_system_settings_type CHECK (setting_type IN ('string', 'number', 'boolean', 'json'))
);

CREATE INDEX idx_system_settings_key ON system_settings(key);
CREATE INDEX idx_system_settings_type ON system_settings(setting_type);

-- ============================================================================
-- TABLE: configuration
-- ============================================================================
-- Module-specific configuration table (consolidates various config types)
-- Used by: module-level settings that may override app_settings

CREATE TABLE configuration (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    module TEXT NOT NULL,
    key TEXT NOT NULL,
    value TEXT,
    description TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT uq_configuration_module_key UNIQUE (module, key),
    CONSTRAINT chk_configuration_module_not_empty CHECK (module != '' AND length(module) <= 100),
    CONSTRAINT chk_configuration_key_not_empty CHECK (key != '' AND length(key) <= 255)
);

CREATE INDEX idx_configuration_module ON configuration(module);
CREATE INDEX idx_configuration_module_key ON configuration(module, key);

-- ============================================================================
-- TABLE: feature_flags
-- ============================================================================
-- Feature toggle management for controlled rollouts and A/B testing
-- Used by: feature gating, gradual deployments, experimentation

CREATE TABLE feature_flags (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    key TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    description TEXT,
    is_enabled BOOLEAN NOT NULL DEFAULT false,
    rollout_percentage INTEGER DEFAULT 0,
    target_audiences TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT chk_feature_flags_key_not_empty CHECK (key != '' AND length(key) <= 255),
    CONSTRAINT chk_feature_flags_name_not_empty CHECK (name != '' AND length(name) <= 255),
    CONSTRAINT chk_feature_flags_rollout CHECK (rollout_percentage >= 0 AND rollout_percentage <= 100)
);

CREATE INDEX idx_feature_flags_key ON feature_flags(key);
CREATE INDEX idx_feature_flags_is_enabled ON feature_flags(is_enabled);

-- ============================================================================
-- TABLE: file_storage
-- ============================================================================
-- Metadata for files stored in cloud storage (R2, S3, etc.)
-- Used by: media management, document tracking, file versioning
-- Immutable log: appends only, no updates to key fields

CREATE TABLE file_storage (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    key TEXT NOT NULL UNIQUE,
    bucket_name TEXT NOT NULL,
    object_path TEXT NOT NULL,
    content_type TEXT,
    file_size INTEGER,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    CONSTRAINT chk_file_storage_key_not_empty CHECK (key != '' AND length(key) <= 500),
    CONSTRAINT chk_file_storage_bucket_not_empty CHECK (bucket_name != '' AND length(bucket_name) <= 100),
    CONSTRAINT chk_file_storage_path_not_empty CHECK (object_path != '' AND length(object_path) <= 1000),
    CONSTRAINT chk_file_storage_size CHECK (file_size IS NULL OR file_size > 0)
);

CREATE UNIQUE INDEX idx_file_storage_key ON file_storage(key);
CREATE INDEX idx_file_storage_bucket ON file_storage(bucket_name);
CREATE INDEX idx_file_storage_deleted_at ON file_storage(deleted_at);

-- ============================================================================
-- TABLE: media_files
-- ============================================================================
-- Media file metadata and tracking (images, videos, documents)
-- Used by: product images, user avatars, promotional content
-- Soft delete supported

CREATE TABLE media_files (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    file_storage_id INTEGER NOT NULL,
    original_filename TEXT,
    file_type TEXT,
    url TEXT,
    width INTEGER,
    height INTEGER,
    duration INTEGER,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    CONSTRAINT fk_media_files_file_storage FOREIGN KEY (file_storage_id) REFERENCES file_storage(id) ON DELETE CASCADE,
    CONSTRAINT chk_media_files_filename CHECK (original_filename IS NULL OR length(original_filename) <= 500),
    CONSTRAINT chk_media_files_type CHECK (file_type IN ('image', 'video', 'document', 'other')),
    CONSTRAINT chk_media_files_width CHECK (width IS NULL OR width > 0),
    CONSTRAINT chk_media_files_height CHECK (height IS NULL OR height > 0),
    CONSTRAINT chk_media_files_duration CHECK (duration IS NULL OR duration >= 0)
);

CREATE INDEX idx_media_files_file_storage_id ON media_files(file_storage_id);
CREATE INDEX idx_media_files_file_type ON media_files(file_type);
CREATE INDEX idx_media_files_deleted_at ON media_files(deleted_at);

-- ============================================================================
-- TABLE: audit_settings
-- ============================================================================
-- Audit and compliance configuration
-- Used by: audit log management, retention policies, archival

CREATE TABLE audit_settings (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    key TEXT NOT NULL UNIQUE,
    retention_days INTEGER NOT NULL DEFAULT 2555,
    archive_after_days INTEGER DEFAULT 365,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    CONSTRAINT chk_audit_settings_key_not_empty CHECK (key != '' AND length(key) <= 255),
    CONSTRAINT chk_audit_settings_retention CHECK (retention_days > 0),
    CONSTRAINT chk_audit_settings_archive CHECK (archive_after_days IS NULL OR archive_after_days > 0)
);

CREATE INDEX idx_audit_settings_key ON audit_settings(key);
CREATE INDEX idx_audit_settings_is_active ON audit_settings(is_active);

-- ============================================================================
-- TRIGGERS: Auto-update timestamps
-- ============================================================================

CREATE TRIGGER trig_countries_on_update
AFTER UPDATE ON countries
FOR EACH ROW
BEGIN
    UPDATE countries SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_cities_on_update
AFTER UPDATE ON cities
FOR EACH ROW
BEGIN
    UPDATE cities SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_currencies_on_update
AFTER UPDATE ON currencies
FOR EACH ROW
BEGIN
    UPDATE currencies SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_languages_on_update
AFTER UPDATE ON languages
FOR EACH ROW
BEGIN
    UPDATE languages SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_app_settings_on_update
AFTER UPDATE ON app_settings
FOR EACH ROW
BEGIN
    UPDATE app_settings SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_system_settings_on_update
AFTER UPDATE ON system_settings
FOR EACH ROW
BEGIN
    UPDATE system_settings SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_configuration_on_update
AFTER UPDATE ON configuration
FOR EACH ROW
BEGIN
    UPDATE configuration SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_feature_flags_on_update
AFTER UPDATE ON feature_flags
FOR EACH ROW
BEGIN
    UPDATE feature_flags SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_file_storage_on_update
AFTER UPDATE ON file_storage
FOR EACH ROW
BEGIN
    UPDATE file_storage SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_media_files_on_update
AFTER UPDATE ON media_files
FOR EACH ROW
BEGIN
    UPDATE media_files SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_audit_settings_on_update
AFTER UPDATE ON audit_settings
FOR EACH ROW
BEGIN
    UPDATE audit_settings SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

COMMIT;

-- End of Migration 001
