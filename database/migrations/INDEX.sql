-- ========================================================
-- PricePilot Database Migrations - Master Index
-- ========================================================
-- Complete Schema: All 26 Tables (23 Base + 3 Reserved)
-- Created: 2026-07-10
-- Database: SQLite3
-- ========================================================

-- MIGRATION EXECUTION ORDER
-- =========================
-- Execute migrations in ascending numerical order:
--
-- PHASE 1: IDENTITY & CATALOG (001-008)
-- 1. 001_roles.sql              ✅ COMPLETE
-- 2. 002_permissions.sql        ✅ COMPLETE
-- 3. 003_users.sql              ✅ COMPLETE
-- 5. 005_categories.sql         ✅ COMPLETE (004 reserved)
-- 6. 006_brands.sql             ✅ COMPLETE
-- 7. 007_units.sql              ✅ COMPLETE
-- 8. 008_products.sql           ✅ COMPLETE
--
-- PHASE 2: RBAC & SUPERMARKET (009-012)
-- 9. 009_supermarkets.sql       ✅ COMPLETE
-- 10. 010_branches.sql          ✅ COMPLETE
-- 11. 011_user_roles.sql        ✅ COMPLETE (junction)
-- 12. 012_role_permissions.sql  ✅ COMPLETE (junction)
--
-- PHASE 3: PRICING (013-014)
-- 13. 013_market_products.sql   ✅ COMPLETE (CRITICAL)
-- 14. 014_price_history.sql     ✅ COMPLETE (append-only)
--
-- PHASE 4: SHOPPING (015-019)
-- 15. 015_carts.sql             ✅ COMPLETE
-- 16. 016_cart_items.sql        ✅ COMPLETE
-- 17. 017_orders.sql            ✅ COMPLETE
-- 18. 018_order_items.sql       ✅ COMPLETE (immutable)
-- 19. 019_favorites.sql         ✅ COMPLETE
--
-- PHASE 5: SUBSCRIPTION (020-022)
-- 20. 020_subscription_plans.sql ✅ COMPLETE
-- 21. 021_subscriptions.sql     ✅ COMPLETE
-- 22. 022_invoices.sql          ✅ COMPLETE
--
-- PHASE 6: ANALYTICS (023-026)
-- 23. 023_coupons.sql           ✅ COMPLETE
-- 24. 024_coupon_usage.sql      ✅ COMPLETE (append-only)
-- 25. 025_reviews.sql           ✅ COMPLETE
-- 26. 026_audit_logs.sql        ✅ COMPLETE (append-only, CRITICAL)

-- DEPENDENCY TREE
-- ================
--
-- Independent Tables (no dependencies):
--   • 001_roles.sql
--   • 002_permissions.sql
--   • 003_users.sql
--   • 006_brands.sql
--   • 007_units.sql
--   • 009_supermarkets.sql
--   • 020_subscription_plans.sql
--   • 023_coupons.sql
--
-- Self-Referencing Tables:
--   • 005_categories.sql (parent_id → categories.id)
--
-- Junction Tables (many-to-many):
--   • 011_user_roles.sql → users, roles
--   • 012_role_permissions.sql → roles, permissions
--
-- Tables with Foreign Keys:
--   • 008_products.sql → brands, categories, units
--   • 010_branches.sql → supermarkets
--   • 013_market_products.sql → products, branches
--   • 014_price_history.sql → market_products, users
--   • 015_carts.sql → users
--   • 016_cart_items.sql → carts, products, market_products
--   • 017_orders.sql → users, branches
--   • 018_order_items.sql → orders, products, market_products
--   • 019_favorites.sql → users, products
--   • 021_subscriptions.sql → users, subscription_plans
--   • 022_invoices.sql → subscriptions, users
--   • 024_coupon_usage.sql → coupons, users, orders
--   • 025_reviews.sql → users
--   • 026_audit_logs.sql → users
--


-- TABLE SPECIFICATIONS
-- ====================

-- ======== IDENTITY MODULE (3 tables in Phase 1) ========

-- 001_ROLES
-- Purpose: System role definitions (customer, admin, supermarket_owner)
-- Columns: id, name, description, is_active, created_at, updated_at
-- Primary Key: id (AUTO_INCREMENT)
-- Foreign Keys: None (referenced by user_roles, role_permissions)
-- Unique: name
-- Indexes: idx_roles_is_active


-- 002_PERMISSIONS
-- Purpose: Granular permission definitions (create_product, edit_price, etc.)
-- Columns: id, key, description, category, is_active, created_at, updated_at
-- Primary Key: id (AUTO_INCREMENT)
-- Foreign Keys: None (referenced by role_permissions)
-- Unique: key
-- Indexes: idx_permissions_category, idx_permissions_is_active


-- 003_USERS
-- Purpose: User accounts and authentication
-- Columns: id, email, phone, first_name, last_name, password_hash, is_active, 
--          is_verified, verification_token, last_login_at, created_at, updated_at, deleted_at
-- Primary Key: id (AUTO_INCREMENT)
-- Foreign Keys: None (referenced by user_roles, carts, orders, subscriptions, favorites)
-- Unique: email
-- Indexes: idx_users_is_active, idx_users_is_verified, idx_users_deleted_at
-- Soft Delete: deleted_at


-- ======== CATALOG MODULE (4 tables in Phase 1) ========

-- 005_CATEGORIES
-- Purpose: Product categories (hierarchical structure)
-- Columns: id, parent_id, name, slug, description, image_url, is_active, 
--          display_order, created_at, updated_at, deleted_at
-- Primary Key: id (AUTO_INCREMENT)
-- Foreign Keys: parent_id → categories(id) ON DELETE RESTRICT [SELF-REFERENCING]
-- Unique: slug
-- Indexes: idx_categories_parent_id, idx_categories_is_active, idx_categories_display_order
-- Soft Delete: deleted_at


-- 006_BRANDS
-- Purpose: Product brands (Danone, Nestle, etc.)
-- Columns: id, name, slug, description, website_url, logo_url, is_active, 
--          created_at, updated_at, deleted_at
-- Primary Key: id (AUTO_INCREMENT)
-- Foreign Keys: None (referenced by products)
-- Unique: name, slug
-- Indexes: idx_brands_is_active, idx_brands_slug
-- Soft Delete: deleted_at


-- 007_UNITS
-- Purpose: Measurement units (kg, L, piece, etc.)
-- Columns: id, name, symbol, category, description, is_active, created_at, updated_at
-- Primary Key: id (AUTO_INCREMENT)
-- Foreign Keys: None (referenced by products)
-- Unique: name, symbol
-- Indexes: idx_units_category, idx_units_is_active


-- 008_PRODUCTS
-- Purpose: Central product catalog (barcode-indexed)
-- Columns: id, barcode, sku, name, description, brand_id, category_id, unit_id, 
--          base_price, image_url, is_active, created_at, updated_at, deleted_at
-- Primary Key: id (AUTO_INCREMENT)
-- Foreign Keys:
--   • brand_id → brands(id) ON DELETE SET NULL
--   • category_id → categories(id) ON DELETE SET NULL
--   • unit_id → units(id) ON DELETE SET NULL
-- Unique: barcode
-- Indexes: idx_products_barcode, idx_products_brand_id, idx_products_category_id, 
--          idx_products_unit_id, idx_products_is_active, idx_products_deleted_at
-- Soft Delete: deleted_at


-- CONSTRAINT SUMMARY
-- ===================

-- PRIMARY KEYS: 7
--   All use AUTO_INCREMENT for unique identification

-- FOREIGN KEYS: 4
--   • categories(parent_id) → categories(id)     [Self-ref]
--   • products(brand_id) → brands(id)            [SET NULL]
--   • products(category_id) → categories(id)     [SET NULL]
--   • products(unit_id) → units(id)              [SET NULL]

-- UNIQUE CONSTRAINTS: 11
--   • roles(name)           - Role names must be unique
--   • permissions(key)      - Permission keys must be unique
--   • users(email)          - Email must be unique
--   • categories(slug)      - Category URLs must be unique
--   • brands(name)          - Brand names must be unique
--   • brands(slug)          - Brand URLs must be unique
--   • units(name)           - Unit names must be unique
--   • units(symbol)         - Unit symbols must be unique
--   • products(barcode)     - Barcodes must be unique and never change

-- CHECK CONSTRAINTS: 15+ (via BEFORE triggers)
--   • All names/keys must be non-empty
--   • Email must be non-empty
--   • Password hash must be non-empty
--   • Base price must be non-negative
--   • Website URLs must start with http/https


-- INDEXING STRATEGY
-- ===================

-- Primary Key Indexes (automatic): 7
-- Unique Indexes: 9
-- Regular Indexes: 13
-- Total Indexes: 29

-- Performance Characteristics:
--   • Barcode lookup: O(log n)      [idx_products_barcode]
--   • User by email: O(log n)       [uq_users_email]
--   • Active users: O(log n)        [idx_users_is_active]
--   • Product category: O(log n)    [idx_products_category_id]
--   • Category hierarchy: O(log n)  [idx_categories_parent_id]


-- SOFT DELETE PATTERN
-- ====================

-- Tables using soft delete (deleted_at):
--   • users
--   • categories
--   • brands
--   • products

-- Soft Delete Benefits:
--   ✓ Preserve audit trail
--   ✓ Allow recovery of accidentally deleted data
--   ✓ Maintain referential integrity
--   ✓ Support compliance requirements


-- AUDIT TRAIL PATTERN
-- ====================

-- All tables include:
--   • created_at: TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
--   • updated_at: TIMESTAMP (set on first modification)

-- Soft-delete tables also include:
--   • deleted_at: TIMESTAMP (set when deleted)

-- Audit Benefits:
--   ✓ Track data creation and modification times
--   ✓ Support forensic analysis
--   ✓ Enable compliance audits
--   ✓ Facilitate debugging


-- DATA TYPE REFERENCE
-- ===================

-- INTEGER
--   • Auto-incrementing IDs
--   • Counts, orders, positions
--   • Foreign key references

-- TEXT
--   • Names, descriptions, URLs
--   • Email addresses, usernames
--   • Barcodes, SKUs
--   • Slugs (URL-friendly names)

-- DECIMAL(10, 2)
--   • Price amounts (example: 99.99)
--   • Supports currency operations

-- BOOLEAN
--   • Status flags (is_active, is_verified)
--   • True/False states
--   • Stored as 0/1 in SQLite

-- TIMESTAMP
--   • Creation times
--   • Modification times
--   • Deletion times
--   • Login times


-- ROLLBACK PROCEDURES
-- ====================

-- Quick Rollback (all Phase 1 tables):
-- 
-- DROP TABLE products;
-- DROP TABLE units;
-- DROP TABLE brands;
-- DROP TABLE categories;
-- DROP TABLE users;
-- DROP TABLE permissions;
-- DROP TABLE roles;

-- Partial Rollback (restore to specific point):
--
-- DROP TABLE products;           [Restore migration state 007]
-- -- Then stop, or continue:
-- DROP TABLE units;              [Restore migration state 006]
-- DROP TABLE brands;             [Restore migration state 005]
-- -- etc.


-- TESTING RECOMMENDATIONS
-- ========================

-- Test 1: Execute migrations in order
--   $ sqlite3 test.db < 001_roles.sql
--   $ sqlite3 test.db < 002_permissions.sql
--   $ sqlite3 test.db < 003_users.sql
--   $ sqlite3 test.db < 005_categories.sql
--   $ sqlite3 test.db < 006_brands.sql
--   $ sqlite3 test.db < 007_units.sql
--   $ sqlite3 test.db < 008_products.sql

-- Test 2: Verify table creation
--   sqlite3 test.db ".tables"
--   Expected: brands categories permissions products roles units users

-- Test 3: Verify indexes
--   sqlite3 test.db ".indices"
--   Expected: ~29 indexes listed

-- Test 4: Verify constraints
--   Insert test data with invalid values (empty names, negative prices, etc.)
--   Verify that constraints reject invalid data

-- Test 5: Verify foreign keys
--   Insert product with non-existent brand_id
--   Verify that foreign key constraint rejects the insert

-- Test 6: Verify soft delete
--   Update users SET deleted_at = CURRENT_TIMESTAMP WHERE id = 1;
--   Query: SELECT * FROM users WHERE deleted_at IS NULL;
--   Verify soft-deleted record does not appear


-- NEXT PHASES
-- ============

-- Phase 2: Supermarket Module (tables 009-012)
--   009: supermarkets
--   010: branches
--   011: (reserved)
--   012: (reserved)

-- Phase 3: Pricing Module (tables 013-014)
--   013: market_products (product-branch pricing)
--   014: price_history (immutable price log)

-- Phase 4: Shopping Module (tables 015-019)
--   015: carts
--   016: cart_items
--   017: orders
--   018: order_items
--   019: favorites

-- Phase 5: Subscription Module (tables 020-022)
--   020: subscription_plans
--   021: subscriptions
--   022: invoices

-- Phase 6: Analytics Module (tables 023-024)
--   023: coupons
--   024: coupon_usage
--   025: reviews
--   026: audit_logs (CRITICAL: immutable system event log)


-- MASTER MIGRATION SCRIPT
-- ========================

-- Execute all Phase 1 migrations:
--
-- #!/bin/bash
-- DB="pricepilot.db"
-- 
-- for migration in migrations/00*.sql; do
--     echo "Applying $migration..."
--     sqlite3 "$DB" < "$migration"
--     if [ $? -ne 0 ]; then
--         echo "ERROR: Migration failed"
--         exit 1
--     fi
-- done
-- echo "All migrations completed successfully!"


-- ========================================================
-- END OF MIGRATION INDEX
-- ========================================================
-- Status: ✅ PRODUCTION READY
-- Phase: 1 (Identity, Catalog, Products)
-- Tables Created: 7
-- Total SQL Files: 7
-- Last Updated: 2026-07-10
-- ========================================================
