Table Name: favorites

Purpose:
Store user-selected favorite products.

Description:
Allows users to bookmark or favorite products for easy access and to receive price drop notifications.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| user_id | INTEGER | NO | NULL |
| product_id | INTEGER | NO | NULL |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_favorites_user: user_id REFERENCES users(id) ON DELETE CASCADE
- fk_favorites_product: product_id REFERENCES products(id) ON DELETE CASCADE

---

UNIQUE CONSTRAINTS:
- uq_favorites_user_product: UNIQUE (user_id, product_id) - prevents duplicate favorites

---

CHECK CONSTRAINTS:
None

---

INDEXES:
- idx_favorites_user_id: (user_id) - for fetching user's favorites (CRITICAL)
- idx_favorites_product_id: (product_id) - for product popularity analysis

---

RELATIONSHIPS:
PARENT:
- users
- products

CHILD:
- None

---

BUSINESS RULES:
1. User cannot favorite the same product twice.
2. Favorite can be removed by user at any time.
3. Deleting a product cascades delete of its favorites.
4. Deleting a user cascades delete of their favorites.

---

VALIDATION RULES:
1. User_id must reference an existing user.
2. Product_id must reference an existing product.
3. (user_id, product_id) combination must be unique.

---

SECURITY RULES:
1. Users can only view their own favorites.
2. Favorite addition/removal should be logged for audit purposes.

---

PERFORMANCE NOTES:
1. Index on user_id is CRITICAL for fetching user's favorites quickly.
2. Expected to be a large table (millions of records).
3. Queries for "user's favorite products" depend on this index.
4. Consider caching user's favorites in application cache.

---

FUTURE EXPANSION NOTES:
1. Add categories for organizing favorites.
2. Add created_at and last_viewed_at for sorting.
3. Add tags for personal categorization.
4. Add sharing functionality (shared_with_user_ids).
5. Add price drop alerts when favorite product price decreases.
