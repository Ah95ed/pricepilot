Table Name: subscriptions

Purpose:
Store user subscription records.

Description:
Represents active or historical user subscriptions to subscription plans. Tracks subscription lifecycle (active, cancelled, expired).

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| user_id | INTEGER | NO | NULL |
| subscription_plan_id | INTEGER | NO | NULL |
| status | TEXT | NO | active |
| start_date | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| end_date | TIMESTAMP | YES | NULL |
| cancelled_at | TIMESTAMP | YES | NULL |
| is_active | BOOLEAN | NO | true |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_subscriptions_user: user_id REFERENCES users(id) ON DELETE RESTRICT
- fk_subscriptions_plan: subscription_plan_id REFERENCES subscription_plans(id) ON DELETE RESTRICT

---

UNIQUE CONSTRAINTS:
None (user can have multiple subscriptions, but business logic may enforce one active per plan type)

---

CHECK CONSTRAINTS:
- chk_subscriptions_status_valid: status IN ('active', 'cancelled', 'expired', 'suspended')
- chk_subscriptions_end_date_after_start: end_date IS NULL OR end_date > start_date
- chk_subscriptions_cancelled_at_after_start: cancelled_at IS NULL OR cancelled_at >= start_date

---

INDEXES:
- idx_subscriptions_user_id: (user_id) - for user's subscriptions
- idx_subscriptions_plan_id: (subscription_plan_id) - for plan analytics
- idx_subscriptions_status: (status) - for active subscriptions
- idx_subscriptions_user_status: (user_id, status) - for user's active subscription (CRITICAL)
- idx_subscriptions_end_date: (end_date) - for expiration check

---

RELATIONSHIPS:
PARENT:
- users
- subscription_plans

CHILD:
- invoices (one subscription generates many invoices)

---

BUSINESS RULES:
1. Subscription starts on start_date.
2. Subscription ends on end_date if provided.
3. Subscription can be cancelled before end_date.
4. Status flows: active → (expired or cancelled or suspended).
5. Cancelled subscriptions cannot be reactivated (user must create new subscription).
6. User can have multiple active subscriptions to different plans.

---

VALIDATION RULES:
1. User_id must reference an existing user.
2. Subscription_plan_id must reference an existing subscription plan.
3. Status must be one of: active, cancelled, expired, suspended.
4. Start_date must not be in the past.
5. End_date must be after start_date if provided.
6. Cancelled_at must be after start_date if provided.

---

SECURITY RULES:
1. Users can only view/manage their own subscriptions.
2. Subscription changes must be audited.
3. Only authorized staff can cancel subscriptions.

---

PERFORMANCE NOTES:
1. Composite index (user_id, status) is CRITICAL for fetching user's active subscriptions.
2. Index on end_date helps identify expiring subscriptions.
3. Consider background job to mark expired subscriptions.
4. Consider caching user's active subscriptions in application cache.

---

FUTURE EXPANSION NOTES:
1. Add renewal_date for auto-renewal tracking.
2. Add payment_method for subscription billing.
3. Add renewal_count for subscription history.
4. Add discount_applied for promotional subscriptions.
5. Add auto_renew flag for auto-renewal preference.
