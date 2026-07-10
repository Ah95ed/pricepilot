Table Name: subscription_plans

Purpose:
Define available subscription plans.

Description:
Represents different subscription tiers or offerings. Referenced by subscriptions table. Contains plan details like price, duration, and features.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| name | TEXT | NO | NULL |
| description | TEXT | YES | NULL |
| price | DECIMAL(10,2) | NO | 0 |
| duration_days | INTEGER | NO | 30 |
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
- uq_subscription_plans_name: UNIQUE (name) - unique plan name

---

CHECK CONSTRAINTS:
- chk_subscription_plans_name_not_empty: name != ''
- chk_subscription_plans_price_non_negative: price >= 0
- chk_subscription_plans_duration_positive: duration_days > 0

---

INDEXES:
- idx_subscription_plans_name: (name) - for plan lookup
- idx_subscription_plans_is_active: (is_active) - for active plans

---

RELATIONSHIPS:
PARENT:
- None

CHILD:
- subscriptions (one plan used by many users)
- invoices (plan referenced in invoicing)

---

BUSINESS RULES:
1. Plan name must be unique.
2. Plan price must be non-negative (0 for free plans).
3. Duration must be positive (in days).
4. Plans should be managed by admin; changes apply to new subscriptions only.
5. Existing subscriptions keep their original plan terms.

---

VALIDATION RULES:
1. Name must not be empty and should be 3-100 characters.
2. Price must be a non-negative decimal number.
3. Duration_days must be a positive integer.

---

SECURITY RULES:
1. Admin-only access to create/modify plans.
2. Plan deletions should be soft deletes (is_active = false).

---

PERFORMANCE NOTES:
1. Small table (5-20 plans typical).
2. STRONGLY RECOMMENDED for caching in application memory.
3. Load at application startup.
4. Invalidate cache on plan updates.

---

FUTURE EXPANSION NOTES:
1. Add feature_list (JSON or separate table) for plan features.
2. Add benefits_text for marketing.
3. Add trial_days for trial periods.
4. Add setup_fee for one-time fees.
5. Add discount_percentage for bulk or longer terms.
6. Add renewal_frequency for custom renewal patterns.
