Table Name: order_items

Purpose:
Store individual items in an order.

Description:
Represents each product in an order with its purchased quantity and price. Immutable record of transaction.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| order_id | INTEGER | NO | NULL |
| product_id | INTEGER | NO | NULL |
| market_product_id | INTEGER | YES | NULL |
| quantity | INTEGER | NO | 1 |
| price | DECIMAL(10,2) | NO | NULL |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_order_items_order: order_id REFERENCES orders(id) ON DELETE RESTRICT
- fk_order_items_product: product_id REFERENCES products(id) ON DELETE RESTRICT
- fk_order_items_market_product: market_product_id REFERENCES market_products(id) ON DELETE SET NULL

---

UNIQUE CONSTRAINTS:
None

---

CHECK CONSTRAINTS:
- chk_order_items_quantity_positive: quantity > 0
- chk_order_items_price_positive: price > 0

---

INDEXES:
- idx_order_items_order_id: (order_id) - for fetching order items
- idx_order_items_product_id: (product_id) - for product sales analysis

---

RELATIONSHIPS:
PARENT:
- orders
- products
- market_products

CHILD:
- None

---

BUSINESS RULES:
1. Order item is immutable after order is completed.
2. Quantity must be at least 1 and must not exceed available stock at time of order.
3. Price is locked at time of order creation.
4. Order item cannot be modified or deleted (immutable transaction record).
5. Deleting an order is restricted if order_items exist (soft delete only).

---

VALIDATION RULES:
1. Order_id must reference an existing order.
2. Product_id must reference an existing product.
3. Market_product_id, if provided, must reference an existing market_product.
4. Quantity must be a positive integer.
5. Price must be a positive decimal number.

---

SECURITY RULES:
1. Order items are immutable after creation.
2. Cannot be modified or deleted by end users.
3. Refunds or changes require creating new transactions.

---

PERFORMANCE NOTES:
1. Index on order_id is important for order fulfillment.
2. Index on product_id helps with sales analytics.
3. Typical order has 5-20 items; not performance-critical per item.
4. Total line items across all orders will be high; index is still necessary.

---

FUTURE EXPANSION NOTES:
1. Add discount_amount for per-item discounts.
2. Add tax_amount for per-item tax.
3. Add final_price = price - discount - tax.
4. Add notes for special instructions.
5. Add substitution_product_id for out-of-stock substitutions.
6. Add return_status for return management.
