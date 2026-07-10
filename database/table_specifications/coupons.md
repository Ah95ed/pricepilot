Table Name: coupons

Purpose:
Store promotional coupons and discounts.

Description:
Represents promotional codes or offers that users can apply to orders. Tracks usage limits, validity period, and discount value.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| code | TEXT | NO | NULL |
| description | TEXT | YES | NULL |
| discount_value | DECIMAL(10,2) | NO | 0 |
| discount_type | TEXT | NO | fixed |
| start_date | TIMESTAMP | NO | NULL |
| end_date | TIMESTAMP | YES | NULL |
| usage_limit | INTEGER | YES | NULL |
| used_count | INTEGER | NO | 0 |
| is_active | BOOLEAN | NO | true |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
None (standalone)

---

UNIQUE CONSTRAINTS:
- uq_coupons_code: UNIQUE (code) - unique coupon code

---

CHECK CONSTRAINTS:
- chk_coupons_code_not_empty: code != ''
- chk_coupons_discount_value_positive: discount_value > 0
- chk_coupons_discount_type_valid: discount_type IN ('fixed', 'percentage')
- chk_coupons_used_count_non_negative: used_count >= 0
- chk_coupons_end_date_after_start: end_date IS NULL OR end_date > start_date

---

INDEXES:
- idx_coupons_code: (code) - for coupon validation (CRITICAL)
- idx_coupons_is_active: (is_active) - for active coupon queries
- idx_coupons_end_date: (end_date) - for expiration checks

---

RELATIONSHIPS:
PARENT:
- None

CHILD:
- coupon_usage (one coupon used many times)

---

BUSINESS RULES:
1. Coupon code must be unique.
2. Coupon cannot be used after end_date if specified.
3. Coupon cannot be used if used_count >= usage_limit.
4. Coupon must be active (is_active = true) to be usable.
5. Discount_value must be positive.
6. Discount_type determines how discount is applied (fixed amount or percentage).
7. Expired or limit-reached coupons should be marked inactive.

---

VALIDATION RULES:
1. Code must not be empty and should be 5-50 alphanumeric characters.
2. Discount_value must be a positive number.
3. Discount_type must be 'fixed' or 'percentage'.
4. Start_date must not be in the past.
5. End_date must be after start_date if provided.
6. Usage_limit must be null (unlimited) or positive integer.

---

SECURITY RULES:
1. Coupon code should not be exposed in URLs (use POST).
2. Coupon validation must check all constraints (active, valid dates, usage limits).
3. Coupon usage must be recorded in coupon_usage table.
4. Admin-only access to create/modify coupons.

---

PERFORMANCE NOTES:
1. Index on code is CRITICAL for coupon validation at checkout.
2. Index on is_active and end_date helps identify expired coupons.
3. Consider periodic job to deactivate expired coupons.
4. Consider caching active coupons in application cache.

---

FUTURE EXPANSION NOTES:
1. Add min_order_amount for minimum purchase requirement.
2. Add max_discount_value to cap percentage discounts.
3. Add applicable_categories or applicable_products for targeted coupons.
4. Add user_id for user-specific or targeted coupons.
5. Add coupon_batch_id for campaign grouping.
6. Add redemption_count_per_user to limit per-user usage.
7. Add stack_with_other to allow/prevent coupon stacking.
