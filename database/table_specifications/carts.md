Table Name: carts

Purpose:
Store shopping carts for users.

Description:
Represents a user's active shopping cart. Contains reference to user and status of the cart (active, abandoned, converted to order).

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| user_id | INTEGER | NO | NULL |
| status | TEXT | NO | active |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | YES | NULL |
| deleted_at | TIMESTAMP | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_carts_user: user_id REFERENCES users(id) ON DELETE CASCADE

---

UNIQUE CONSTRAINTS:
None (user can have multiple carts - current, abandoned, etc.)

---

CHECK CONSTRAINTS:
- chk_carts_status_valid: status IN ('active', 'abandoned', 'converted', 'expired')

---

INDEXES:
- idx_carts_user_id: (user_id) - for fetching user's carts
- idx_carts_user_status: (user_id, status) - for active cart lookup (CRITICAL)
- idx_carts_status: (status) - for analytics

---

RELATIONSHIPS:
PARENT:
- users

CHILD:
- cart_items (one cart has many items)

---

BUSINESS RULES:
1. Each active cart belongs to one user.
2. User can have only ONE active cart at a time.
3. Cart becomes 'abandoned' after X days of inactivity.
4. Cart becomes 'converted' when user completes checkout.
5. Cart becomes 'expired' if abandoned for more than 30 days.
6. Cart cannot be deleted if it contains items (must delete items first or use soft delete).

---

VALIDATION RULES:
1. User_id must reference an existing user.
2. Status must be one of: active, abandoned, converted, expired.
3. Only one active cart per user_id.

---

SECURITY RULES:
1. Users can only access their own carts.
2. Cart modifications must be audited.
3. Price and availability must be re-validated before checkout.

---

PERFORMANCE NOTES:
1. Composite index (user_id, status) is CRITICAL for fetching active cart quickly.
2. Expected to have many abandoned carts; consider archiving old ones.
3. Consider materialized view for "active carts" for fast access.
4. Abandoned cart tracking should use updated_at for notifications.

---

FUTURE EXPANSION NOTES:
1. Add branch_id to associate cart with specific branch.
2. Add total_amount for cart summary.
3. Add coupon_id if coupon is applied to entire cart.
4. Add expiration_time for cart timeout.
5. Add recovery_sent_at for abandoned cart emails.
6. Add priority for premium/VIP users.
