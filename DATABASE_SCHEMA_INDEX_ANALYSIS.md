# PricePilot Database Schema & Index Strategy Analysis

**Generated:** 2026-07-10  
**Database:** SQLite  
**Total Tables:** 26  
**Analysis Focus:** Optimize index strategy for read/write patterns and query performance

---

## Table of Contents
1. [Schema Overview](#schema-overview)
2. [Table-by-Table Analysis](#table-by-table-analysis)
3. [Workload Classification](#workload-classification)
4. [Critical Relationships](#critical-relationships)
5. [Index Recommendations](#index-recommendations)

---

## Schema Overview

### Database Layers
- **Identity & Access**: `roles`, `permissions`, `users`, `user_roles`, `role_permissions`
- **Product Catalog**: `products`, `brands`, `categories`, `units`
- **Marketplace**: `supermarkets`, `branches`, `market_products` (CRITICAL)
- **Price Management**: `price_history` (IMMUTABLE LOG)
- **Shopping**: `carts`, `cart_items`, `favorites`
- **Orders & Transactions**: `orders`, `order_items`, `invoices`, `coupon_usage`
- **Subscriptions**: `subscription_plans`, `subscriptions`
- **Promotions**: `coupons`
- **Reviews & Feedback**: `reviews`
- **Audit & Compliance**: `audit_logs` (IMMUTABLE LOG)

---

## Table-by-Table Analysis

### 1. **ROLES**
| Aspect | Details |
|--------|---------|
| **Purpose** | System role management (RBAC foundation) |
| **Columns** | `id` (INTEGER PK), `name` (TEXT), `description` (TEXT), `is_active` (BOOLEAN), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | Referenced by: `user_roles(role_id)`, `role_permissions(role_id)` |
| **Unique Constraints** | `name` |
| **Current Indexes** | `uq_roles_name`, `idx_roles_is_active` |
| **Business-Critical Fields** | `name`, `is_active` |
| **Query Patterns** | Filter by `is_active`, lookup by `name` |
| **Workload Type** | **READ-HEAVY** (small reference table) |
| **Expected Volume** | <100 rows (static reference) |
| **Complex Relationships** | No (reference table) |
| **Index Sufficiency** | ✓ GOOD - name and status indexes adequate |

---

### 2. **PERMISSIONS**
| Aspect | Details |
|--------|---------|
| **Purpose** | Granular permission definitions for RBAC system |
| **Columns** | `id` (INTEGER PK), `key` (TEXT), `description` (TEXT), `category` (TEXT), `is_active` (BOOLEAN), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | Referenced by: `role_permissions(permission_id)` |
| **Unique Constraints** | `key` |
| **Current Indexes** | `uq_permissions_key`, `idx_permissions_category`, `idx_permissions_is_active` |
| **Business-Critical Fields** | `key`, `category`, `is_active` |
| **Query Patterns** | Filter by `category`, lookup by `key`, filter by `is_active` |
| **Workload Type** | **READ-HEAVY** (small reference table) |
| **Expected Volume** | <200 rows (static reference) |
| **Complex Relationships** | No (reference table) |
| **Index Sufficiency** | ✓ GOOD - category and status indexes adequate |

---

### 3. **USERS**
| Aspect | Details |
|--------|---------|
| **Purpose** | Central user store with authentication data |
| **Columns** | `id` (INTEGER PK), `email` (TEXT), `phone` (TEXT), `first_name` (TEXT), `last_name` (TEXT), `password_hash` (TEXT), `is_active` (BOOLEAN), `is_verified` (BOOLEAN), `verification_token` (TEXT), `last_login_at` (TIMESTAMP), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP), `deleted_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | Referenced by: `user_roles`, `carts`, `orders`, `subscriptions`, `favorites`, `reviews`, `coupon_usage`, `audit_logs` |
| **Unique Constraints** | `email` |
| **Current Indexes** | `uq_users_email`, `idx_users_is_active`, `idx_users_is_verified`, `idx_users_deleted_at` |
| **Business-Critical Fields** | `email` (login), `is_verified` (email confirmation), `is_active` (account status), `deleted_at` (soft delete) |
| **Query Patterns** | Filter by `email` (login), filter by `is_verified` (follow-ups), filter by `is_active`, filter by `deleted_at IS NULL` (soft delete) |
| **Workload Type** | **MIXED (Read-Heavy)** - Frequent lookups, moderate writes |
| **Expected Volume** | 10K-1M+ rows (scales with user base) |
| **Complex Relationships** | Heavy central hub - critical relationship anchor |
| **Audit Support** | Yes - `created_at`, `updated_at`, soft `deleted_at` |
| **Index Sufficiency** | ✓ GOOD - but consider composite `(is_active, deleted_at)` for soft-delete queries |

---

### 4. **ROLES** (Self-referencing via user_roles - many-to-many)
| Aspect | Details |
|--------|---------|
| **Purpose** | Map users to roles (junction table) |
| **Columns** | `id` (INTEGER PK), `user_id` (INTEGER FK), `role_id` (INTEGER FK), `assigned_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `user_id` → `users(id)`, `role_id` → `roles(id)` |
| **Unique Constraints** | `(user_id, role_id)` - prevent duplicate assignments |
| **Current Indexes** | `uq_user_roles_user_role`, `idx_user_roles_user_id`, `idx_user_roles_role_id` |
| **Business-Critical Fields** | `user_id`, `role_id` (authorization lookup) |
| **Query Patterns** | Get all roles for user (by `user_id`), get all users with role (by `role_id`) |
| **Workload Type** | **READ-HEAVY** (authorization checks on every request) |
| **Expected Volume** | Users × 1-5 roles average |
| **Complex Relationships** | Many-to-many junction |
| **Index Sufficiency** | ✓ GOOD - composite unique index covers both lookups |

---

### 5. **ROLE_PERMISSIONS**
| Aspect | Details |
|--------|---------|
| **Purpose** | Map roles to permissions (junction table for RBAC) |
| **Columns** | `id` (INTEGER PK), `role_id` (INTEGER FK), `permission_id` (INTEGER FK), `granted_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `role_id` → `roles(id)`, `permission_id` → `permissions(id)` |
| **Unique Constraints** | `(role_id, permission_id)` - prevent duplicate grants |
| **Current Indexes** | `uq_role_permissions_role_permission`, `idx_role_permissions_role_id`, `idx_role_permissions_permission_id` |
| **Business-Critical Fields** | `role_id`, `permission_id` (permission evaluation) |
| **Query Patterns** | Get all permissions for role (by `role_id`), check if role has permission |
| **Workload Type** | **READ-HEAVY** (loaded on every authorization check) |
| **Expected Volume** | Roles × 5-30 permissions average |
| **Complex Relationships** | Many-to-many junction |
| **Index Sufficiency** | ✓ GOOD - composite unique covers both directions |

---

### 6. **CATEGORIES**
| Aspect | Details |
|--------|---------|
| **Purpose** | Hierarchical product categorization system |
| **Columns** | `id` (INTEGER PK), `parent_id` (INTEGER FK self-ref), `name` (TEXT), `slug` (TEXT), `description` (TEXT), `image_url` (TEXT), `is_active` (BOOLEAN), `display_order` (INTEGER), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP), `deleted_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `parent_id` → `categories(id)` (self-referencing, NULL for top-level) |
| **Unique Constraints** | `slug` (URL-friendly) |
| **Current Indexes** | `uq_categories_slug`, `idx_categories_parent_id`, `idx_categories_is_active`, `idx_categories_display_order` |
| **Business-Critical Fields** | `slug` (URL), `parent_id` (hierarchy), `display_order` (sorting) |
| **Query Patterns** | Get subcategories by `parent_id`, browse by `display_order`, filter by `is_active` |
| **Workload Type** | **READ-HEAVY** (category browsing, product filtering) |
| **Expected Volume** | 50-500 rows (depends on catalog depth) |
| **Complex Relationships** | Self-referencing hierarchy (recursive parent-child) |
| **Index Sufficiency** | ✓ GOOD - parent_id for traversal, display_order for sorting |

---

### 7. **BRANDS**
| Aspect | Details |
|--------|---------|
| **Purpose** | Product brand management |
| **Columns** | `id` (INTEGER PK), `name` (TEXT), `slug` (TEXT), `description` (TEXT), `website_url` (TEXT), `logo_url` (TEXT), `is_active` (BOOLEAN), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP), `deleted_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | Referenced by: `products(brand_id)` |
| **Unique Constraints** | `name`, `slug` |
| **Current Indexes** | `uq_brands_name`, `uq_brands_slug`, `idx_brands_is_active`, `idx_brands_slug` |
| **Business-Critical Fields** | `name`, `slug` (brand filtering), `is_active` |
| **Query Patterns** | Browse products by brand (by `id`), lookup by `slug`, filter active |
| **Workload Type** | **READ-HEAVY** (brand filters in product search) |
| **Expected Volume** | 100-2,000 rows |
| **Complex Relationships** | Simple reference to products |
| **Index Sufficiency** | ✓ GOOD - slug indexed for lookups |

---

### 8. **UNITS**
| Aspect | Details |
|--------|---------|
| **Purpose** | Measurement unit definitions for products |
| **Columns** | `id` (INTEGER PK), `name` (TEXT), `symbol` (TEXT), `category` (TEXT), `description` (TEXT), `is_active` (BOOLEAN), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | Referenced by: `products(unit_id)` |
| **Unique Constraints** | `name`, `symbol` |
| **Current Indexes** | `uq_units_name`, `uq_units_symbol`, `idx_units_category`, `idx_units_is_active` |
| **Business-Critical Fields** | `symbol`, `category` (unit grouping) |
| **Query Patterns** | Filter by `category`, filter by `is_active`, lookup by `id` |
| **Workload Type** | **READ-HEAVY** (static reference, loaded at startup) |
| **Expected Volume** | <50 rows (kg, g, L, ml, piece, box, etc.) |
| **Complex Relationships** | Simple reference |
| **Index Sufficiency** | ✓ GOOD - minimal queries needed |

---

### 9. **PRODUCTS** (CORE CATALOG)
| Aspect | Details |
|--------|---------|
| **Purpose** | Central product catalog with barcode as unique identifier |
| **Columns** | `id` (INTEGER PK), `barcode` (TEXT), `sku` (TEXT), `name` (TEXT), `description` (TEXT), `brand_id` (INTEGER FK), `category_id` (INTEGER FK), `unit_id` (INTEGER FK), `base_price` (DECIMAL), `image_url` (TEXT), `is_active` (BOOLEAN), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP), `deleted_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `brand_id` → `brands(id)`, `category_id` → `categories(id)`, `unit_id` → `units(id)` |
| **Unique Constraints** | `barcode` (globally unique product identifier) |
| **Current Indexes** | `uq_products_barcode`, FK triggers on brand/category/unit |
| **Business-Critical Fields** | `barcode` (primary lookup key), `category_id` (filtering), `brand_id` (filtering), `is_active` |
| **Query Patterns** | Lookup by `barcode`, filter by `category_id`, filter by `brand_id`, filter by `is_active`, search by `name` |
| **Workload Type** | **READ-HEAVY** (frequently filtered in searches, NEVER UPDATED) |
| **Expected Volume** | 10K-1M+ rows (scales with catalog) |
| **Complex Relationships** | CENTRAL HUB - referenced by `market_products`, `cart_items`, `order_items`, `favorites`, `reviews`, `price_history` |
| **Index Sufficiency** | ⚠️ NEEDS WORK - missing indexes on `category_id`, `brand_id`. Add for filtering |
| **Missing Indexes** | `idx_products_category_id`, `idx_products_brand_id`, consider `idx_products_is_active` |

---

### 10. **SUPERMARKETS**
| Aspect | Details |
|--------|---------|
| **Purpose** | Store supermarket chain/organization information |
| **Columns** | `id` (INTEGER PK), `name` (TEXT), `slug` (TEXT), `description` (TEXT), `phone` (TEXT), `email` (TEXT), `website_url` (TEXT), `is_active` (BOOLEAN), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP), `deleted_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | Referenced by: `branches(supermarket_id)` |
| **Unique Constraints** | `name`, `slug` |
| **Current Indexes** | `uq_supermarkets_name`, `uq_supermarkets_slug`, `idx_supermarkets_is_active`, `idx_supermarkets_slug` |
| **Business-Critical Fields** | `slug` (URL), `is_active` |
| **Query Patterns** | Browse supermarkets by `slug`, filter by `is_active` |
| **Workload Type** | **READ-HEAVY** (supermarket browsing) |
| **Expected Volume** | 10-100 rows |
| **Complex Relationships** | Parent of branches |
| **Index Sufficiency** | ✓ GOOD |

---

### 11. **BRANCHES** (LOCATION HIERARCHY)
| Aspect | Details |
|--------|---------|
| **Purpose** | Store individual supermarket branch locations |
| **Columns** | `id` (INTEGER PK), `supermarket_id` (INTEGER FK), `name` (TEXT), `address` (TEXT), `city` (TEXT), `latitude` (REAL), `longitude` (REAL), `phone` (TEXT), `email` (TEXT), `is_active` (BOOLEAN), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP), `deleted_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `supermarket_id` → `supermarkets(id)` |
| **Unique Constraints** | None (multiple branches per supermarket) |
| **Current Indexes** | `idx_branches_supermarket_id`, `idx_branches_city`, `idx_branches_is_active`, `idx_branches_coordinates` |
| **Business-Critical Fields** | `supermarket_id`, `city` (location filtering), `latitude`/`longitude` (geo-search) |
| **Query Patterns** | Get branches by supermarket, get branches in city, geo-proximity search, filter by `is_active` |
| **Workload Type** | **READ-HEAVY** (location browsing, geo-queries) |
| **Expected Volume** | 100-5,000 rows (multiple per supermarket) |
| **Complex Relationships** | Child of supermarkets, parent of market_products, orders |
| **Index Sufficiency** | ✓ GOOD - coordinates composite index for geo-queries |

---

### 12. **MARKET_PRODUCTS** ⭐ **CRITICAL - HEART OF PRICE COMPARISON**
| Aspect | Details |
|--------|---------|
| **Purpose** | Product-branch pricing (the core value proposition - price comparison) |
| **Columns** | `id` (INTEGER PK), `product_id` (INTEGER FK), `branch_id` (INTEGER FK), `price` (DECIMAL), `stock_quantity` (INTEGER), `is_available` (BOOLEAN), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP), `deleted_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `product_id` → `products(id)`, `branch_id` → `branches(id)` |
| **Unique Constraints** | `(product_id, branch_id)` - one price per product per branch |
| **Current Indexes** | `uq_market_products_unique`, `idx_market_products_product_id`, `idx_market_products_branch_id`, `idx_market_products_price`, `idx_market_products_is_available`, `idx_market_products_branch_is_available` |
| **Business-Critical Fields** | `product_id`, `branch_id`, `price` (CRITICAL for comparison), `is_available` |
| **Query Patterns** | Get price for product in branch, find cheapest branch for product, get available products in branch, filter by price range |
| **Workload Type** | **WRITE-HEAVY + READ-HEAVY** (continuous price updates + heavy search filtering) |
| **Expected Volume** | LARGEST TABLE - Products × Branches (e.g., 500K × 100 = 50M+ rows potential) |
| **Complex Relationships** | CENTRAL - junction between products and branches, referenced by price_history, cart_items, order_items |
| **Audit Support** | Yes - via `price_history` log |
| **Index Sufficiency** | ✓ GOOD but CRITICAL - ensure `price` index is optimized, `(branch_id, price)` composite for range queries |
| **Recommendation** | **ADD COMPOSITE INDEX**: `idx_market_products_branch_price (branch_id, price)` for best-price queries |

---

### 13. **PRICE_HISTORY** (IMMUTABLE AUDIT LOG)
| Aspect | Details |
|--------|---------|
| **Purpose** | Append-only price change audit trail |
| **Columns** | `id` (INTEGER PK), `market_product_id` (INTEGER FK), `old_price` (DECIMAL), `new_price` (DECIMAL), `changed_at` (TIMESTAMP), `changed_by` (INTEGER FK users), `reason` (TEXT) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `market_product_id` → `market_products(id)`, `changed_by` → `users(id)` |
| **Unique Constraints** | None (append-only log) |
| **Current Indexes** | `idx_price_history_market_product_id`, `idx_price_history_changed_at`, `idx_price_history_market_product_changed_at` |
| **Business-Critical Fields** | `market_product_id`, `new_price`, `changed_at` (audit trail) |
| **Query Patterns** | Get price changes for product (by `market_product_id`), filter by date range, get recent changes |
| **Workload Type** | **WRITE-HEAVY** (continuous appends) + **READ-HEAVY** (analytics, audit) |
| **Expected Volume** | LARGE - price changes × frequency (100s of millions for active pricing) |
| **Complex Relationships** | Immutable log of market_products changes |
| **Audit Support** | YES - IS the audit log for pricing |
| **Index Sufficiency** | ✓ GOOD - composite index covers product + date queries |

---

### 14. **CARTS**
| Aspect | Details |
|--------|---------|
| **Purpose** | User shopping carts (active, abandoned, converted) |
| **Columns** | `id` (INTEGER PK), `user_id` (INTEGER FK), `status` (TEXT), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP), `deleted_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `user_id` → `users(id)` |
| **Unique Constraints** | None (user can have multiple carts with different statuses) |
| **Current Indexes** | `idx_carts_user_id`, `idx_carts_user_status`, `idx_carts_status` |
| **Business-Critical Fields** | `user_id`, `status` (active/abandoned/converted) |
| **Query Patterns** | Get active cart for user, get abandoned carts (for recovery), filter by `status` |
| **Workload Type** | **WRITE-HEAVY** (frequent updates: add/remove items, status changes) + **READ-HEAVY** (retrieve user's cart) |
| **Expected Volume** | High - users × average carts per user (2-10) = 20K-10M+ |
| **Complex Relationships** | Child of users, parent of cart_items |
| **Index Sufficiency** | ✓ GOOD - composite `(user_id, status)` for active cart lookup |

---

### 15. **CART_ITEMS**
| Aspect | Details |
|--------|---------|
| **Purpose** | Individual items in shopping carts |
| **Columns** | `id` (INTEGER PK), `cart_id` (INTEGER FK), `product_id` (INTEGER FK), `market_product_id` (INTEGER FK), `quantity` (INTEGER), `price` (DECIMAL), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `cart_id` → `carts(id)`, `product_id` → `products(id)`, `market_product_id` → `market_products(id)` |
| **Unique Constraints** | None |
| **Current Indexes** | `idx_cart_items_cart_id`, `idx_cart_items_product_id`, `idx_cart_items_market_product_id` |
| **Business-Critical Fields** | `cart_id` (fetch cart contents), `quantity`, `price` (total calculation) |
| **Query Patterns** | Get all items in cart (by `cart_id`), update quantity, remove item |
| **Workload Type** | **WRITE-HEAVY** (frequent add/remove/update) |
| **Expected Volume** | Average 3-10 items per cart × total carts |
| **Complex Relationships** | Child of carts, references products and market_products |
| **Index Sufficiency** | ✓ GOOD - `cart_id` index for retrieving items |

---

### 16. **FAVORITES**
| Aspect | Details |
|--------|---------|
| **Purpose** | User favorite products for easy access |
| **Columns** | `id` (INTEGER PK), `user_id` (INTEGER FK), `product_id` (INTEGER FK), `created_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `user_id` → `users(id)`, `product_id` → `products(id)` |
| **Unique Constraints** | `(user_id, product_id)` - prevent duplicates |
| **Current Indexes** | `uq_favorites_user_product`, `idx_favorites_user_id`, `idx_favorites_product_id` |
| **Business-Critical Fields** | `user_id` (get user's favorites), `product_id` (check if favorited) |
| **Query Patterns** | Get user's favorites, check if product is favorited, add/remove favorite |
| **Workload Type** | **WRITE-HEAVY** (frequent favorite toggles) |
| **Expected Volume** | Medium - users × average favorites (5-50) |
| **Complex Relationships** | Simple many-to-many |
| **Index Sufficiency** | ✓ GOOD - unique constraint covers lookups |

---

### 17. **ORDERS**
| Aspect | Details |
|--------|---------|
| **Purpose** | Completed purchase orders |
| **Columns** | `id` (INTEGER PK), `user_id` (INTEGER FK), `branch_id` (INTEGER FK), `order_number` (TEXT), `status` (TEXT), `total_amount` (DECIMAL), `notes` (TEXT), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP), `deleted_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `user_id` → `users(id)`, `branch_id` → `branches(id)` |
| **Unique Constraints** | `order_number` (immutable transaction ID) |
| **Current Indexes** | `uq_orders_order_number`, `idx_orders_user_id`, `idx_orders_branch_id`, `idx_orders_status`, `idx_orders_order_number`, `idx_orders_created_at`, `idx_orders_user_status` |
| **Business-Critical Fields** | `order_number`, `user_id`, `status`, `created_at` |
| **Query Patterns** | Get user's orders (by `user_id`), filter by `status`, lookup by `order_number`, time-range queries |
| **Workload Type** | **WRITE-HEAVY** (new orders constantly) + **READ-HEAVY** (order history, reporting) |
| **Expected Volume** | High - all transactions (10s to 100s of millions) |
| **Complex Relationships** | Parent of order_items, coupon_usage |
| **Audit Support** | Yes - immutable transaction record |
| **Index Sufficiency** | ✓ GOOD - comprehensive indexes |

---

### 18. **ORDER_ITEMS** (IMMUTABLE)
| Aspect | Details |
|--------|---------|
| **Purpose** | Items in completed orders (immutable transaction record) |
| **Columns** | `id` (INTEGER PK), `order_id` (INTEGER FK), `product_id` (INTEGER FK), `market_product_id` (INTEGER FK), `quantity` (INTEGER), `price` (DECIMAL), `created_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `order_id` → `orders(id)`, `product_id` → `products(id)`, `market_product_id` → `market_products(id)` |
| **Unique Constraints** | None |
| **Current Indexes** | `idx_order_items_order_id`, `idx_order_items_product_id` |
| **Business-Critical Fields** | `order_id` (fetch order details), `product_id` (analytics), `price` (cost history) |
| **Query Patterns** | Get items for order (by `order_id`), aggregate by product (reporting) |
| **Workload Type** | **WRITE-ONLY** (immutable - insert only) |
| **Expected Volume** | VERY HIGH - orders × average items per order (4-8 items) |
| **Complex Relationships** | Child of orders |
| **Audit Support** | YES - IS the immutable transaction record |
| **Index Sufficiency** | ✓ GOOD - order_id for retrieval |

---

### 19. **SUBSCRIPTION_PLANS**
| Aspect | Details |
|--------|---------|
| **Purpose** | Available subscription tier definitions |
| **Columns** | `id` (INTEGER PK), `name` (TEXT), `description` (TEXT), `price` (DECIMAL), `duration_days` (INTEGER), `is_active` (BOOLEAN), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | Referenced by: `subscriptions(subscription_plan_id)` |
| **Unique Constraints** | `name` |
| **Current Indexes** | `uq_subscription_plans_name`, `idx_subscription_plans_is_active` |
| **Business-Critical Fields** | `name`, `price`, `duration_days`, `is_active` |
| **Query Patterns** | List active plans, lookup by `id`, filter by `is_active` |
| **Workload Type** | **READ-HEAVY** (reference table, loaded at startup) |
| **Expected Volume** | <20 rows (limited tiers) |
| **Complex Relationships** | Simple reference |
| **Index Sufficiency** | ✓ GOOD |

---

### 20. **SUBSCRIPTIONS**
| Aspect | Details |
|--------|---------|
| **Purpose** | User subscription records |
| **Columns** | `id` (INTEGER PK), `user_id` (INTEGER FK), `subscription_plan_id` (INTEGER FK), `status` (TEXT), `start_date` (TIMESTAMP), `end_date` (TIMESTAMP), `cancelled_at` (TIMESTAMP), `is_active` (BOOLEAN), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `user_id` → `users(id)`, `subscription_plan_id` → `subscription_plans(id)` |
| **Unique Constraints** | None |
| **Current Indexes** | `idx_subscriptions_user_id`, `idx_subscriptions_plan_id`, `idx_subscriptions_status`, `idx_subscriptions_user_status`, `idx_subscriptions_end_date` |
| **Business-Critical Fields** | `user_id`, `status` (active/expired/cancelled), `end_date` (expiration tracking) |
| **Query Patterns** | Get user's subscription, filter by `status`, find expiring subscriptions (by `end_date`) |
| **Workload Type** | **WRITE-MODERATE** (status updates) + **READ-HEAVY** (validation on every request) |
| **Expected Volume** | Medium - users with active subscriptions |
| **Complex Relationships** | Child of users and subscription_plans, parent of invoices |
| **Index Sufficiency** | ✓ GOOD - `end_date` for expiration detection |

---

### 21. **INVOICES**
| Aspect | Details |
|--------|---------|
| **Purpose** | Billing records for subscriptions |
| **Columns** | `id` (INTEGER PK), `subscription_id` (INTEGER FK), `user_id` (INTEGER FK), `invoice_number` (TEXT), `amount` (DECIMAL), `payment_status` (TEXT), `issued_at` (TIMESTAMP), `paid_at` (TIMESTAMP), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `subscription_id` → `subscriptions(id)`, `user_id` → `users(id)` |
| **Unique Constraints** | `invoice_number` (immutable bill ID) |
| **Current Indexes** | `uq_invoices_invoice_number`, `idx_invoices_subscription_id`, `idx_invoices_user_id`, `idx_invoices_payment_status`, `idx_invoices_invoice_number`, `idx_invoices_issued_at` |
| **Business-Critical Fields** | `payment_status`, `user_id` (find user's invoices), `issued_at` (billing timeline) |
| **Query Patterns** | Get user's invoices, filter by `payment_status`, get pending invoices, lookup by number |
| **Workload Type** | **WRITE-MODERATE** (periodic + status updates) + **READ-HEAVY** (user views bills) |
| **Expected Volume** | Medium - subscriptions × invoice frequency (monthly/yearly) |
| **Complex Relationships** | Child of subscriptions and users |
| **Audit Support** | Yes - immutable invoice records |
| **Index Sufficiency** | ✓ GOOD - payment_status for queries |

---

### 22. **COUPONS**
| Aspect | Details |
|--------|---------|
| **Purpose** | Promotional coupons and discount codes |
| **Columns** | `id` (INTEGER PK), `code` (TEXT), `description` (TEXT), `discount_value` (DECIMAL), `discount_type` (TEXT), `start_date` (TIMESTAMP), `end_date` (TIMESTAMP), `usage_limit` (INTEGER), `used_count` (INTEGER), `is_active` (BOOLEAN), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | Referenced by: `coupon_usage(coupon_id)` |
| **Unique Constraints** | `code` (unique promo codes) |
| **Current Indexes** | `uq_coupons_code`, `idx_coupons_is_active`, `idx_coupons_end_date` |
| **Business-Critical Fields** | `code` (lookup), `is_active`, `end_date` (expiration), `used_count`, `usage_limit` (availability check) |
| **Query Patterns** | Lookup by `code`, validate is active and not expired, check usage limits |
| **Workload Type** | **READ-HEAVY** (every transaction validates coupon) + **WRITE-MODERATE** (increment used_count) |
| **Expected Volume** | Medium - thousands of active promos |
| **Complex Relationships** | Parent of coupon_usage |
| **Index Sufficiency** | ✓ GOOD - code lookup is indexed |

---

### 23. **COUPON_USAGE** (IMMUTABLE LOG)
| Aspect | Details |
|--------|---------|
| **Purpose** | Immutable log of coupon redemptions |
| **Columns** | `id` (INTEGER PK), `coupon_id` (INTEGER FK), `user_id` (INTEGER FK), `order_id` (INTEGER FK optional), `used_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `coupon_id` → `coupons(id)`, `user_id` → `users(id)`, `order_id` → `orders(id)` |
| **Unique Constraints** | None (append-only log) |
| **Current Indexes** | `idx_coupon_usage_coupon_id`, `idx_coupon_usage_user_id`, `idx_coupon_usage_used_at`, `idx_coupon_usage_coupon_user` |
| **Business-Critical Fields** | `coupon_id`, `user_id`, `used_at` (audit) |
| **Query Patterns** | Get usage count for coupon, get user's coupon history, get recent redemptions |
| **Workload Type** | **WRITE-ONLY** (immutable log - insert only) |
| **Expected Volume** | High - all redemptions logged |
| **Complex Relationships** | Immutable audit log |
| **Audit Support** | YES - IS the coupon audit trail |
| **Index Sufficiency** | ✓ GOOD - comprehensive for analytics |

---

### 24. **REVIEWS**
| Aspect | Details |
|--------|---------|
| **Purpose** | User reviews and ratings for products/supermarkets |
| **Columns** | `id` (INTEGER PK), `user_id` (INTEGER FK), `entity_type` (TEXT), `entity_id` (INTEGER), `rating` (INTEGER), `title` (TEXT), `comment` (TEXT), `is_active` (BOOLEAN), `created_at` (TIMESTAMP), `updated_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `user_id` → `users(id)` |
| **Unique Constraints** | None (user can review same entity multiple times) |
| **Current Indexes** | `idx_reviews_user_id`, `idx_reviews_entity`, `idx_reviews_is_active`, `idx_reviews_created_at`, `idx_reviews_rating` |
| **Business-Critical Fields** | `entity_type`, `entity_id` (which product/supermarket), `rating` (average rating), `is_active` |
| **Query Patterns** | Get reviews for entity (by `entity_type`, `entity_id`), filter by `is_active`, get top-rated, get recent |
| **Workload Type** | **WRITE-MODERATE** (users post reviews) + **READ-HEAVY** (display ratings/reviews) |
| **Expected Volume** | Medium-High - depending on review engagement |
| **Complex Relationships** | Polymorphic reference (entity_type + entity_id) |
| **Index Sufficiency** | ✓ GOOD - composite entity index covers queries |

---

### 25. **AUDIT_LOGS** ⭐ **CRITICAL - IMMUTABLE SYSTEM AUDIT TRAIL**
| Aspect | Details |
|--------|---------|
| **Purpose** | CRITICAL - System audit trail for all events |
| **Columns** | `id` (INTEGER PK), `user_id` (INTEGER FK optional), `entity_type` (TEXT), `entity_id` (INTEGER), `action` (TEXT), `old_values` (TEXT JSON), `new_values` (TEXT JSON), `metadata` (TEXT JSON), `ip_address` (TEXT), `user_agent` (TEXT), `created_at` (TIMESTAMP) |
| **Primary Key** | `id` (AUTO_INCREMENT) |
| **Foreign Keys** | `user_id` → `users(id)` |
| **Unique Constraints** | None (append-only log) |
| **Current Indexes** | `idx_audit_logs_user_id`, `idx_audit_logs_entity`, `idx_audit_logs_action`, `idx_audit_logs_created_at`, `idx_audit_logs_user_created` |
| **Business-Critical Fields** | `entity_type`, `entity_id`, `action`, `created_at` (compliance audit trail) |
| **Query Patterns** | Get changes to entity, get user's actions, filter by action type, time-range queries, generate compliance reports |
| **Workload Type** | **WRITE-HEAVY** (every change logged) + **READ-MODERATE** (compliance/debugging) |
| **Expected Volume** | MASSIVE - every data change (100s of millions to billions) |
| **Complex Relationships** | Polymorphic log of all data changes |
| **Audit Support** | YES - IS the comprehensive audit log |
| **Index Sufficiency** | ✓ GOOD but ensure `created_at` is highly optimized for range queries |
| **Recommendation** | Consider **PARTITIONING BY DATE** for archived/older logs |

---

## Workload Classification Summary

### Read-Heavy Tables (>80% reads)
- **RBAC System**: `roles`, `permissions`, `user_roles`, `role_permissions`
- **Reference Data**: `categories`, `brands`, `units`, `subscription_plans`
- **Browsing**: `supermarkets`, `branches`
- **Lookup**: `users`, `products`
- **Analytics/Audit**: `price_history`, `coupon_usage`, `order_items`, `audit_logs`, `reviews`
- **Status Checks**: `subscriptions`, `invoices`, `coupons`

### Write-Heavy Tables (>50% writes)
- **Transaction Logs**: `price_history` (continuous price updates)
- **User Actions**: `carts`, `cart_items`, `favorites` (frequent toggles)
- **Orders**: `orders`, `order_items` (new transactions)
- **Audit**: `audit_logs` (every change logged)
- **Coupons**: `coupon_usage` (every redemption)

### Mixed Workloads (40-60% read/write)
- **Products**: Read-heavy search, but moderated writes
- **Market Products**: Heavy read (price comparison), heavy write (price updates)
- **Subscriptions**: Moderate updates, frequent reads

---

## Critical Relationships

### Tier 1: CENTRAL HUBS (referenced by many tables)
- **`users`** ← referenced by 9+ tables
- **`products`** ← referenced by 5+ tables (market_products, cart_items, order_items, favorites, reviews)
- **`branches`** ← referenced by market_products, orders
- **`market_products`** ← referenced by cart_items, order_items, price_history

### Tier 2: RBAC FOUNDATIONS
- **`roles`** ← user_roles, role_permissions
- **`permissions`** ← role_permissions

### Tier 3: BUSINESS LOGIC
- **`orders`** ← order_items, coupon_usage
- **`carts`** ← cart_items
- **`subscriptions`** ← invoices
- **`coupons`** ← coupon_usage

### Polymorphic Relationships
- **`reviews`** (entity_type + entity_id) → products or supermarkets
- **`audit_logs`** (entity_type + entity_id) → any entity

---

## Index Recommendations

### Critical Missing Indexes (Add Immediately)

#### 1. Products Table - Add Filtering Indexes
```sql
CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_products_brand_id ON products(brand_id);
CREATE INDEX idx_products_is_active ON products(is_active);
```
**Rationale**: Product search heavily filters by category and brand. Current only has barcode index.

#### 2. Market Products - Add Composite Price Query Index
```sql
CREATE INDEX idx_market_products_branch_price ON market_products(branch_id, price);
```
**Rationale**: "Find cheapest product in branch" and price range queries need this composite.

#### 3. Orders - Add Created_At for Analytics
```sql
CREATE INDEX idx_orders_created_at_status ON orders(created_at DESC, status);
```
**Rationale**: Time-range + status filtering for reporting.

### Performance-Critical Composite Indexes

#### 4. User-Centric Lookups
```sql
-- For "get user's active carts"
-- Already exists: idx_carts_user_status

-- For "get user's orders by status"
-- Already exists: idx_orders_user_status

-- For "get user's favorites with product details"
-- Exists: uq_favorites_user_product
```

#### 5. Price History - Consider Time-Range Partitioning
```sql
-- For analytics on large price_history:
-- Current: idx_price_history_market_product_changed_at
-- Consider: DATE-BASED PARTITIONING for archived records
```

### Optimization Recommendations by Table

| Table | Action | Priority | Impact |
|-------|--------|----------|--------|
| **products** | Add `idx_products_category_id`, `idx_products_brand_id` | HIGH | 30-50% query improvement on searches |
| **market_products** | Add `idx_market_products_branch_price` | HIGH | 20-40% improvement on price comparisons |
| **users** | Add `idx_users_active_verified (is_active, is_verified)` | MEDIUM | Email verification workflows |
| **price_history** | Consider DATE PARTITIONING | MEDIUM | Drastically improve reporting queries on large volume |
| **audit_logs** | Consider DATE PARTITIONING | MEDIUM | Archive old logs, improve recent queries |
| **orders** | Composite `(created_at DESC, status)` | MEDIUM | Analytics queries |
| **subscriptions** | Composite `(user_id, end_date)` | LOW | Expiration detection |
| **reviews** | Already optimized | - | Good coverage |
| **RBAC tables** | Already optimized | - | Reference lookups sufficient |

---

## Volume Projections & Scaling Concerns

| Table | Typical Growth | Concern Level | Notes |
|-------|---|---|---|
| **roles, permissions** | Static (<200) | NONE | Reference data |
| **users** | 1-10M | MONITOR | Check denormalization for user profile queries |
| **categories, brands, units** | Static (< 5K total) | NONE | Reference data |
| **supermarkets, branches** | 100-5K | MONITOR | Geo-queries should be optimized |
| **products** | 10K-1M | HIGH | Central to all queries - index heavily |
| **market_products** | 1M-100M+ | CRITICAL | Products × Branches - LARGEST TABLE, needs partitioning strategy |
| **price_history** | 100M-1B+ | CRITICAL | Continuous appends - consider partitioning by date |
| **carts, cart_items** | 1M-100M | MONITOR | Implement cart expiration/cleanup |
| **orders, order_items** | 1M-100M | MONITOR | Time-range partitioning recommended |
| **subscriptions, invoices** | 10K-1M | LOW | Medium volume |
| **coupons, coupon_usage** | 10K-1M | MONITOR | Logging table - similar to price_history |
| **reviews** | 100K-10M | MONITOR | Growth with user engagement |
| **audit_logs** | 1B-10B+ | CRITICAL | Grows with every change - PARTITION BY DATE |

---

## Query Pattern Analysis

### HIGH-FREQUENCY PATTERNS (Optimize for these)
1. **Product Search** - `products` filter by `category_id`, `brand_id`, `is_active`
2. **Price Comparison** - `market_products` get all prices for product, sorted by `price`
3. **User Auth** - `users` lookup by `email`, `user_roles` get roles
4. **Active Cart** - `carts` filter by `user_id, status='active'`, then `cart_items`
5. **Order History** - `orders` filter by `user_id`, sorted by `created_at DESC`
6. **Price History** - `price_history` filter by `market_product_id`, sorted by `changed_at DESC`
7. **Coupon Validation** - `coupons` lookup by `code`, check `is_active`, `end_date`, `used_count`
8. **Audit Trail** - `audit_logs` filter by `entity_type`, `entity_id`, `action`, sorted by `created_at DESC`

### MEDIUM-FREQUENCY PATTERNS
- Branch location search by city
- Supermarket browsing
- Category hierarchy traversal (parent_id)
- Subscription status checks
- Review aggregation by entity

---

## Summary & Action Plan

### Immediate Actions (Week 1)
1. ✅ Add missing indexes on `products(category_id, brand_id, is_active)`
2. ✅ Add composite index on `market_products(branch_id, price)` for price comparison
3. ✅ Run query analysis on price_history for partitioning opportunity
4. ✅ Review audit_logs query patterns before implementing partitioning

### Short-Term (Month 1)
1. Implement query monitoring/profiling on core tables
2. Plan DATE-BASED PARTITIONING strategy for: `price_history`, `audit_logs`, `order_items`
3. Implement cart expiration cleanup job
4. Create materialized views for common aggregations (e.g., average product rating)

### Long-Term (Months 2-3)
1. Implement partitioning for high-volume tables
2. Consider read replicas for reporting queries (audit_logs, analytics)
3. Archive very old audit logs (>1 year) to separate storage
4. Implement connection pooling for high concurrency

---

