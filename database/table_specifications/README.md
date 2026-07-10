# Table Specifications Index

Complete specification documentation for all 23 core database tables.

---

## Table List

### Identity Module (5 tables)
| Table | Purpose | Status |
|---|---|---|
| [users](users.md) | Central user store with authentication | ✅ COMPLETE |
| [roles](roles.md) | System roles (customer, admin, owner) | ✅ COMPLETE |
| [permissions](permissions.md) | Granular permissions (create_product, etc.) | ✅ COMPLETE |
| [user_roles](../data_dictionary/user_roles.md) | User to role assignment | ✅ REFERENCED |
| [role_permissions](../data_dictionary/role_permissions.md) | Role to permission assignment | ✅ REFERENCED |

### Catalog Module (4 tables)
| Table | Purpose | Status |
|---|---|---|
| [categories](categories.md) | Product categories (hierarchical) | ✅ COMPLETE |
| [brands](brands.md) | Product brands | ✅ COMPLETE |
| [units](units.md) | Measurement units (kg, L, piece, etc.) | ✅ COMPLETE |
| [products](products.md) | CENTRAL PRODUCT CATALOG (barcode-indexed) | ✅ COMPLETE |

### Supermarket Module (2 tables)
| Table | Purpose | Status |
|---|---|---|
| [supermarkets](supermarkets.md) | Supermarket chains/organizations | ✅ COMPLETE |
| [branches](branches.md) | Individual store locations (with geospatial data) | ✅ COMPLETE |

### Pricing Module (2 tables)
| Table | Purpose | Status |
|---|---|---|
| [market_products](market_products.md) | **HEART OF PRICE COMPARISON** - Product-branch pricing | ✅ COMPLETE |
| [price_history](price_history.md) | **IMMUTABLE PRICE LOG** - Append-only price changes | ✅ COMPLETE |

### Shopping Module (5 tables)
| Table | Purpose | Status |
|---|---|---|
| [carts](carts.md) | User shopping carts (active, abandoned, converted) | ✅ COMPLETE |
| [cart_items](cart_items.md) | Individual items in carts | ✅ COMPLETE |
| [orders](orders.md) | Completed purchase orders | ✅ COMPLETE |
| [order_items](order_items.md) | Items within orders (immutable) | ✅ COMPLETE |
| [favorites](favorites.md) | User favorite products for easy access | ✅ COMPLETE |

### Subscription Module (3 tables)
| Table | Purpose | Status |
|---|---|---|
| [subscription_plans](subscription_plans.md) | Available subscription tiers | ✅ COMPLETE |
| [subscriptions](subscriptions.md) | User subscription records | ✅ COMPLETE |
| [invoices](invoices.md) | Billing records for subscriptions | ✅ COMPLETE |

### Coupon Module (2 tables)
| Table | Purpose | Status |
|---|---|---|
| [coupons](coupons.md) | Promotional codes (fixed/percentage discounts) | ✅ COMPLETE |
| [coupon_usage](coupon_usage.md) | Coupon redemption tracking (immutable log) | ✅ COMPLETE |

### Analytics Module (2 tables)
| Table | Purpose | Status |
|---|---|---|
| [reviews](reviews.md) | Product/supermarket ratings and comments | ✅ COMPLETE |
| [audit_logs](audit_logs.md) | **SYSTEM AUDIT TRAIL** - Immutable event log | ✅ COMPLETE |

---

## Critical Tables

### 1. market_products (Pricing Context)
- **PURPOSE**: WHERE PRICE COMPARISONS ORIGINATE
- **KEY DESIGN**: One product appears in one branch exactly once
- **UNIQUE CONSTRAINT**: (product_id, branch_id) composite uniqueness
- **CRITICAL INDEXES**: 
  - idx_market_products_price (price sorting)
  - idx_market_products_branch_is_available (inventory queries)
  - idx_market_products_product_branch (uniqueness enforcement)

### 2. price_history (Price Audit Trail)
- **PURPOSE**: IMMUTABLE APPEND-ONLY LOG OF ALL PRICE CHANGES
- **DESIGN**: Write-only; never modified or deleted
- **CRITICAL INDEXES**:
  - idx_price_history_market_product_changed_at (composite for trend queries)
- **PERFORMANCE**: Partition by changed_at when exceeds 10M records

### 3. products (Central Catalog)
- **PURPOSE**: CENTRAL TRUTH FOR PRODUCT IDENTITY
- **KEY DESIGN**: Barcode globally unique (never changes)
- **CRITICAL INDEXES**: idx_products_barcode (lookup)
- **PRINCIPLE**: "Product created once, priced many times"

### 4. audit_logs (System Audit Trail)
- **PURPOSE**: IMMUTABLE SYSTEM EVENT LOG
- **DESIGN**: Append-only; critical for security and compliance
- **CRITICAL INDEXES**:
  - idx_audit_logs_entity (entity change history)
  - idx_audit_logs_created_at (time-range queries)
- **PERFORMANCE**: Partition by created_at when exceeds 100M records; archive old records

---

## Naming Convention

All tables and columns follow strict **snake_case** naming:

### Tables
- Format: plural lowercase (users, products, market_products)
- Pattern: descriptive_plural

### Columns
- Format: singular lowercase (id, user_id, created_at, is_active)
- Pattern: descriptive_singular

### Primary Keys
- All tables use `id INTEGER AUTO INCREMENT`

### Foreign Keys
- Format: `fk_[child_table]_[parent_table]`
- Example: `fk_market_products_product`

### Unique Constraints
- Format: `uq_[table]_[column]` or `uq_[table]_[columns]`
- Example: `uq_users_email`, `uq_market_products_unique`

### Indexes
- Format: `idx_[table]_[column]` or `idx_[table]_[columns]`
- Example: `idx_users_email`, `idx_market_products_price`

---

## Data Types Reference

| Type | Usage | Notes |
|---|---|---|
| INTEGER | IDs, counts, ratings | Auto-increment for PKs |
| TEXT | Strings, descriptions, codes | Default for flexibility |
| DECIMAL(10,2) | Prices, amounts | 10 digits, 2 decimals |
| TIMESTAMP | Dates and times | CURRENT_TIMESTAMP default |
| BOOLEAN | Flags (is_active, is_verified) | Stored as 0/1 in D1 |
| REAL | Geographic coordinates (lat/long) | For spatial queries |
| JSON | Complex data (future) | Metadata, features (optional) |

---

## Constraint Strategy

### Foreign Keys
- **RESTRICT**: Prevent deletion if children exist (e.g., cannot delete product if market_products reference it)
- **CASCADE**: Delete children when parent deleted (e.g., delete cart cascades delete cart_items)
- **SET NULL**: Clear reference when parent deleted (optional references only)

### Unique Constraints
- Enforce uniqueness at database level
- Examples: email, barcode, code, order_number, invoice_number

### Check Constraints
- Validate data integrity (prices > 0, valid statuses, date ranges)
- Examples: status IN (...), price > 0, latitude BETWEEN -90 AND 90

---

## Index Strategy

### High-Priority Indexes (CRITICAL)
- **Foreign key columns**: Speeds joins
- **Search/lookup columns**: user_id, email, code, order_number
- **Time-range columns**: created_at for date queries
- **Status/flag columns**: is_active for filtering
- **Price column**: market_products.price for sorting

### Composite Indexes (Performance)
- **(user_id, status)**: User's active items
- **(entity_type, entity_id)**: Entity's history
- **(product_id, branch_id)**: Uniqueness + lookup

### Performance Recommendations
- **Caching**: Roles, permissions, units, subscription_plans (load at startup)
- **Partitioning**: market_products (1M+ records), price_history (10M+ records), audit_logs (100M+ records)
- **Archiving**: price_history, audit_logs (>2 years old)

---

## Immutable Tables

These tables are append-only and NEVER modified or deleted:

| Table | Purpose |
|---|---|
| price_history | Price change audit trail |
| coupon_usage | Coupon redemption log |
| order_items | Purchased items (transaction record) |
| audit_logs | System event log |

---

## Soft Delete Pattern

These user-facing tables use soft delete (deleted_at column) instead of hard deletion:

| Table |
|---|
| users |
| categories |
| brands |
| products |
| supermarkets |
| branches |
| carts |
| orders |
| coupons |

**Audit and immutable tables (price_history, audit_logs, etc.) are NEVER soft deleted.**

---

## Polymorphic Design

Tables supporting multiple entity types:

| Table | Columns | Entities |
|---|---|---|
| reviews | entity_type, entity_id | product, supermarket |
| audit_logs | entity_type, entity_id | Any entity (users, products, orders, etc.) |

---

## Migration Order

Specifications are implemented in this order (dependency-based):

1. **System Tables** (001-002): users, roles, permissions
2. **Junction Tables** (003-004): user_roles, role_permissions
3. **Reference Data** (005-008): categories, brands, units, supermarkets
4. **Hierarchy** (009): branches (references supermarkets)
5. **Central Catalog** (010): products (references categories, brands, units)
6. **Pricing** (011-012): market_products, price_history
7. **Shopping** (013-017): carts, cart_items, orders, order_items, favorites
8. **Subscriptions** (018-020): subscription_plans, subscriptions, invoices
9. **Coupons** (021-022): coupons, coupon_usage
10. **Analytics** (023-024): reviews, audit_logs
11. **Seed Data** (025): Populate reference data
12. **Views/Triggers** (026+): Create materialized views and triggers

---

## Key Design Principles

1. **"Product created once, priced many times"**
   - products table has central product definition
   - market_products table links products to branches with pricing
   - price_history logs all price changes

2. **Immutability for Audit**
   - price_history, coupon_usage, order_items, audit_logs are append-only
   - No modifications to historical records
   - Compliance and forensics friendly

3. **Soft Deletes for User Data**
   - User-facing entities use deleted_at column
   - Data remains for audit, but hidden from queries
   - Restores possible if needed

4. **Indexes for Performance**
   - Foreign key columns indexed automatically
   - High-cardinality lookups (email, code, order_number) indexed
   - Composite indexes for uniqueness and multi-column queries

5. **Naming Consistency**
   - Strict snake_case throughout
   - Predictable naming for maintainability
   - Clear intent (is_active, created_at, updated_at)

---

## Next Steps

1. ✅ All 23 table specifications complete
2. 🟡 SQL implementation (CREATE TABLE statements)
3. 🟡 Index creation and optimization
4. 🟡 Trigger implementation (price history, timestamps)
5. 🟡 View creation (cheapest products, latest prices, etc.)
6. 🟡 Seed data population
7. 🟡 Migration execution in D1
8. 🟡 Testing and validation

---

## Document Cross-References

- [Database Architecture](../01_database_architecture.md) - 9 modules overview
- [ERD](../02_erd.md) - Entity relationships
- [Data Dictionary Overview](../03_data_dictionary.md) - All tables summary
- [Business Rules](../04_business_rules.md) - System-wide rules
- [Migration Plan](../05_migration_plan.md) - Sequential implementation
- [SQL Generation Plan](../06_sql_generation.md) - Implementation details
