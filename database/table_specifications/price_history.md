Table Name: price_history

Purpose:
Track historical price changes for products in branches.

Description:
Immutable log of all price changes. Each record documents when a price changed, from what to what, and why. Essential for price trend analysis, auditing, and analytics.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| market_product_id | INTEGER | NO | NULL |
| old_price | DECIMAL(10,2) | YES | NULL |
| new_price | DECIMAL(10,2) | NO | NULL |
| changed_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| changed_by | INTEGER | YES | NULL |
| reason | TEXT | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_price_history_market_product: market_product_id REFERENCES market_products(id) ON DELETE RESTRICT
- fk_price_history_user: changed_by REFERENCES users(id) ON DELETE SET NULL

---

UNIQUE CONSTRAINTS:
None (multiple changes per product over time)

---

CHECK CONSTRAINTS:
- chk_price_history_new_price_positive: new_price > 0
- chk_price_history_old_price_positive: old_price IS NULL OR old_price > 0

---

INDEXES:
- idx_price_history_market_product_id: (market_product_id) - for product price trends
- idx_price_history_changed_at: (changed_at) - for time-range queries
- idx_price_history_market_product_changed_at: (market_product_id, changed_at) - composite for trend queries

---

RELATIONSHIPS:
PARENT:
- market_products
- users

CHILD:
- None (immutable log)

---

BUSINESS RULES:
1. Every price change in market_products triggers creation of price_history record (via trigger).
2. Records cannot be modified or deleted (immutable log).
3. Old_price can be NULL for the first price entry.
4. New_price must always be provided.
5. Changed_by should be recorded if available.
6. Reason for change should be documented when possible.

---

VALIDATION RULES:
1. Market_product_id must reference an existing market_products record.
2. New_price must be a positive decimal number.
3. Old_price, if provided, must be a positive decimal number.
4. Changed_by, if provided, must reference an existing user.
5. Changed_at should not be in the future.
6. Old_price and new_price should not be identical (no point recording).

---

SECURITY RULES:
1. Price history records are immutable and auditable.
2. Only system administrators should be able to query historical prices.
3. Price changes must include changed_by user ID when possible.
4. Reason field should document why price changed (promotion, cost update, etc.).

---

PERFORMANCE NOTES:
1. This is a write-append-only table; inserts are the only operation.
2. Index on (market_product_id, changed_at) is critical for trend queries.
3. Index on changed_at helps with time-range queries and analytics.
4. Table will grow continuously; consider archiving old records annually.
5. When table exceeds 10M rows, consider partitioning by changed_at (monthly/yearly).
6. Queries for "price dropped X%" should use this table for accuracy.

---

FUTURE EXPANSION NOTES:
1. Add price_change_percentage for calculated analytics.
2. Add change_type (manual_update, promotion, cost_update, competitor_match).
3. Add metadata JSON for additional context.
4. Add approval_status for price change workflow.
5. Add old_stock_quantity and new_stock_quantity to track stock changes alongside price.
6. Create materialized view for daily/weekly/monthly average prices.
