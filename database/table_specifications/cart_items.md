Table Name: cart_items

Purpose:
Store individual items in a shopping cart.

Description:
Represents each product entry in a user's cart. Tracks quantity, price at time of addition, and links to market_product for current availability.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| cart_id | INTEGER | NO | NULL |
| product_id | INTEGER | NO | NULL |
| market_product_id | INTEGER | YES | NULL |
| quantity | INTEGER | NO | 1 |
| price | DECIMAL(10,2) | NO | NULL |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_cart_items_cart: cart_id REFERENCES carts(id) ON DELETE CASCADE
- fk_cart_items_product: product_id REFERENCES products(id) ON DELETE RESTRICT
- fk_cart_items_market_product: market_product_id REFERENCES market_products(id) ON DELETE SET NULL

---

UNIQUE CONSTRAINTS:
None (user can add same product multiple times - to different branches later)

---

CHECK CONSTRAINTS:
- chk_cart_items_quantity_positive: quantity > 0
- chk_cart_items_price_positive: price > 0

---

INDEXES:
- idx_cart_items_cart_id: (cart_id) - for fetching cart items (CRITICAL)
- idx_cart_items_product_id: (product_id) - for product analysis
- idx_cart_items_market_product_id: (market_product_id) - for branch lookup

---

RELATIONSHIPS:
PARENT:
- carts
- products
- market_products

CHILD:
- None

---

BUSINESS RULES:
1. Quantity must be at least 1.
2. Price is locked when item is added to cart (prevents price manipulation).
3. If same product appears in cart twice, quantities should be merged (business logic in app).
4. Deleting cart cascades delete of all cart items.
5. Product availability must be re-checked at checkout time (price and stock).

---

VALIDATION RULES:
1. Cart_id must reference an existing cart.
2. Product_id must reference an existing product.
3. Market_product_id, if provided, must reference an existing market_product.
4. Quantity must be a positive integer.
5. Price must be a positive decimal number.

---

SECURITY RULES:
1. Cart items can only be modified by cart owner.
2. Price in cart_items is immutable (captured at time of add).
3. Current price should be fetched from market_products at checkout time.

---

PERFORMANCE NOTES:
1. Index on cart_id is CRITICAL for cart rendering.
2. Typical cart has 5-20 items; performance not a concern at item level.
3. But carts can have millions of records across all users; index is still essential.
4. Price comparison logic should fetch current prices from market_products, not cart_items.

---

FUTURE EXPANSION NOTES:
1. Add discount_amount for item-level discounts.
2. Add notes or special_instructions for each item.
3. Add branch_id to assign item to specific branch for order.
4. Add substitution_product_id for out-of-stock scenarios.
5. Add allergen_warning or dietary_info.
