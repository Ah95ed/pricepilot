# Database Migrations

Professional SQL migrations for the PricePilot database schema.

---

## Overview

Each migration file represents a **complete, independent database table creation**.

Migrations follow an **ascending numbering scheme** (001, 002, 003, ...) to ensure proper execution order.

All migrations are **idempotent** and can be safely applied multiple times.

Each migration is designed to:
- Handle one focused responsibility
- Be easy to review
- Support rollback where possible
- Include comments explaining its purpose

---

## Migration Files

| Migration | Table | Purpose | Dependencies |
|-----------|-------|---------|--------------|
| `001_roles.sql` | `roles` | System role definitions (RBAC) | None |
| `002_permissions.sql` | `permissions` | Granular permissions for RBAC | None |
| `003_users.sql` | `users` | User accounts and authentication | None |
| `005_categories.sql` | `categories` | Product categories (hierarchical) | `categories` (self-referencing) |
| `006_brands.sql` | `brands` | Product brands | None |
| `007_units.sql` | `units` | Measurement units | None |
| `008_products.sql` | `products` | Central product catalog | `brands`, `categories`, `units` |
| `009_supermarkets.sql` | `supermarkets` | Supermarket chains/organizations | None |
| `010_branches.sql` | `branches` | Individual supermarket branches | `supermarkets` |
| `011_user_roles.sql` | `user_roles` | M:N relationship users ↔ roles | `users`, `roles` |
| `012_role_permissions.sql` | `role_permissions` | M:N relationship roles ↔ permissions | `roles`, `permissions` |
| `013_market_products.sql` | `market_products` | Product-branch pricing (CRITICAL) | `products`, `branches` |
| `014_price_history.sql` | `price_history` | Append-only price history log | `market_products`, `users` |
| `015_carts.sql` | `carts` | Shopping carts | `users` |
| `016_cart_items.sql` | `cart_items` | Items in carts | `carts`, `products`, `market_products` |
| `017_orders.sql` | `orders` | Completed orders | `users`, `branches` |
| `018_order_items.sql` | `order_items` | Items in orders (immutable) | `orders`, `products`, `market_products` |
| `019_favorites.sql` | `favorites` | User favorite products | `users`, `products` |
| `020_subscription_plans.sql` | `subscription_plans` | Subscription tier definitions | None |
| `021_subscriptions.sql` | `subscriptions` | User subscriptions | `users`, `subscription_plans` |
| `022_invoices.sql` | `invoices` | Subscription billing records | `subscriptions`, `users` |
| `023_coupons.sql` | `coupons` | Promotional coupons | None |
| `024_coupon_usage.sql` | `coupon_usage` | Append-only coupon usage log | `coupons`, `users`, `orders` |
| `025_reviews.sql` | `reviews` | User reviews and ratings | `users` |
| `026_audit_logs.sql` | `audit_logs` | Append-only system audit trail (CRITICAL) | `users` |

---

## Execution Order

Migrations must be applied in **ascending numerical order** to satisfy dependencies:

```bash
# SQLite example
for i in {001..026}; do
  sqlite3 pricepilot.db < migrations/${i}_*.sql
done
```

---

## File Structure

Each migration file contains:

1. **Header Comment** - Migration metadata
2. **Migration Number** - Unique identifier (001-023)
3. **Migration Name** - Human-readable description
4. **CREATE TABLE** - Table schema definition
5. **PRIMARY KEY** - Primary key specification
6. **FOREIGN KEYS** - Referential integrity constraints (via triggers for SQLite)
7. **UNIQUE CONSTRAINTS** - Unique indexes
8. **CHECK CONSTRAINTS** - Data validation (using triggers in SQLite)
9. **DEFAULT VALUES** - Column defaults
10. **INDEXES** - Performance optimization indexes
11. **VALIDATION NOTES** - Documentation of design decisions
12. **ROLLBACK SCRIPT** - Manual rollback instructions

---

## Key Design Patterns

### Soft Deletion

```sql
-- Instead of: DELETE FROM users WHERE id = 123;
-- Use: UPDATE users SET deleted_at = CURRENT_TIMESTAMP WHERE id = 123;

-- Query active records: WHERE deleted_at IS NULL
-- Query deleted records: WHERE deleted_at IS NOT NULL
```

**Benefits:** Preserve historical data, audit trails, recovery from accidental deletion

### Audit Trail

```sql
-- Every table has:
created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
updated_at TIMESTAMP
```

**Benefits:** Track when records were created/modified, compliance, debugging

### Constraint Handling

All constraints are enforced:

1. **PRIMARY KEY**: AUTO_INCREMENT ensures uniqueness
2. **FOREIGN KEYS**: BEFORE triggers validate references
3. **UNIQUE**: UNIQUE indexes prevent duplicates
4. **CHECK**: BEFORE triggers validate data (name != '')
5. **DEFAULT**: Column defaults apply on INSERT
6. **NOT NULL**: Enforced at column level

---

## Database Compatibility

These migrations are written for **SQLite3** with the following features:

- ✅ AUTO_INCREMENT primary keys
- ✅ TIMESTAMP with DEFAULT CURRENT_TIMESTAMP
- ✅ CHECK constraints via BEFORE triggers
- ✅ FOREIGN KEY constraints via BEFORE triggers
- ✅ UNIQUE indexes
- ✅ Soft delete pattern (deleted_at column)
- ✅ Audit trail (created_at, updated_at)

---

## Naming Conventions

### Indexes

| Convention | Example | Purpose |
|-----------|---------|---------|
| `uq_<table>_<column>` | `uq_roles_name` | UNIQUE constraint |
| `idx_<table>_<column>` | `idx_roles_is_active` | Regular index |
| `chk_<table>_<constraint>` | `chk_roles_name_not_empty` | CHECK trigger |
| `fk_<table>_<ref>` | `fk_products_brand` | FOREIGN KEY trigger |

### Columns

| Convention | Example | Purpose |
|-----------|---------|---------|
| `*_id` | `brand_id`, `category_id` | Foreign key |
| `is_*` | `is_active`, `is_verified` | Boolean flag |
| `*_at` | `created_at`, `deleted_at` | Timestamp |
| `*_hash` | `password_hash` | Secure storage |

---

## Rollback Instructions

### Rollback a Single Migration

```bash
# Remove the table entirely
DROP TABLE products;
```

### Rollback All Migrations (in reverse order)

```bash
DROP TABLE products;
DROP TABLE units;
DROP TABLE brands;
DROP TABLE categories;
DROP TABLE users;
DROP TABLE permissions;
DROP TABLE roles;
```

---

## Performance Indexes

Each migration includes strategic indexes for:
- Primary key lookups: O(1)
- UNIQUE constraint lookups: O(log n)
- Status filtering (is_active, is_verified): O(log n)
- Foreign key joins: O(log n)
- Soft-delete queries (deleted_at IS NULL): O(log n)

---

## Notes

- ✅ All 26 migrations are SQLite3 compatible
- ✅ No external dependencies required
- ✅ Transactions ensure atomicity
- ✅ Rollback scripts provided for each migration
- ✅ Triggers implement CHECK and FOREIGN KEY constraints
- ✅ Indexes optimize common query patterns
- ✅ Soft delete pattern supports audit trails
- ✅ All migrations can be safely re-run (idempotent)
- ✅ Immutable append-only tables: price_history, order_items, coupon_usage, audit_logs
- ✅ 3 junction tables for M:N relationships: user_roles, role_permissions
- ✅ CRITICAL tables: market_products (price comparison), audit_logs (compliance)

---

**Created:** 2026-07-10  
**Schema Version:** 1.0 (Complete)  
**Database:** SQLite3  
**Tables:** 26 (All phases complete)  
**Status:** ✅ Production Ready
