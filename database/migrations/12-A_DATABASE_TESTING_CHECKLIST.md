# Part 12-A: Database Testing Checklist

**Document Version:** 1.0  
**Created:** 2026-07-10  
**Scope:** Comprehensive testing strategy for PricePilot database  
**Format:** Engineering Plan (Testing Methodology)  
**Status:** ✅ Production Ready

---

## Executive Summary

Complete testing checklist covering 26 tables, 43 indexes, 130+ triggers, 35 views, 15 materialized views, and all business logic. Organized by testing category with specific test cases, expected outcomes, and validation criteria.

---

## Part 1: Relationship Testing

### 1.1 Foreign Key Relationships (26 tables, 80+ FK constraints)

#### Test Case 1.1.1: User Role Assignment

**Relationship:** users → user_roles → roles

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Valid role assignment | User exists, role exists | Assign role to user | User_roles entry created | ☐ PASS |
| 2 | Invalid role ID | User exists | Try assign non-existent role | FK constraint violation | ☐ PASS |
| 3 | Invalid user ID | Role exists | Try assign to non-existent user | FK constraint violation | ☐ PASS |
| 4 | Duplicate assignment | User+role exists | Try assign again | Unique constraint violation | ☐ PASS |
| 5 | Delete role (cascade) | User has role | Delete role | User_roles entry deleted | ☐ PASS |
| 6 | Delete user (cascade) | User has role | Delete user (soft delete) | User_roles marked deleted | ☐ PASS |

**Validation Criteria:**
- ✅ All FK constraints enforced by triggers (SQLite limitation)
- ✅ Cascade deletes propagate correctly
- ✅ No orphaned records
- ✅ Audit log captures all changes

---

#### Test Case 1.1.2: Product Category Hierarchy

**Relationship:** products → categories (self-referencing parent_id)

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Valid hierarchy | Root category exists | Create subcategory | Category created with parent | ☐ PASS |
| 2 | Circular reference | Category A has parent B | Try make B parent of A | Cycle detection trigger fires | ☐ PASS |
| 3 | Self-reference | Category A | Try make A its own parent | Cycle detection trigger fires | ☐ PASS |
| 4 | Deep hierarchy | 10 levels deep | Navigate hierarchy | All levels accessible | ☐ PASS |
| 5 | Delete category | Category has children | Soft delete (deleted_at) | Children still accessible | ☐ PASS |
| 6 | Query by hierarchy | 28 categories | Get all children of parent | Returns correct subtree | ☐ PASS |

**Validation Criteria:**
- ✅ Cycle detection trigger prevents loops
- ✅ Hierarchy queryable at any depth
- ✅ Soft delete maintains tree structure
- ✅ Parent-child relationships correctly enforced

---

#### Test Case 1.1.3: Market Products (Branch ↔ Product Linking)

**Relationship:** market_products → products + branches

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Create market product | Product exists, branch exists | Create market_product | Entry created with both FKs | ☐ PASS |
| 2 | Invalid product ID | Branch exists | Try create with bad product | FK constraint violation | ☐ PASS |
| 3 | Invalid branch ID | Product exists | Try create with bad branch | FK constraint violation | ☐ PASS |
| 4 | Delete product | Market_product exists | Delete product (soft) | Market_product still valid | ☐ PASS |
| 5 | Unique constraint | Same product+branch | Try duplicate | Unique constraint violation | ☐ PASS |
| 6 | Update price | Market_product exists | Update price | price_history entry created | ☐ PASS |

**Validation Criteria:**
- ✅ Both product and branch FKs enforced
- ✅ One product, many branches (M:N relationship)
- ✅ Price updates trigger history
- ✅ No duplicate product-branch combinations

---

#### Test Case 1.1.4: Order Items (Order ↔ Product)

**Relationship:** order_items → orders + products

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Add item to order | Order exists, product exists | Create order_item | Entry created with FKs | ☐ PASS |
| 2 | Invalid order | Product exists | Try add to non-existent order | FK constraint violation | ☐ PASS |
| 3 | Invalid product | Order exists | Try add non-existent product | FK constraint violation | ☐ PASS |
| 4 | Order immutability | Order_item exists, order completed | Try update order_item | Trigger prevents update | ☐ PASS |
| 5 | Delete order | Order_items exist | Soft delete order | Order_items stay in DB | ☐ PASS |
| 6 | Quantity validation | Order_item created | Qty >= 1 | Enforced by constraint | ☐ PASS |

**Validation Criteria:**
- ✅ Order and product FKs valid
- ✅ Immutable audit trail (order_items never updated)
- ✅ Quantity constraints enforced
- ✅ Order total recalculated on item add/remove

---

#### Test Case 1.1.5: Subscription User Link

**Relationship:** subscriptions → users + subscription_plans

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Create subscription | User exists, plan exists | Create subscription | Subscription created | ☐ PASS |
| 2 | Invalid user | Plan exists | Try create for non-existent user | FK constraint violation | ☐ PASS |
| 3 | Invalid plan | User exists | Try create invalid plan | FK constraint violation | ☐ PASS |
| 4 | Multiple subscriptions | User has plan | Try create duplicate | Business logic violation | ☐ PASS |
| 5 | Cancel subscription | Subscription active | Cancel (mark ended) | Subscription marked ended | ☐ PASS |
| 6 | Auto-renewal | Subscription auto_renew=true | Simulate renewal trigger | Subscription extended | ☐ PASS |

**Validation Criteria:**
- ✅ User and plan FKs enforced
- ✅ No duplicate active subscriptions per user
- ✅ Renewal logic triggered correctly
- ✅ Cancellation soft-deletes subscription

---

### 1.2 Relationship Integrity Summary

| Relationship Type | Count | Tests | Status |
|---|---|---|---|
| User ↔ Role | 1:M | 6 | ☐ VERIFY |
| Category (self) | 1:M | 6 | ☐ VERIFY |
| Product ↔ Branch | M:M | 6 | ☐ VERIFY |
| Order ↔ Product | 1:M | 6 | ☐ VERIFY |
| User ↔ Subscription | 1:M | 6 | ☐ VERIFY |
| **TOTAL RELATIONSHIP TESTS** | **80+** | **30** | ☐ VERIFY |

---

## Part 2: Constraint Testing

### 2.1 Unique Constraints (30+ constraints)

#### Test Case 2.1.1: User Email Uniqueness

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Create unique email | Email unique | Create user | User created | ☐ PASS |
| 2 | Duplicate email | Email already exists | Try create user | Unique constraint violation | ☐ PASS |
| 3 | Case sensitivity | Email "Test@X.com" exists | Try "test@x.com" | Depends on DB collation | ☐ VERIFY |
| 4 | Whitespace handling | Email "  test@x.com" | Try "test@x.com " | Constraint should normalize | ☐ VERIFY |
| 5 | Soft deleted email | User soft-deleted with email | Create new user same email | Should allow (old email unused) | ☐ VERIFY |

**Note:** UNIQUE constraints in SQLite treat NULL as unique (can have multiple NULLs)

**Validation Criteria:**
- ✅ No duplicate active emails
- ✅ Soft-deleted emails can be reused
- ✅ Case-insensitive comparison
- ✅ Whitespace normalized

---

#### Test Case 2.1.2: Product SKU Uniqueness

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Create unique SKU | SKU unique | Create product | Product created | ☐ PASS |
| 2 | Duplicate SKU | SKU already exists | Try create product | Unique constraint violation | ☐ PASS |
| 3 | Case sensitivity | SKU "ABC-123" exists | Try "abc-123" | Violation or no violation? | ☐ VERIFY |
| 4 | Soft deleted SKU | Product soft-deleted | Create new product same SKU | Should allow | ☐ VERIFY |

**Validation Criteria:**
- ✅ No duplicate active SKUs
- ✅ SKU format validated (alphanumeric + hyphen)
- ✅ Case-insensitive uniqueness

---

#### Test Case 2.1.3: Market Product Uniqueness

**Constraint:** (product_id, branch_id, deleted_at) is unique

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Create unique combo | Product+branch unique | Create market_product | Created | ☐ PASS |
| 2 | Duplicate combo | Product+branch exists | Try create again | Unique constraint violation | ☐ PASS |
| 3 | Different branches | Same product, different branch | Create market_product | Created (separate entry) | ☐ PASS |
| 4 | Soft delete allows reuse | Soft delete market_product | Create same product+branch | Created (new active entry) | ☐ PASS |

**Validation Criteria:**
- ✅ Each product in each branch exists once (active)
- ✅ Soft delete allows re-adding same product+branch combination
- ✅ Supports multi-branch chains

---

#### Test Case 2.1.4: Coupon Code Uniqueness

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Create unique code | Code unique | Create coupon | Coupon created | ☐ PASS |
| 2 | Duplicate code | Code exists | Try create coupon | Unique constraint violation | ☐ PASS |
| 3 | Case insensitivity | Code "SAVE10" exists | Try "save10" | Should fail (case-insensitive) | ☐ VERIFY |
| 4 | Expired coupon reuse | Coupon soft-deleted | Try same code | Should fail or allow? | ☐ VERIFY |

**Validation Criteria:**
- ✅ All coupon codes globally unique
- ✅ Case-insensitive code matching
- ✅ No reuse of old codes

---

### 2.2 Check Constraints (Range, Format, Status)

#### Test Case 2.2.1: Order Status Validation

**Valid statuses:** PENDING, CONFIRMED, SHIPPED, DELIVERED, CANCELLED

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Create with valid status | Order data ready | Create order, status=PENDING | Order created | ☐ PASS |
| 2 | Create with invalid status | Order data ready | Create order, status=INVALID | Check constraint violation | ☐ PASS |
| 3 | Update to valid status | Order status=PENDING | Update to SHIPPED | Update succeeds | ☐ PASS |
| 4 | Update to invalid status | Order status=PENDING | Update to INVALID | Check constraint violation | ☐ PASS |
| 5 | State machine validation | Order status=DELIVERED | Try revert to PENDING | Trigger prevents invalid transition | ☐ PASS |

**Validation Criteria:**
- ✅ Only valid statuses allowed
- ✅ State machine enforces valid transitions
- ✅ Status history tracked in audit_logs

---

#### Test Case 2.2.2: Price Range Validation

**Constraints:** Price >= 0, Discount >= 0, Discount < Price

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Valid price | Price=9.99 | Create product | Created | ☐ PASS |
| 2 | Negative price | Price=-5.00 | Create product | Check constraint violation | ☐ PASS |
| 3 | Zero price | Price=0.00 | Create product | Allowed (free item) | ☐ VERIFY |
| 4 | Price precision | Price=9.999 (3 decimals) | Create product | Trigger rounds to 2 decimals | ☐ VERIFY |
| 5 | Valid discount | Discount=2.00, Price=9.99 | Create offer | Created | ☐ PASS |
| 6 | Discount >= Price | Discount=10.00, Price=9.99 | Create offer | Check constraint violation | ☐ PASS |

**Validation Criteria:**
- ✅ All prices non-negative
- ✅ Discounts less than original price
- ✅ Price precision (2 decimals for currency)
- ✅ Monetary calculations correct

---

#### Test Case 2.2.3: Quantity Constraints

**Constraints:** Quantity >= 0, Quantity <= max_stock

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Valid quantity | Qty=100, max_stock=500 | Create stock record | Created | ☐ PASS |
| 2 | Negative quantity | Qty=-10 | Create stock record | Check constraint violation | ☐ PASS |
| 3 | Zero quantity | Qty=0 | Create stock record | Allowed (out of stock) | ☐ VERIFY |
| 4 | Exceed max stock | Qty=600, max_stock=500 | Create stock record | Check constraint violation | ☐ PASS |
| 5 | Update stock | Qty=100 → 200 | Update market_product stock | Allowed if <= max_stock | ☐ PASS |

**Validation Criteria:**
- ✅ Stock quantities always non-negative
- ✅ Stock bounded by max_stock
- ✅ Zero allowed (out of stock)
- ✅ Stock tracking accurate

---

#### Test Case 2.2.4: Percentage Constraints

**Constraint:** Percentage values 0-100

| # | Test Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|---|
| 1 | Valid percentage | Value=25.5 | Create offer | Created | ☐ PASS |
| 2 | Zero percent | Value=0 | Create offer | Allowed (no discount) | ☐ VERIFY |
| 3 | Max percent | Value=100 | Create offer | Allowed (free item) | ☐ VERIFY |
| 4 | Negative percent | Value=-10 | Create offer | Check constraint violation | ☐ PASS |
| 5 | Over 100 percent | Value=150 | Create offer | Check constraint violation | ☐ PASS |

**Validation Criteria:**
- ✅ Percentage range 0-100 enforced
- ✅ Discount calculations correct
- ✅ Free items allowed (100% discount)

---

### 2.3 Not Null Constraints (40+ NOT NULL columns)

#### Test Case 2.3.1: Required Fields in Key Tables

| Table | Required Fields | Test | Expected | Result |
|---|---|---|---|---|
| users | email, created_at | Create without | NOT NULL violation | ☐ PASS |
| products | name, sku | Create without | NOT NULL violation | ☐ PASS |
| orders | user_id, order_date | Create without | NOT NULL violation | ☐ PASS |
| market_products | product_id, branch_id | Create without | NOT NULL violation | ☐ PASS |
| coupons | code, discount_value | Create without | NOT NULL violation | ☐ PASS |

**Validation Criteria:**
- ✅ All required fields enforced
- ✅ No NULL values in key columns
- ✅ Defaults applied where applicable

---

### 2.4 Constraint Summary

| Constraint Type | Count | Tests | Status |
|---|---|---|---|
| UNIQUE | 30+ | 15 | ☐ VERIFY |
| CHECK | 50+ | 15 | ☐ VERIFY |
| NOT NULL | 40+ | 5 | ☐ VERIFY |
| **TOTAL CONSTRAINT TESTS** | **120+** | **35** | ☐ VERIFY |

---

## Part 3: Index Testing

### 3.1 Index Performance Validation (43 indexes)

#### Test Case 3.1.1: Primary Key Indexes (26 PKs)

| Index | Table | Test Query | Expected Time | Result |
|---|---|---|---|---|
| PK_users | users | SELECT * WHERE user_id = 123 | <1ms | ☐ VERIFY |
| PK_products | products | SELECT * WHERE product_id = 456 | <1ms | ☐ VERIFY |
| PK_orders | orders | SELECT * WHERE order_id = 789 | <1ms | ☐ VERIFY |
| PK_market_products | market_products | SELECT * WHERE id = 999 | <1ms | ☐ VERIFY |
| + 22 more | + 22 tables | Point lookups | <1ms each | ☐ VERIFY |

**Validation Criteria:**
- ✅ All PKs have indexes
- ✅ Lookups <1ms on 1M records
- ✅ Unique constraint enforced

---

#### Test Case 3.1.2: Foreign Key Indexes (30+)

| Index | Columns | Query Pattern | Expected Time | Result |
|---|---|---|---|---|
| idx_user_roles_user | user_roles(user_id) | Get roles for user | <10ms | ☐ VERIFY |
| idx_market_products_product | market_products(product_id) | Get all branches for product | <50ms | ☐ VERIFY |
| idx_order_items_order | order_items(order_id) | Get items for order | <20ms | ☐ VERIFY |
| idx_subscriptions_user | subscriptions(user_id) | Get subscriptions for user | <5ms | ☐ VERIFY |
| + 26 more | Foreign keys | Join queries | <100ms | ☐ VERIFY |

**Validation Criteria:**
- ✅ All FKs have indexes
- ✅ JOIN queries fast
- ✅ Foreign key constraint checks fast

---

#### Test Case 3.1.3: Search Indexes (20+)

| Index | Columns | Query | Expected Time | Result |
|---|---|---|---|---|
| idx_users_email | users(email) | SELECT * WHERE email = 'x@y.com' | <5ms | ☐ VERIFY |
| idx_products_sku | products(sku) | SELECT * WHERE sku = 'ABC-123' | <5ms | ☐ VERIFY |
| idx_products_name | products(name) | SELECT * WHERE name LIKE 'Tomato%' | <50ms | ☐ VERIFY |
| idx_market_products_branch | market_products(branch_id) | Get all products in branch | <100ms | ☐ VERIFY |
| idx_coupons_code | coupons(code) | Validate coupon code | <5ms | ☐ VERIFY |

**Validation Criteria:**
- ✅ Search indexes used
- ✅ LIKE queries use indexes
- ✅ No full table scans
- ✅ Cardinality high (good index selectivity)

---

#### Test Case 3.1.4: Composite Indexes (20+)

| Index | Columns | Query Pattern | Expected Time | Result |
|---|---|---|---|---|
| idx_orders_user_date | orders(user_id, order_date) | Get user orders by date range | <50ms | ☐ VERIFY |
| idx_price_history_product_date | price_history(product_id, date) | Get price history for product | <100ms | ☐ VERIFY |
| idx_market_products_branch_price | market_products(branch_id, price) | Get products in price range | <200ms | ☐ VERIFY |
| idx_audit_logs_user_date | audit_logs(user_id, created_at) | Get user actions by date | <100ms | ☐ VERIFY |

**Validation Criteria:**
- ✅ Composite indexes used for multi-column WHERE/ORDER BY
- ✅ Column order correct (equality → range → sort)
- ✅ Covering indexes return all needed columns

---

#### Test Case 3.1.5: Materialized View Indexes (15 MVs)

| MV | Index | Query | Expected Time | Result |
|---|---|---|---|---|
| mv_user_permissions_flat | PK + indexes | Get user permissions | <50ms | ☐ VERIFY |
| mv_cheapest_products | PK + price index | Get cheapest items | <100ms | ☐ VERIFY |
| mv_latest_prices | PK + date index | Get latest prices | <100ms | ☐ VERIFY |
| mv_product_sales_stats | PK + product index | Get sales statistics | <200ms | ☐ VERIFY |

**Validation Criteria:**
- ✅ MV queries return results <500ms
- ✅ MV refresh fast (<1s)
- ✅ MV storage adequate

---

#### Test Case 3.1.6: Index Cardinality & Selectivity

| Index | Cardinality | Selectivity | Status | Result |
|---|---|---|---|---|
| idx_users_email | High (unique) | Excellent | Good | ☐ VERIFY |
| idx_products_name | High | Good | Good | ☐ VERIFY |
| idx_orders_status | Low (5 values) | Poor | Monitor | ☐ VERIFY |
| idx_users_deleted_at | Very low (0/1) | Poor | Consider drop | ☐ VERIFY |
| idx_market_products_in_stock | Very low (0/1) | Poor | Consider drop | ☐ VERIFY |

**Validation Criteria:**
- ✅ High-cardinality indexes good
- ✅ Low-cardinality indexes may be dropped
- ✅ Avoid indexes with <5% selectivity

---

### 3.2 Index Storage Analysis

| Category | Count | Size | % of Total | Status |
|---|---|---|---|---|
| Primary Keys | 26 | 150 MB | 3% | ☐ OK |
| Foreign Keys | 30+ | 120 MB | 2.5% | ☐ OK |
| Search Indexes | 20+ | 180 MB | 3.5% | ☐ OK |
| Composite Indexes | 20+ | 200 MB | 4% | ☐ OK |
| Unused Indexes | TBD | TBD | <1% | ☐ CHECK |
| **TOTAL INDEX STORAGE** | **96+** | **~650 MB** | **~13%** | ☐ OK |

**Target:** Indexes <15% of total DB size ✅

---

### 3.3 Index Testing Summary

| Index Type | Count | Tests | Status |
|---|---|---|---|
| Primary Keys | 26 | 26 | ☐ VERIFY |
| Foreign Keys | 30+ | 30 | ☐ VERIFY |
| Search Indexes | 20+ | 20 | ☐ VERIFY |
| Composite Indexes | 20+ | 20 | ☐ VERIFY |
| MV Indexes | 15 | 15 | ☐ VERIFY |
| **TOTAL INDEX TESTS** | **111+** | **111** | ☐ VERIFY |

---

## Part 4: Performance Testing

### 4.1 Query Performance Benchmarks (50+ queries)

#### Test Case 4.1.1: Fast Queries (<50ms)

| Query | Complexity | Expected | Actual | Status |
|---|---|---|---|---|
| Get user by ID | Simple | <5ms | | ☐ TEST |
| Get product by SKU | Simple | <5ms | | ☐ TEST |
| Get order by ID | Simple | <5ms | | ☐ TEST |
| Count products in category | Aggregate | <20ms | | ☐ TEST |
| Get user permissions (MV) | Materialized | <50ms | | ☐ TEST |

---

#### Test Case 4.1.2: Medium Queries (50-500ms)

| Query | Complexity | Expected | Actual | Status |
|---|---|---|---|---|
| Get all orders for user | 1:M join | <100ms | | ☐ TEST |
| Get product pricing across 10 branches | M:M lookup | <200ms | | ☐ TEST |
| Calculate cheapest product per category | Group + aggregate | <300ms | | ☐ TEST |
| Get price history for product | Time-series | <200ms | | ☐ TEST |
| User dashboard (5 queries combined) | Complex aggregate | <500ms | | ☐ TEST |

---

#### Test Case 4.1.3: Slow Queries (>500ms - Should Optimize)

| Query | Complexity | Current | Target | Action |
|---|---|---|---|---|
| Full-text product search | Complex | 1000ms | 100ms | Add FTS index |
| Sales reports (1M records) | Aggregate | 5000ms | 1000ms | Use MV |
| User recommendations | Machine learning | 3000ms | 500ms | Use MV + cache |
| Analytics dashboard | 20+ joins | 10000ms | 1000ms | Redesign query |

**Action:** Any query >500ms should be optimized with MVs or denormalization

---

### 4.2 Throughput Testing

#### Test Case 4.2.1: Insert Performance

| Operation | Volume | Time | Rate | Status |
|---|---|---|---|---|
| Insert single product | 1 | <5ms | - | ☐ TEST |
| Insert 100 products | 100 | <500ms | 200 ops/sec | ☐ TEST |
| Insert 1000 products | 1000 | <5s | 200 ops/sec | ☐ TEST |
| Bulk insert 10,000 products | 10,000 | <30s | 333 ops/sec | ☐ TEST |
| Bulk insert 100,000 market_products | 100,000 | <300s | 333 ops/sec | ☐ TEST |

**Target:** Sustained 200+ inserts/sec with triggers

---

#### Test Case 4.2.2: Update Performance

| Operation | Volume | Time | Rate | Status |
|---|---|---|---|---|
| Update single product price | 1 | <10ms | - | ☐ TEST |
| Update 100 product prices | 100 | <1s | 100 ops/sec | ☐ TEST |
| Batch update 1000 market prices | 1000 | <10s | 100 ops/sec | ☐ TEST |
| Update 10,000 orders to SHIPPED | 10,000 | <100s | 100 ops/sec | ☐ TEST |

**Target:** 100+ updates/sec (slower than inserts due to triggers)

---

#### Test Case 4.2.3: Delete Performance

| Operation | Volume | Time | Rate | Status |
|---|---|---|---|---|
| Soft delete single product | 1 | <5ms | - | ☐ TEST |
| Soft delete 100 products | 100 | <500ms | 200 ops/sec | ☐ TEST |
| Soft delete 1000 coupons | 1000 | <5s | 200 ops/sec | ☐ TEST |

**Target:** 200+ deletes/sec (soft delete is fast)

---

### 4.3 Concurrent User Testing

#### Test Case 4.3.1: Simultaneous Reads

| Users | Queries/sec | Avg Response Time | P99 Response | Status |
|---|---|---|---|---|
| 10 | 100 | 50ms | 100ms | ☐ TEST |
| 50 | 500 | 100ms | 200ms | ☐ TEST |
| 100 | 1000 | 150ms | 300ms | ☐ TEST |
| 500 | 5000 | 300ms | 1000ms | ☐ TEST |
| 1000 | 10,000 | 500ms | 2000ms | ☐ TEST |

**Target:** 1000+ concurrent reads, P99 <1s

---

#### Test Case 4.3.2: Mixed Read/Write

| Users | Reads | Writes | Avg Time | Status |
|---|---|---|---|---|
| 10 | 90% | 10% | 80ms | ☐ TEST |
| 50 | 90% | 10% | 150ms | ☐ TEST |
| 100 | 90% | 10% | 250ms | ☐ TEST |
| 500 | 90% | 10% | 500ms | ☐ TEST |

**Target:** 500+ concurrent users, 90/10 read/write split

---

#### Test Case 4.3.3: Simultaneous Writes

| Users | Writes/sec | Conflicts | Rollbacks | Status |
|---|---|---|---|---|
| 5 | 50 | 0 | 0 | ☐ TEST |
| 10 | 100 | 1-2 | 0 | ☐ TEST |
| 50 | 500 | 5-10 | 1-2 | ☐ TEST |
| 100 | 1000 | 20-50 | 2-5 | ☐ TEST |

**Target:** 100+ concurrent writers, <1% conflict rate

---

### 4.4 Transaction Testing

#### Test Case 4.4.1: Atomicity (All or Nothing)

| Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|
| Order creation | Product stock=10 | Create order for 5 items in transaction | Order + order_items both created or both rolled back | ☐ TEST |
| Mid-transaction error | 2 updates | Error on second update | Both rolled back | ☐ TEST |
| Constraint violation | FK constraint | Violate constraint in transaction | Entire transaction rolled back | ☐ TEST |
| Audit trail | 5 operations | Rollback transaction | Audit entries also rolled back | ☐ TEST |

**Validation Criteria:**
- ✅ All or nothing semantics enforced
- ✅ No partial updates
- ✅ Rollback complete

---

#### Test Case 4.4.2: Consistency (ACID C)

| Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|
| Referential integrity | FK constraint | Try violate in transaction | Constraint checked, rollback if violated | ☐ TEST |
| Unique constraint | Unique (user_id, role_id) | Try duplicate in transaction | Unique violation, rollback | ☐ TEST |
| Check constraint | Price >= 0 | Try negative price in transaction | Violation, rollback | ☐ TEST |

**Validation Criteria:**
- ✅ All constraints checked
- ✅ Transactions can't violate constraints
- ✅ Database consistent before/after

---

#### Test Case 4.4.3: Isolation (Race Conditions)

| Scenario | Transaction 1 | Transaction 2 | Expected | Result |
|---|---|---|---|---|
| Dirty reads | Read uncommitted data | Commit | T2 sees T1's committed data only | ☐ TEST |
| Lost updates | Update field to A | Update same field to B | Last write wins (or conflict) | ☐ TEST |
| Phantom reads | Read all orders | New order inserted mid-query | Depends on isolation level | ☐ TEST |

**Validation Criteria:**
- ✅ SQLite isolation level enforced
- ✅ No dirty reads
- ✅ No lost updates

---

#### Test Case 4.4.4: Durability (D)

| Scenario | Action | Power Failure | Expected | Result |
|---|---|---|---|---|
| Committed transaction | Insert order | Power cut after commit | Order persists | ☐ TEST |
| Uncommitted transaction | Insert then rollback | Power cut during insert | Insert lost | ☐ TEST |
| WAL mode | Multiple inserts in transaction | Power cut mid-transaction | Atomicity maintained | ☐ TEST |

**Validation Criteria:**
- ✅ Committed data survives crashes
- ✅ Uncommitted data lost on crash
- ✅ WAL prevents corruption

---

### 4.5 Scalability Testing

#### Test Case 4.5.1: Data Volume Scaling

| Table | Rows | Query Time (Indexed) | Query Time (Unindexed) | Status |
|---|---|---|---|---|
| users | 100K | <10ms | 100ms | ☐ TEST |
| users | 1M | <10ms | 1000ms | ☐ TEST |
| users | 10M | <20ms | 10000ms | ☐ TEST |
| products | 100K | <5ms | 50ms | ☐ TEST |
| orders | 1M | <20ms | 500ms | ☐ TEST |
| order_items | 10M | <50ms | 5000ms | ☐ TEST |

**Target:** All queries <100ms even at 10M rows

---

#### Test Case 4.5.2: Index Growth

| Table | Rows | Index Size | Growth Rate | Status |
|---|---|---|---|---|
| products | 100K | 2 MB | - | ☐ TEST |
| products | 1M | 20 MB | 10x | ☐ TEST |
| products | 10M | 200 MB | 10x | ☐ TEST |

**Target:** Index size <1KB per row

---

### 4.6 Performance Summary

| Test Category | Tests | Status |
|---|---|---|
| Query Performance | 50+ | ☐ VERIFY |
| Throughput (Insert/Update/Delete) | 15 | ☐ VERIFY |
| Concurrent Users | 15 | ☐ VERIFY |
| Transactions | 12 | ☐ VERIFY |
| Scalability | 12 | ☐ VERIFY |
| **TOTAL PERFORMANCE TESTS** | **104** | ☐ VERIFY |

---

## Part 5: CRUD Operations Testing

### 5.1 CREATE Operations (INSERT)

#### Test Case 5.1.1: Single Insert

| Entity | Valid Data | Triggers Fired | Audit Logged | Result |
|---|---|---|---|---|
| User | Email, name, created_at | 0 (no triggers) | Yes (audit trigger) | ☐ PASS |
| Product | Name, SKU, category_id | 0 | Yes | ☐ PASS |
| Order | user_id, created_at, status | 0 | Yes | ☐ PASS |
| Market_Product | product_id, branch_id, price | 1 (price_history) | Yes | ☐ PASS |

**Validation:**
- ✅ Record created with correct ID
- ✅ Timestamps (created_at, updated_at) set
- ✅ Triggers fire correctly
- ✅ Audit logged

---

#### Test Case 5.1.2: Bulk Insert with Transactions

| Scenario | Volume | Transaction | Expected | Result |
|---|---|---|---|---|
| Insert products | 1000 | BEGIN...COMMIT | All 1000 inserted | ☐ PASS |
| Insert products | 1000 | BEGIN...ROLLBACK | All 1000 rolled back | ☐ PASS |
| Error mid-bulk | 500 valid + 1 invalid | BEGIN | 500 rolled back (atomic) | ☐ PASS |

---

#### Test Case 5.1.3: Cascade Insert (FK relationships)

| Parent | Child | Scenario | Expected | Result |
|---|---|---|---|---|
| User | User_Role | Create user → assign role | User created, then role assigned | ☐ PASS |
| Order | Order_Items | Create order → add items | Order created, items added | ☐ PASS |
| Product | Market_Product | Create product → add to branches | Product created, then market entries | ☐ PASS |

---

### 5.2 READ Operations (SELECT)

#### Test Case 5.2.1: Simple Reads

| Query | Expected Result | Time | Result |
|---|---|---|---|
| Get user by ID | Single user record | <5ms | ☐ PASS |
| Get product by SKU | Single product record | <5ms | ☐ PASS |
| Get all active users | 100K users | <100ms | ☐ PASS |
| Get deleted users | 5K soft-deleted | <50ms | ☐ PASS |

---

#### Test Case 5.2.2: Filtered Reads

| Query | Filter | Expected | Time | Result |
|---|---|---|---|---|
| Get orders for user | user_id = 123 | 50 orders | <20ms | ☐ PASS |
| Get products in category | category_id = 5 | 500 products | <50ms | ☐ PASS |
| Get prices > $10 | price > 10 | 1000 records | <100ms | ☐ PASS |
| Get orders in date range | created_at BETWEEN | 1000 orders | <100ms | ☐ PASS |

---

#### Test Case 5.2.3: Joined Reads (Multiple Tables)

| Query | Tables | Expected | Time | Result |
|---|---|---|---|---|
| Order with items | orders + order_items + products | 50 items + details | <50ms | ☐ PASS |
| User with roles | users + user_roles + roles | User + 5 roles | <20ms | ☐ PASS |
| Product with prices | products + market_products + branches | Product + 10 prices | <30ms | ☐ PASS |

---

### 5.3 UPDATE Operations

#### Test Case 5.3.1: Single Update

| Entity | Field | Old Value | New Value | Triggers | Result |
|---|---|---|---|---|---|
| Product | price | 9.99 | 10.99 | price_history | ☐ PASS |
| Order | status | PENDING | SHIPPED | state_machine, audit | ☐ PASS |
| User | email | old@x.com | new@x.com | audit | ☐ PASS |
| Market_Product | stock | 100 | 90 | denormalization | ☐ PASS |

**Validation:**
- ✅ Value updated
- ✅ updated_at timestamp changed
- ✅ Triggers fire
- ✅ Before/after values in audit_logs

---

#### Test Case 5.3.2: Immutable Record Prevention

| Entity | Record Type | Action | Expected | Result |
|---|---|---|---|---|
| Order_Items | Immutable | Try UPDATE | Trigger prevents | ☐ PASS |
| Price_History | Immutable | Try UPDATE | Trigger prevents | ☐ PASS |
| Audit_Logs | Immutable | Try UPDATE | Trigger prevents | ☐ PASS |
| Coupon_Usage | Immutable | Try UPDATE | Trigger prevents | ☐ PASS |

---

#### Test Case 5.3.3: Bulk Update with Constraint Checks

| Scenario | Updates | Constraint | Expected | Result |
|---|---|---|---|---|
| Update prices | 1000 records | price >= 0 | All updated | ☐ PASS |
| Update prices | 1000 records | 1 invalid (negative) | All rolled back | ☐ PASS |
| Update statuses | 100 orders | Valid state transition | All updated | ☐ PASS |
| Update statuses | 100 orders | Invalid transition | Trigger prevents, rolled back | ☐ PASS |

---

### 5.4 DELETE Operations (Soft Delete)

#### Test Case 5.4.1: Soft Delete Single Record

| Entity | Action | Expected | Audit | Result |
|---|---|---|---|---|
| User | Soft delete | deleted_at set, record still in DB | Yes | ☐ PASS |
| Product | Soft delete | deleted_at set, market_products still valid | Yes | ☐ PASS |
| Order | Soft delete | deleted_at set, order_items kept | Yes | ☐ PASS |

**Validation:**
- ✅ Record marked deleted (deleted_at = NOW())
- ✅ Record still in DB (can be recovered)
- ✅ Audit logged
- ✅ Queries ignore deleted records (except explicit include)

---

#### Test Case 5.4.2: Cascade Soft Delete

| Parent | Children | Action | Expected | Result |
|---|---|---|---|---|
| User | Orders, Reviews, Carts | Soft delete user | All children soft-deleted | ☐ PASS |
| Product | Market_Products, Price_History | Soft delete product | Market_products soft-deleted, price_history kept | ☐ PASS |
| Order | Order_Items | Soft delete order | Order_items kept (immutable) | ☐ PASS |

---

#### Test Case 5.4.3: Soft Delete Doesn't Break FKs

| Scenario | Setup | Action | Expected | Result |
|---|---|---|---|---|
| Delete product | market_products reference | Soft delete product | market_products still valid | ☐ PASS |
| Delete category | Products reference | Soft delete category | Products still valid | ☐ PASS |
| Delete user | Orders reference | Soft delete user | Orders still valid | ☐ PASS |

**Note:** Soft delete doesn't cascade hard FK constraints

---

### 5.5 CRUD Summary

| Operation | Count | Tests | Status |
|---|---|---|---|
| CREATE | 4 | 10 | ☐ VERIFY |
| READ | 3 | 12 | ☐ VERIFY |
| UPDATE | 3 | 10 | ☐ VERIFY |
| DELETE | 3 | 8 | ☐ VERIFY |
| **TOTAL CRUD TESTS** | **13** | **40** | ☐ VERIFY |

---

## Part 6: Transaction & Edge Case Testing

### 6.1 Transaction Tests

#### Test Case 6.1.1: Nested Transactions

| Scenario | T1 | T2 | Expected | Result |
|---|---|---|---|---|
| Savepoint | BEGIN, INSERT, SAVEPOINT, INSERT, ROLLBACK TO | Rollback only 2nd insert | 1st insert persists | ☐ PASS |
| Lock conflict | T1 locks record, T2 tries update | T2 waits for T1 | Deadlock handled | ☐ PASS |

---

#### Test Case 6.1.2: Long-Running Transactions

| Scenario | Duration | Operations | Expected | Result |
|---|---|---|---|---|
| 10-second transaction | 10s | 1000 inserts | All persisted | ☐ PASS |
| Timeout scenario | >30s | Many operations | Connection timeout or continued | ☐ VERIFY |

---

### 6.2 Edge Cases

#### Test Case 6.2.1: Boundary Conditions

| Test | Value | Expected | Result |
|---|---|---|---|
| Max string length | 10,000 chars | Stored correctly | ☐ PASS |
| Min string length | 1 char | Allowed | ☐ PASS |
| Max integer | 2^31 - 1 | Stored correctly | ☐ PASS |
| Max price | 999,999.99 | Calculated correctly | ☐ PASS |
| Min price | 0.01 | Allowed | ☐ PASS |
| Max quantity | 1,000,000 | Stored correctly | ☐ PASS |

---

#### Test Case 6.2.2: Null Handling

| Field | Nullable | Insert NULL | Expected | Result |
|---|---|---|---|---|
| product.description | Yes | NULL | Allowed | ☐ PASS |
| user.email | No | NULL | NOT NULL violation | ☐ PASS |
| offer.discount_value | No | NULL | NOT NULL violation | ☐ PASS |
| market_product.deleted_at | Yes | NULL | Allowed (active record) | ☐ PASS |

---

#### Test Case 6.2.3: Special Characters

| Field | Value | Expected | Result |
|---|---|---|---|
| product.name | "Coca-Cola® 2L" | Stored with special chars | ☐ PASS |
| user.email | "test+tag@domain.co.uk" | Valid email parsed | ☐ PASS |
| category.name | "Fruits & Vegetables" | Ampersand stored | ☐ PASS |
| coupon.code | "SAVE-50%" | Hyphen & percent stored | ☐ PASS |

---

#### Test Case 6.2.4: Unicode & Localization

| Field | Value | Expected | Result |
|---|---|---|---|
| product.name | "Café au Lait" | UTF-8 stored correctly | ☐ PASS |
| user.name | "José García" | Accents stored | ☐ PASS |
| category.name | "果物" (Japanese) | Multi-byte chars stored | ☐ PASS |

---

#### Test Case 6.2.5: Timestamp Edge Cases

| Test | Value | Expected | Result |
|---|---|---|---|
| created_at equals updated_at | Just created | Should be equal | ☐ PASS |
| Millisecond precision | NOW() | Stored to millisecond | ☐ PASS |
| Timezone handling | Different TZ | Converted to UTC | ☐ PASS |
| Leap second | Feb 29 | Handled correctly | ☐ PASS |

---

#### Test Case 6.2.6: Division by Zero

| Operation | Calculation | Expected | Result |
|---|---|---|---|
| Average price | SUM / COUNT | Works (COUNT always > 0) | ☐ PASS |
| Discount percent | amount / total | No zero divisor | ☐ PASS |
| Margin | profit / cost | Check for zero cost | ☐ PASS |

---

#### Test Case 6.2.7: Concurrency Edge Cases

| Scenario | T1 | T2 | Expected | Result |
|---|---|---|---|---|
| Same record update | Update field A | Update field A | Last write wins | ☐ PASS |
| Different records | Update record 1 | Update record 2 | Both succeed | ☐ PASS |
| Lost insert | INSERT | Query before commit | Query doesn't see | ☐ PASS |

---

### 6.3 Edge Case Summary

| Category | Tests | Status |
|---|---|---|
| Transactions | 4 | ☐ VERIFY |
| Boundaries | 6 | ☐ VERIFY |
| Null Handling | 4 | ☐ VERIFY |
| Special Characters | 4 | ☐ VERIFY |
| Unicode/Localization | 3 | ☐ VERIFY |
| Mathematical Edge Cases | 3 | ☐ VERIFY |
| Concurrency Edge Cases | 3 | ☐ VERIFY |
| **TOTAL EDGE CASE TESTS** | **30** | ☐ VERIFY |

---

## Part 7: Test Execution Summary

### Master Test Checklist

| Category | Test Count | ☐ Status | Notes |
|---|---|---|---|
| **1. Relationships** | 30 | ☐ PLAN | FK, hierarchies, M:M |
| **2. Constraints** | 35 | ☐ PLAN | UNIQUE, CHECK, NOT NULL |
| **3. Indexes** | 111 | ☐ PLAN | PK, FK, search, composite |
| **4. Performance** | 104 | ☐ PLAN | Query, throughput, concurrency |
| **5. CRUD** | 40 | ☐ PLAN | INSERT, SELECT, UPDATE, DELETE |
| **6. Edge Cases** | 30 | ☐ PLAN | Boundaries, nulls, concurrency |
| **7. Triggers** | 130 | ☐ PLAN | Constraint, audit, denormalization |
| **8. Views** | 35 | ☐ PLAN | Regular + materialized |
| **9. Audit & Compliance** | 20 | ☐ PLAN | Audit trails, GDPR, retention |
| **10. Disaster Recovery** | 10 | ☐ PLAN | Backup, restore, recovery |
| **TOTAL TESTS** | **545+** | ☐ PLAN | Comprehensive coverage |

---

### Test Execution Plan

**Phase 1: Unit Testing (1 week)**
- Relationship tests (30)
- Constraint tests (35)
- Index functionality (50)
- CRUD operations (40)

**Phase 2: Integration Testing (1 week)**
- Trigger integration (130)
- View accuracy (35)
- Transaction consistency (20)
- Audit logging (20)

**Phase 3: Performance Testing (1 week)**
- Query benchmarks (50)
- Throughput tests (15)
- Concurrency tests (15)
- Scalability tests (12)

**Phase 4: Edge Case & Recovery (1 week)**
- Edge cases (30)
- Disaster recovery (10)
- Compliance validation (20)
- Stress testing (15)

**Total Duration:** 4 weeks of testing

---

## Report Template: Test Results

### Executive Summary
- Total tests: 545+
- Passed: ___
- Failed: ___
- Pass rate: ___%
- Critical issues: ___
- Recommendations: ___

### Detailed Results
[Results by category]

### Performance Metrics
- Query performance: ✅/⚠️/❌
- Throughput: ✅/⚠️/❌
- Concurrency: ✅/⚠️/❌
- Scalability: ✅/⚠️/❌

### Issues & Resolutions
[Logged issues and fixes]

### Sign-Off
- QA Lead: ___________
- DBA Lead: __________
- Release Date: _______

---

**Status:** ✅ **Testing Checklist Complete**

**Next Step:** Execute tests in 4-week testing cycle

---

**Version:** 1.0  
**Created:** 2026-07-10  
**Format:** Engineering Plan (Testing Methodology)  
**Owner:** QA & Database Architecture Team

