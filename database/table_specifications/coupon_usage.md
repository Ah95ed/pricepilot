Table Name: coupon_usage

Purpose:
Track when and how coupons are used.

Description:
Immutable log of coupon redemptions. Each record documents one use of a coupon.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| coupon_id | INTEGER | NO | NULL |
| user_id | INTEGER | NO | NULL |
| order_id | INTEGER | YES | NULL |
| used_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_coupon_usage_coupon: coupon_id REFERENCES coupons(id) ON DELETE RESTRICT
- fk_coupon_usage_user: user_id REFERENCES users(id) ON DELETE RESTRICT
- fk_coupon_usage_order: order_id REFERENCES orders(id) ON DELETE SET NULL

---

UNIQUE CONSTRAINTS:
None (one coupon can be used multiple times by different users)

---

CHECK CONSTRAINTS:
None

---

INDEXES:
- idx_coupon_usage_coupon_id: (coupon_id) - for coupon usage analytics
- idx_coupon_usage_user_id: (user_id) - for user's coupon history
- idx_coupon_usage_used_at: (used_at) - for time-range analytics
- idx_coupon_usage_coupon_user: (coupon_id, user_id) - for per-user coupon usage limits

---

RELATIONSHIPS:
PARENT:
- coupons
- users
- orders

CHILD:
- None (immutable log)

---

BUSINESS RULES:
1. Each coupon use is immutable and auditable.
2. Coupon usage is recorded when order is confirmed.
3. One order can use only one coupon (or design may support multiple).
4. Coupon usage increments coupons.used_count.
5. If coupon.usage_limit is reached, no more usage allowed (even if use is recorded).

---

VALIDATION RULES:
1. Coupon_id must reference an existing coupon.
2. User_id must reference an existing user.
3. Order_id, if provided, must reference an existing order.

---

SECURITY RULES:
1. Coupon usage records are immutable.
2. Only authorized systems can record coupon usage.
3. Coupon usage must be logged for audit trail.

---

PERFORMANCE NOTES:
1. Composite index (coupon_id, user_id) helps with per-user coupon limits.
2. Index on used_at helps with analytics.
3. Table will grow as coupons are used; expected millions of records.
4. Consider archiving old usage records annually.

---

FUTURE EXPANSION NOTES:
1. Add discount_amount_applied for audit.
2. Add is_refunded for refund tracking.
3. Add refund_date for refunded usage.
4. Add metadata for additional context.
