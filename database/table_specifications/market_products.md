Table Name: market_products

Purpose:
Link products to branches and store branch-specific pricing and availability.

Description:
CRITICAL TABLE. Represents the availability and pricing of a product in a specific branch. This is where price comparisons originate. Each record links a product to a branch with current pricing, stock quantity, and availability status.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| product_id | INTEGER | NO | NULL |
| branch_id | INTEGER | NO | NULL |
| price | DECIMAL(10,2) | NO | NULL |
| stock_quantity | INTEGER | YES | 0 |
| is_available | BOOLEAN | NO | true |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | YES | NULL |
| deleted_at | TIMESTAMP | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_market_products_product: product_id REFERENCES products(id) ON DELETE RESTRICT
- fk_market_products_branch: branch_id REFERENCES branches(id) ON DELETE CASCADE

---

UNIQUE CONSTRAINTS:
- uq_market_products_unique: UNIQUE (product_id, branch_id) - ensures one product per branch

---

CHECK CONSTRAINTS:
- chk_market_products_price_positive: price > 0
- chk_market_products_stock_non_negative: stock_quantity >= 0

---

INDEXES:
- idx_market_products_product_id: (product_id) - for product queries
- idx_market_products_branch_id: (branch_id) - for branch queries
- idx_market_products_price: (price) - for price-based sorting (CRITICAL)
- idx_market_products_is_available: (is_available) - for availability filtering
- idx_market_products_product_branch: (product_id, branch_id) - composite for uniqueness check
- idx_market_products_branch_is_available: (branch_id, is_available) - for branch inventory queries

---

RELATIONSHIPS:
PARENT:
- products
- branches

CHILD:
- price_history (one market_product entry has many historical prices)
- cart_items (cart items reference market_product for pricing)
- order_items (order items reference market_product for pricing)

---

BUSINESS RULES:
1. ONE product can appear in ONE branch only once.
2. Duplicate (product_id, branch_id) pairs are not allowed.
3. Price must be greater than zero.
4. Stock_quantity must be non-negative (zero means out of stock but still available for pre-order).
5. is_available = true means product can be ordered; false means hidden from search.
6. Deleting a branch cascades delete of all market_products in that branch.
7. Deleting a product is restricted if market_products reference it (must delete market_products first).
8. Price updates should trigger a record in price_history table (via trigger).

---

VALIDATION RULES:
1. Product_id must reference an existing product.
2. Branch_id must reference an existing branch.
3. Price must be a positive decimal number.
4. Stock_quantity must be a non-negative integer.
5. is_available must be boolean.
6. (product_id, branch_id) combination must be unique.

---

SECURITY RULES:
1. Price changes must be audited in price_history.
2. Only branch managers or admins can modify prices.
3. Stock updates should be logged in audit_logs.
4. Price changes trigger automatic price_history record creation (via trigger).

---

PERFORMANCE NOTES:
1. THIS TABLE IS THE HEART OF PRICE COMPARISON. Indexes are CRITICAL.
2. Index on price is essential for "cheapest product" queries.
3. Composite index (product_id, branch_id) enforces uniqueness and speeds lookups.
4. Composite index (branch_id, is_available) optimizes inventory queries.
5. When records exceed 1M, consider partitioning by branch_id.
6. Frequent updates to stock_quantity may cause contention; consider materialized view for stock levels.
7. Price change queries should use price_history table, not market_products.

---

FUTURE EXPANSION NOTES:
1. Add discount_type and discount_value for branch-specific promotions.
2. Add minimum_order_quantity for bulk pricing.
3. Add expiration_date for time-limited products.
4. Add supplier_id for tracking supplier relationships.
5. Add cost_price for margin calculations.
6. Add reserved_quantity for pending orders.
7. Add reorder_level for inventory alerts.
8. Add product_score or rating for branch-specific recommendations.
