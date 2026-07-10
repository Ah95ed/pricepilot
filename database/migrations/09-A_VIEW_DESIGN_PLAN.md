# Part 09-A: Database Views Design Plan

**Document Version:** 1.0  
**Created:** 2026-07-10  
**Scope:** Complete view design for all 26 PricePilot tables  
**Format:** Engineering Plan (No SQL code)

---

## Executive Summary

This document provides a comprehensive design plan for 35+ database views across all PricePilot modules. Each view:

- ✅ Serves specific business use cases
- ✅ Combines data from multiple tables
- ✅ Encapsulates business logic
- ✅ Improves query performance through denormalization
- ✅ Provides consistent data access layer

---

## View Classification Framework

### Four View Types

| Type | Purpose | Update Pattern | Performance |
|------|---------|----------------|-------------|
| **Real-Time Views** | Current data (derived) | Instant (based on tables) | O(n) join |
| **Reporting Views** | Historical aggregations | Computed on-read | O(n) group by |
| **Audit Views** | Compliance/tracking | Instant (immutable) | O(log n) with index |
| **Performance Views** | Frequently-accessed data | Cached/materialized | O(1) lookup |

---

## Module 1: User & Authentication Views

### View 1.1: `vw_active_users`

**Purpose:** List all active, verified users for authentication and user management  
**Business Logic:**
- Filter: is_active = 1 AND is_verified = 1
- Order: last_login_at DESC (most recent first)
- Exclude: deleted_at IS NOT NULL

**Columns:**
- user_id (PK from users.id)
- email
- phone
- first_name
- last_name
- is_verified
- last_login_at
- created_at

**Business Use Cases:**
1. Dashboard: Count active users
2. Support: Search users by email/phone
3. Marketing: User growth analytics
4. CRM: User segmentation

**Performance Notes:**
- Expected rows: ~900K out of 1M total (90% penetration)
- Can benefit from index: idx_users_is_active, idx_users_is_verified
- Output: Likely 100-500MB aggregated result
- Recommendation: **Consider materialization** for dashboard (query <100ms)

---

### View 1.2: `vw_user_roles_summary`

**Purpose:** Show each user's roles with permission details  
**Business Logic:**
- JOIN users → user_roles → roles
- Aggregate: Group roles per user
- Include: role name, permissions count

**Columns:**
- user_id
- email
- role_id
- role_name
- is_active (from role)
- permission_count
- created_at

**Business Use Cases:**
1. RBAC Dashboard: Show user permissions
2. Admin: Manage user roles
3. Audit: Track role assignments
4. Access Control: Verify permissions

**Performance Notes:**
- Expected rows: ~2M (1M users × avg 2 roles)
- Complex JOIN: users (1M) → user_roles (2M) → roles (5)
- Query time: 500ms-2s (SLOW without indexes)
- Recommendation: **Materialize daily** (batch job, 5s per 1M users)

---

### View 1.3: `vw_user_permissions_flat`

**Purpose:** Denormalized user → roles → permissions mapping  
**Business Logic:**
- JOIN users → user_roles → role_permissions → permissions
- Flatten: Each user-permission pair becomes one row
- Filter: Active users only

**Columns:**
- user_id
- email
- role_id
- role_name
- permission_id
- permission_key
- permission_description

**Business Use Cases:**
1. Auth: Check if user has permission (fast lookup)
2. API: Permission validation per request
3. Reporting: User capabilities matrix
4. Audit: Track permission inheritance

**Performance Notes:**
- Expected rows: ~20M (1M users × avg 20 permissions)
- Massive denormalization: 20M rows
- Query time: 5-10s (very slow)
- Recommendation: **MUST MATERIALIZE** (permission checks on every request)
- Update frequency: Daily (low change rate)

---

### View 1.4: `vw_pending_verifications`

**Purpose:** Users waiting for email verification  
**Business Logic:**
- Filter: is_verified = 0 AND created_at > NOW() - 30 days
- Purpose: Identify incomplete signups

**Columns:**
- user_id
- email
- phone
- created_at
- days_pending
- verification_token
- token_expires_at

**Business Use Cases:**
1. Support: Follow up on non-verified users
2. Cleanup: Identify stale verification tokens
3. Analytics: Signup completion rate
4. Marketing: Onboarding funnel

**Performance Notes:**
- Expected rows: ~50K (5% of 1M users)
- Simple filter: is_verified = 0 on 1M rows
- Query time: 100-500ms
- Recommendation: **Materialize daily** (cleanup jobs)

---

### View 1.5: `vw_recent_logins`

**Purpose:** Users who logged in recently (last 7 days)  
**Business Logic:**
- Filter: last_login_at > NOW() - 7 days AND is_active = 1
- Order: last_login_at DESC
- Purpose: Identify active users

**Columns:**
- user_id
- email
- last_login_at
- login_count_7day (if possible to derive)
- created_at
- country (if in users table)

**Business Use Cases:**
1. Dashboard: Active user metrics
2. Analytics: User engagement tracking
3. Support: Recent activity check
4. Marketing: Reactivation campaigns

**Performance Notes:**
- Expected rows: ~300K (30% of 1M users)
- Time-range filter: last_login_at > NOW() - 7 days
- Query time: 100-200ms
- Recommendation: **Materialize daily** (dashboard queries)

---

## Module 2: Product Catalog Views

### View 2.1: `vw_verified_products`

**Purpose:** Active, verified products ready for sale  
**Business Logic:**
- Filter: is_active = 1 AND deleted_at IS NULL
- JOIN: products → brands → categories → units
- Include: Complete product information

**Columns:**
- product_id
- sku
- barcode
- name
- description
- slug
- brand_id
- brand_name
- category_id
- category_name
- unit_id
- unit_name
- base_price
- created_at

**Business Use Cases:**
1. Storefront: Product catalog display
2. Search: Product discovery
3. API: Product data export
4. Reporting: Inventory metrics

**Performance Notes:**
- Expected rows: ~900K out of 1M products (90% penetration)
- 4-way JOIN: products → brands, categories, units
- Query time: 200-500ms
- Recommendation: **Materialize daily** (catalog searches)

---

### View 2.2: `vw_products_by_category`

**Purpose:** Products grouped by category hierarchy  
**Business Logic:**
- GROUP BY: category_id, category_name
- COUNT: products per category
- Include: Active products only
- Order: category hierarchy (parent → child)

**Columns:**
- category_id
- category_name
- parent_category_id
- parent_category_name
- depth_level (hierarchy depth)
- product_count
- avg_price
- min_price
- max_price

**Business Use Cases:**
1. UI: Category tree navigation
2. Analytics: Category performance
3. Inventory: Stock by category
4. Reporting: Sales by category

**Performance Notes:**
- Expected rows: ~100K (100K categories)
- Complex GROUP BY: Requires aggregation
- Query time: 500ms-2s
- Recommendation: **Materialize hourly** (category data changes slowly)

---

### View 2.3: `vw_popular_products`

**Purpose:** Top products by sales, ratings, or views  
**Business Logic:**
- GROUP BY: product_id
- COUNT: order_items per product (sales count)
- AVG: reviews.rating (average rating)
- Include: Only products with sales in last 30 days

**Columns:**
- product_id
- product_name
- brand_name
- category_name
- sales_count_30d
- revenue_30d
- avg_rating
- review_count
- price

**Business Use Cases:**
1. Dashboard: Best sellers
2. UI: "Popular Products" section
3. Analytics: Product performance
4. Marketing: Featured products

**Performance Notes:**
- Expected rows: ~50K (top 5% of products)
- Heavy aggregation: COUNT + AVG over 1B order_items
- Query time: 2-10s (VERY SLOW)
- Recommendation: **MUST MATERIALIZE** (hourly refresh)

---

### View 2.4: `vw_products_with_reviews_count`

**Purpose:** Products with review statistics  
**Business Logic:**
- LEFT JOIN: products → reviews
- GROUP BY: product_id
- COUNT: reviews.id
- AVG: reviews.rating

**Columns:**
- product_id
- product_name
- brand_name
- category_name
- review_count
- avg_rating
- min_rating
- max_rating
- recent_review_date

**Business Use Cases:**
1. Product detail page: Show review stats
2. Search: Sort by rating
3. Analytics: Review coverage
4. Quality assurance: Track unreviewed products

**Performance Notes:**
- Expected rows: ~900K (one per product)
- GROUP BY on large table: 1M products, 100M reviews
- Query time: 1-5s
- Recommendation: **Materialize daily** (used in searches)

---

## Module 3: Marketplace Core Views (CRITICAL)

### View 3.1: `vw_cheapest_products` ⭐ CRITICAL

**Purpose:** Find the cheapest branch/price for each product  
**Business Logic:**
- WINDOW FUNCTION: ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY price ASC)
- Filter: market_products.is_available = 1
- Get: First row per product (minimum price)
- Include: Branch, price, stock

**Columns:**
- product_id
- product_name
- brand_name
- category_name
- cheapest_branch_id
- cheapest_branch_name
- cheapest_price
- cheapest_stock
- second_cheapest_branch_id
- second_cheapest_price
- price_difference_percent

**Business Use Cases:**
1. Price comparison: "Find cheapest for product"
2. UI: Show best deal
3. Analytics: Price competitiveness
4. Shopping: Recommend branch

**Performance Notes:**
- Expected rows: ~900K (one per product)
- Source: 500M market_products entries
- Window function: Expensive computation
- Query time: 5-20s (VERY SLOW)
- Recommendation: **MUST MATERIALIZE** (used in every product view)
- Update frequency: **Real-time** (price changes critical)

---

### View 3.2: `vw_latest_prices`

**Purpose:** Most recent price for each product-branch combination  
**Business Logic:**
- Join: market_products → price_history
- Window function: ROW_NUMBER() OVER (PARTITION BY market_product_id ORDER BY created_at DESC)
- Get: Latest price and timestamp

**Columns:**
- market_product_id
- product_id
- product_name
- branch_id
- branch_name
- current_price
- previous_price
- price_change_amount
- price_change_percent
- last_updated_at
- price_updated_by (user_id)

**Business Use Cases:**
1. Price tracking: Show price changes
2. Analytics: Price volatility
3. Notifications: Alert on big changes
4. Audit: Price history trail

**Performance Notes:**
- Expected rows: ~500M (one per market_product)
- Join on large table: market_products (500M) → price_history (10B)
- Query time: 10-30s (SEVERE PERFORMANCE ISSUE)
- Recommendation: **MUST MATERIALIZE** (every product view)
- Update frequency: **Real-time trigger** (append price_history)

---

### View 3.3: `vw_branch_inventory`

**Purpose:** Complete inventory status at each branch  
**Business Logic:**
- Filter: market_products for specific branch
- Include: Price, stock, availability
- Group: By branch

**Columns:**
- branch_id
- branch_name
- supermarket_name
- location
- total_products_count
- available_products_count
- out_of_stock_count
- avg_product_price
- min_price
- max_price
- total_inventory_value

**Business Use Cases:**
1. Branch dashboard: Real-time inventory
2. Store locator: Stock near me
3. Analytics: Branch performance
4. Operations: Stock alerts

**Performance Notes:**
- Expected rows: ~5K (one per branch)
- Aggregation: Group 500M market_products by 5K branches
- Query time: 1-5s
- Recommendation: **Materialize daily** (used in branch pages)

---

### View 3.4: `vw_top_rated_markets` ⭐ CRITICAL

**Purpose:** Best-rated supermarkets by customer reviews  
**Business Logic:**
- Filter: reviews WHERE entity_type = 'supermarket'
- GROUP BY: supermarket_id
- AVG: reviews.rating
- COUNT: reviews.id
- ORDER BY: avg_rating DESC

**Columns:**
- supermarket_id
- supermarket_name
- location
- avg_rating
- total_reviews
- review_count_5star
- review_count_4star
- review_count_3star
- review_count_2star
- review_count_1star
- branch_count
- branch_names

**Business Use Cases:**
1. UI: Show top-rated markets
2. Search: Filter by rating
3. Dashboard: Market quality metrics
4. Marketing: Feature best branches

**Performance Notes:**
- Expected rows: ~100 (top supermarkets)
- Aggregation: 100M reviews for supermarkets
- Query time: 500ms-2s
- Recommendation: **Materialize daily** (marketing dashboards)

---

### View 3.5: `vw_market_price_competitiveness`

**Purpose:** Compare each market's prices against competitors  
**Business Logic:**
- Join: market_products across all branches
- Calculate: Average price per product per branch
- Compare: Branch price vs category average
- Compute: Price index (100 = average)

**Columns:**
- branch_id
- branch_name
- product_id
- product_name
- branch_price
- category_avg_price
- price_index (100 = average)
- price_vs_average_percent
- is_expensive (price > avg)
- is_cheap (price < avg)

**Business Use Cases:**
1. Competitive analysis: How do we compare?
2. Pricing strategy: Are we competitive?
3. Marketing: "We have the cheapest prices"
4. Analytics: Price positioning

**Performance Notes:**
- Expected rows: ~450M (500M market_products)
- Complex calculation: Requires self-join on market_products
- Query time: 30-60s (SEVERE)
- Recommendation: **Materialize daily** (reporting only)

---

## Module 4: Shopping Views

### View 4.1: `vw_active_carts`

**Purpose:** All active shopping carts ready for checkout  
**Business Logic:**
- Filter: status = 'active'
- Include: Item count, total value
- Join: carts → cart_items → market_products → products

**Columns:**
- cart_id
- user_id
- email
- item_count
- total_items_quantity
- cart_total_value
- avg_item_price
- created_at
- last_updated_at
- branch_id
- branch_name

**Business Use Cases:**
1. Dashboard: Show user's active cart
2. Analytics: Cart abandonment tracking
3. Marketing: Cart recovery campaigns
4. Operations: Popular items in carts

**Performance Notes:**
- Expected rows: ~1.5M (50% of 3M carts)
- 4-way JOIN: carts → cart_items → market_products → products
- Query time: 100-500ms
- Recommendation: **Real-time view** (cart load on every page)

---

### View 4.2: `vw_completed_orders_summary`

**Purpose:** Summary of all completed orders  
**Business Logic:**
- Filter: orders WHERE status IN ('completed', 'ready')
- GROUP BY: user_id
- SUM: total_amount
- COUNT: order count

**Columns:**
- order_id
- user_id
- email
- order_number
- order_status
- order_date
- item_count
- total_amount
- payment_status
- branch_name
- delivery_status

**Business Use Cases:**
1. User profile: Order history
2. Analytics: Sales metrics
3. Finance: Revenue reporting
4. Support: Order lookup

**Performance Notes:**
- Expected rows: ~100M (100M completed orders)
- Simple filter: status = 'completed'
- Query time: 100-500ms
- Recommendation: **Materialize daily** (for reporting)

---

### View 4.3: `vw_abandoned_carts`

**Purpose:** Carts not completed in 7+ days (potential recovery)  
**Business Logic:**
- Filter: status = 'abandoned' AND created_at < NOW() - 7 days
- Include: Item list, value, user contact
- Order: Value DESC (highest value first)

**Columns:**
- cart_id
- user_id
- email
- phone
- total_value
- item_count
- abandoned_days
- created_at
- recovery_email_sent (if tracked)

**Business Use Cases:**
1. Marketing: Cart recovery campaigns
2. Analytics: Abandonment rate
3. CRM: User re-engagement
4. Finance: Lost revenue tracking

**Performance Notes:**
- Expected rows: ~1.5M (50% of 3M carts)
- Time filter: created_at < NOW() - 7 days
- Query time: 200-500ms
- Recommendation: **Materialize daily** (recovery emails at night)

---

### View 4.4: `vw_order_items_with_pricing`

**Purpose:** Order items with original pricing for verification  
**Business Logic:**
- Join: order_items → products → market_products
- Include: Item quantity, price paid, current price
- Show: Price differences (if any)

**Columns:**
- order_id
- order_item_id
- product_id
- product_name
- quantity
- price_paid
- current_market_price
- price_difference
- is_price_increased (for audit)

**Business Use Cases:**
1. Finance: Verify order calculations
2. Support: Price dispute resolution
3. Audit: Track historical prices
4. Analytics: Price trends

**Performance Notes:**
- Expected rows: ~1B (100M orders × 10 items)
- Large table: order_items (1B rows)
- Query time: 5-20s
- Recommendation: **Real-time view** (on-demand queries only)

---

## Module 5: Subscriptions & Billing Views

### View 5.1: `vw_active_subscriptions`

**Purpose:** Current active subscriptions with renewal dates  
**Business Logic:**
- Filter: status = 'active'
- Include: Plan details, renewal date
- Order: renewal_date ASC (due soon first)

**Columns:**
- subscription_id
- user_id
- email
- plan_id
- plan_name
- plan_price
- status
- start_date
- renewal_date
- days_until_renewal
- auto_renew_enabled
- payment_method

**Business Use Cases:**
1. Dashboard: User subscriptions
2. Finance: Recurring revenue
3. Operations: Renewal notifications
4. Analytics: Subscription metrics

**Performance Notes:**
- Expected rows: ~500K (active subscriptions)
- Simple filter: status = 'active'
- Query time: 50-200ms
- Recommendation: **Real-time view** (subscription page)

---

### View 5.2: `vw_subscriptions_due_for_renewal`

**Purpose:** Subscriptions renewing soon (next 3 days)  
**Business Logic:**
- Filter: status = 'active' AND renewal_date BETWEEN NOW() AND NOW() + 3 days
- Include: Payment method, amount due
- Order: renewal_date ASC

**Columns:**
- subscription_id
- user_id
- email
- plan_name
- amount_due
- renewal_date
- days_until_renewal
- payment_method_id
- payment_method_status

**Business Use Cases:**
1. Cron job: Identify subscriptions for renewal
2. Finance: Track upcoming revenue
3. Operations: Payment processing
4. Support: Renewal notifications

**Performance Notes:**
- Expected rows: ~5K (1-2% of 500K subscriptions per day)
- Time-range filter: renewal_date BETWEEN NOW() AND NOW() + 3 days
- Query time: 50-100ms
- Recommendation: **Materialize daily** (cron job execution)

---

### View 5.3: `vw_expired_subscriptions`

**Purpose:** Subscriptions that have expired or been cancelled  
**Business Logic:**
- Filter: status IN ('expired', 'cancelled')
- Include: Expiration date, reason
- Order: expiration_date DESC (most recent first)

**Columns:**
- subscription_id
- user_id
- email
- plan_name
- start_date
- expiration_date
- cancellation_reason
- status
- reactivation_eligible (within 30 days)

**Business Use Cases:**
1. Analytics: Churn tracking
2. Marketing: Re-engagement campaigns
3. Finance: Cancel revenue tracking
4. Support: Reactivation offers

**Performance Notes:**
- Expected rows: ~50K (10% of 500K subscriptions)
- Simple filter: status IN ('expired', 'cancelled')
- Query time: 50-100ms
- Recommendation: **Materialize daily** (analytics)

---

### View 5.4: `vw_unpaid_invoices`

**Purpose:** Invoices awaiting payment  
**Business Logic:**
- Filter: status = 'pending' OR status = 'overdue'
- Include: Amount, due date, days overdue
- Order: due_date ASC (overdue first)

**Columns:**
- invoice_id
- user_id
- email
- subscription_id
- amount
- due_date
- days_overdue
- payment_attempts
- status
- subscription_name

**Business Use Cases:**
1. Finance: Accounts receivable
2. Collections: Follow-up tracking
3. Dunning: Payment reminders
4. Analytics: Revenue recognition

**Performance Notes:**
- Expected rows: ~100K (2% of 6M invoices)
- Simple filter: status = 'pending'
- Query time: 50-100ms
- Recommendation: **Materialize daily** (billing operations)

---

## Module 6: Analytics & Audit Views

### View 6.1: `vw_product_sales_statistics`

**Purpose:** Product sales analytics (daily/monthly aggregation)  
**Business Logic:**
- GROUP BY: product_id
- SUM: quantity sold, revenue
- COUNT: order count
- Time period: Configurable (today, last 7 days, last 30 days, all-time)

**Columns:**
- product_id
- product_name
- brand_name
- category_name
- total_sold_qty
- total_revenue
- order_count
- avg_price
- min_price_sold
- max_price_sold
- unique_buyers
- trending (last 7 days vs previous 7 days)

**Business Use Cases:**
1. Dashboard: Sales metrics
2. Analytics: Product performance
3. Recommendations: Best-sellers
4. Inventory: Demand forecasting

**Performance Notes:**
- Expected rows: ~900K (one per product)
- Heavy aggregation: 1B order_items grouped by 900K products
- Query time: 10-30s (SEVERE)
- Recommendation: **MUST MATERIALIZE** (hourly for dashboard)

---

### View 6.2: `vw_branch_sales_performance`

**Purpose:** Sales performance metrics by branch  
**Business Logic:**
- GROUP BY: branch_id
- SUM: total_revenue, item_count
- COUNT: order_count
- AVG: average_order_value

**Columns:**
- branch_id
- branch_name
- supermarket_name
- location
- revenue_today
- revenue_7day
- revenue_30day
- order_count_7day
- avg_order_value
- top_product_id
- top_product_name
- customer_count_7day

**Business Use Cases:**
1. Branch dashboard: Performance tracking
2. Operations: Branch comparison
3. Finance: Revenue by location
4. Analytics: Regional performance

**Performance Notes:**
- Expected rows: ~5K (one per branch)
- Large aggregation: 100M orders grouped by 5K branches
- Query time: 1-5s
- Recommendation: **Materialize daily** (branch dashboards)

---

### View 6.3: `vw_coupon_effectiveness`

**Purpose:** Track coupon usage and revenue impact  
**Business Logic:**
- JOIN: coupons → coupon_usage → orders
- GROUP BY: coupon_id
- SUM: discount_amount, revenue
- COUNT: usage_count

**Columns:**
- coupon_id
- coupon_code
- discount_value
- discount_type
- total_used
- remaining_quota
- total_discount_given
- total_revenue_from_coupon_orders
- avg_order_value_with_coupon
- roi (revenue - discount)
- active_until

**Business Use Cases:**
1. Marketing: Campaign effectiveness
2. Finance: Discount ROI tracking
3. Analytics: Coupon performance
4. Promotions: Which coupons work?

**Performance Notes:**
- Expected rows: ~10K (all coupons)
- Complex JOIN: coupons → coupon_usage (50M) → orders (100M)
- Query time: 5-15s
- Recommendation: **Materialize daily** (marketing dashboards)

---

### View 6.4: `vw_user_spending_summary`

**Purpose:** User spending statistics for CRM/segmentation  
**Business Logic:**
- GROUP BY: user_id
- SUM: total_spent, order_count
- AVG: average_order_value
- Time periods: 7-day, 30-day, all-time

**Columns:**
- user_id
- email
- first_name
- last_name
- total_spent_all_time
- total_spent_30day
- total_spent_7day
- order_count_all_time
- order_count_30day
- avg_order_value
- last_purchase_date
- customer_tier (bronze/silver/gold)

**Business Use Cases:**
1. CRM: Customer segmentation
2. Analytics: Customer LTV
3. Marketing: VIP identification
4. Loyalty: Tier calculations

**Performance Notes:**
- Expected rows: ~1M (one per user)
- Heavy aggregation: 100M orders grouped by 1M users
- Query time: 5-15s
- Recommendation: **MUST MATERIALIZE** (used in every user dashboard)
- Update frequency: **Daily** (only reflects completed orders)

---

### View 6.5: `vw_system_audit_trail`

**Purpose:** Immutable audit trail for compliance  
**Business Logic:**
- Join: audit_logs → users
- Include: Who did what when
- Filter: Last 90 days (for performance)

**Columns:**
- audit_log_id
- created_at
- user_id
- user_email
- action
- entity_type
- entity_id
- old_values (JSON)
- new_values (JSON)
- ip_address

**Business Use Cases:**
1. Compliance: Regulatory audits
2. Security: Unauthorized access detection
3. Support: Track user changes
4. Legal: Data change history

**Performance Notes:**
- Expected rows: ~30B per 90 days (1T total, filtered to 90 days)
- Filter: created_at > NOW() - 90 days
- Query time: 1-5s (with index on created_at)
- Recommendation: **Materialize daily** (compliance reports)

---

### View 6.6: `vw_data_quality_metrics`

**Purpose:** Monitor data quality and completeness  
**Business Logic:**
- COUNT: NULL values, missing data
- CALC: Data completeness %
- GROUP BY: Table/column

**Columns:**
- table_name
- column_name
- total_rows
- null_count
- null_percent
- unique_values
- min_value (for numeric)
- max_value (for numeric)
- recent_updates

**Business Use Cases:**
1. Data governance: Quality monitoring
2. Operations: Data validation
3. Support: Data completeness
4. Analytics: Data reliability

**Performance Notes:**
- Expected rows: ~300 (26 tables × 10-15 columns)
- Complex calculation: Multiple aggregates
- Query time: 10-30s (scans large tables)
- Recommendation: **Materialize nightly** (batch job)

---

## Module 7: Smart Views (Derived Data)

### View 7.1: `vw_recommended_products_for_user`

**Purpose:** Personalized product recommendations  
**Business Logic:**
- Based on: User's purchase history + browsing behavior
- Algorithm: Products in same category, similar price range
- Filter: Not already purchased, highly rated
- Rank: By rating, popularity, price

**Columns:**
- user_id
- recommended_product_id
- product_name
- reason (same_category / similar_price / popular / rated)
- recommendation_score
- product_rating
- cheapest_branch_id
- cheapest_price

**Business Use Cases:**
1. Personalization: "Recommended for you" section
2. API: Product recommendations
3. Email: Recommendation campaigns
4. UI: Up-sell opportunities

**Performance Notes:**
- Expected rows: ~10M (1M users × 10 recommendations each)
- Complex algorithm: Requires history analysis
- Query time: 5-20s (per user, 100ms with pre-compute)
- Recommendation: **MUST MATERIALIZE** (nightly batch)
- Update frequency: **Daily** (regenerate recommendations)

---

### View 7.2: `vw_trending_products`

**Purpose:** Products trending upward (gaining popularity)  
**Business Logic:**
- Calculate: Sales velocity (last 7 days vs previous 7 days)
- Filter: Trending UP at least 50%
- Include: Trend direction, strength

**Columns:**
- product_id
- product_name
- current_sales_7day
- previous_sales_7day
- sales_growth_percent
- current_rating
- review_count
- current_price
- trend_strength (low/medium/high)

**Business Use Cases:**
1. UI: "Trending Now" section
2. Marketing: Feature trending items
3. Analytics: Demand signals
4. Procurement: Stock these items

**Performance Notes:**
- Expected rows: ~50K (top 5% of trending products)
- Complex calculation: Time-range comparisons
- Query time: 5-10s
- Recommendation: **Materialize daily** (marketing pages)

---

### View 7.3: `vw_price_alerts_pending`

**Purpose:** Price changes that might trigger user alerts  
**Business Logic:**
- Find: Products with >10% price drop in last 24h
- Include: Previous price, new price, % change
- Order: % change DESC (biggest drops first)

**Columns:**
- product_id
- product_name
- old_price
- new_price
- price_change_percent
- branch_id
- branch_name
- last_updated_at
- alert_triggered (Y/N)
- alert_sent_to_users

**Business Use Cases:**
1. Notifications: Price drop alerts
2. Marketing: "Flash sales" notifications
3. Analytics: Price change tracking
4. Operations: Monitor price changes

**Performance Notes:**
- Expected rows: ~100K per day (10% of 1M market_products)
- Real-time filter: last_updated_at > NOW() - 24h
- Query time: 1-5s
- Recommendation: **Real-time view** (query when sending alerts)

---

## View Performance Summary

### Materialization Candidates

**MUST MATERIALIZE (Performance Critical):**
1. `vw_user_permissions_flat` - Permission checks on every request
2. `vw_cheapest_products` - Used in every product view
3. `vw_latest_prices` - Used in pricing queries
4. `vw_popular_products` - Dashboard queries
5. `vw_products_with_reviews_count` - Search results
6. `vw_product_sales_statistics` - Dashboard & analytics
7. `vw_user_spending_summary` - Customer pages
8. `vw_recommended_products_for_user` - Homepage personalization

**SHOULD MATERIALIZE (Performance Beneficial):**
1. `vw_user_roles_summary` - Admin dashboards
2. `vw_verified_products` - Catalog searches
3. `vw_products_by_category` - Category navigation
4. `vw_branch_inventory` - Branch pages
5. `vw_top_rated_markets` - Market listing
6. `vw_market_price_competitiveness` - Competitive analysis
7. `vw_completed_orders_summary` - Order history
8. `vw_active_subscriptions` - Subscription dashboard
9. `vw_branch_sales_performance` - Operations dashboard
10. `vw_coupon_effectiveness` - Marketing dashboard
11. `vw_trending_products` - Homepage feeds
12. `vw_system_audit_trail` - Compliance reports

**REAL-TIME VIEWS (No Materialization):**
1. `vw_active_users` - User count (can be materialized if needed)
2. `vw_pending_verifications` - Small result set
3. `vw_recent_logins` - Materialized daily
4. `vw_active_carts` - Real-time data
5. `vw_abandoned_carts` - Materialized daily
6. `vw_order_items_with_pricing` - On-demand only
7. `vw_active_subscriptions` - Real-time status
8. `vw_subscriptions_due_for_renewal` - Materialized daily
9. `vw_expired_subscriptions` - Materialized daily
10. `vw_unpaid_invoices` - Materialized daily
11. `vw_price_alerts_pending` - Real-time queries
12. `vw_data_quality_metrics` - Batch nightly

---

## View Architecture Layers

### Layer 1: Atomic Views (Base Tables)
- Single table, simple filters
- Examples: `vw_active_users`, `vw_pending_verifications`
- Update: Real-time
- Performance: Sub-100ms

### Layer 2: Dimensional Views (Joins)
- 2-4 table joins
- Examples: `vw_verified_products`, `vw_active_subscriptions`
- Update: Daily materialization
- Performance: 100ms-1s

### Layer 3: Aggregation Views (GROUP BY + JOINs)
- Complex aggregations
- Examples: `vw_product_sales_statistics`, `vw_branch_sales_performance`
- Update: Hourly materialization
- Performance: 5-30s (materialized: sub-100ms)

### Layer 4: Analytics Views (Advanced Calculations)
- Complex business logic, ML-like computations
- Examples: `vw_recommended_products_for_user`, `vw_trending_products`
- Update: Nightly batch
- Performance: 30s+ (materialized: 100ms-1s)

---

## Expected View Query Performance

### Before vs After Materialization

| View | Real-Time | Materialized | Speedup |
|------|-----------|--------------|---------|
| `vw_user_permissions_flat` | 5-10s | 10-50ms | 100-500× |
| `vw_cheapest_products` | 5-20s | 50-100ms | 50-200× |
| `vw_latest_prices` | 10-30s | 50-100ms | 100-300× |
| `vw_product_sales_statistics` | 10-30s | 50-100ms | 100-300× |
| `vw_user_spending_summary` | 5-15s | 50-100ms | 50-150× |
| `vw_recommended_products_for_user` | 30s+ | 100-500ms | 60-300× |

---

## Database View Naming Convention

**Prefix:** `vw_` (all views start with this)

**Format:** `vw_[noun]_[descriptor]` or `vw_[adjective]_[noun]`

**Examples:**
- `vw_active_users` (adjective + noun)
- `vw_cheapest_products` (adjective + noun)
- `vw_product_sales_statistics` (noun + noun + statistic type)
- `vw_user_permissions_flat` (noun + noun + descriptor)

---

## Summary: View Count by Module

| Module | Count | Update Pattern | Priority |
|--------|-------|-----------------|----------|
| User & Auth | 5 | Daily | HIGH |
| Product Catalog | 4 | Daily | HIGH |
| Marketplace (CRITICAL) | 5 | Real-time/Hourly | **CRITICAL** |
| Shopping | 4 | Real-time/Daily | HIGH |
| Subscriptions | 4 | Daily | MEDIUM |
| Analytics | 6 | Daily/Nightly | HIGH |
| Smart Views | 3 | Nightly | HIGH |
| **TOTAL** | **35** | Mixed | - |

---

## Next Steps

1. ✅ Implement all 35 views in test database
2. ✅ Performance test each view (measure query time)
3. ✅ Identify materialization candidates (Part 09-B)
4. ✅ Create materialization refresh schedules
5. ✅ Implement automated view refresh jobs
6. ✅ Monitor view performance in production

---

**Status:** ✅ Complete View Design Plan Ready  
**Next:** Part 09-B - Materialized View Strategy

