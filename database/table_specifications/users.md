Table Name: users

Purpose:
Store system users and their authentication credentials.

Description:
Central repository for all user accounts in the system. Stores identity information, authentication data, and account status. Supports role-based access control integration.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| email | TEXT | NO | NULL |
| name | TEXT | YES | NULL |
| password_hash | TEXT | NO | NULL |
| phone | TEXT | YES | NULL |
| is_active | BOOLEAN | NO | true |
| is_verified | BOOLEAN | NO | false |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | YES | NULL |
| deleted_at | TIMESTAMP | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
None (standalone)

---

UNIQUE CONSTRAINTS:
- uq_users_email: UNIQUE (email)

---

CHECK CONSTRAINTS:
- chk_users_email_not_empty: email != ''
- chk_users_password_not_empty: password_hash != ''

---

INDEXES:
- idx_users_email: (email) - for login queries
- idx_users_is_active: (is_active) - for filtering active users
- idx_users_created_at: (created_at) - for time-based queries

---

RELATIONSHIPS:
PARENT:
- None

CHILD:
- user_roles (one user has many roles)
- orders (one user has many orders)
- favorites (one user has many favorites)
- carts (one user has one/many carts)
- reviews (one user has many reviews)
- subscriptions (one user has many subscriptions)
- coupon_usage (one user has many coupon usages)
- audit_logs (one user can be actor in many logs)

---

BUSINESS RULES:
1. Each email must be unique across the system.
2. A user cannot have two active accounts with the same email.
3. Password must be hashed before storage.
4. User deletion uses soft delete (deleted_at).
5. is_verified must be true before placing orders.
6. Account creation requires an email and password at minimum.

---

VALIDATION RULES:
1. Email format must be valid (RFC 5322).
2. Password hash must be non-empty and follow a secure hashing algorithm (bcrypt, Argon2).
3. Name, if provided, should not contain SQL injection vectors.
4. Phone, if provided, should be a valid phone number format.
5. created_at cannot be in the future.

---

SECURITY RULES:
1. Passwords must never be stored in plain text.
2. Password hashes must use a strong algorithm (bcrypt with salt ≥ 10).
3. User deletion is permanent (soft delete records the deletion time).
4. Audit logs must record significant user account changes (email, verification status).
5. API endpoints must validate user identity before exposing user data.
6. Password reset tokens must expire after 24 hours.

---

PERFORMANCE NOTES:
1. Index on email is critical for login performance.
2. Index on is_active reduces query time for filtering active users.
3. Consider partitioning by created_at if user count exceeds 1M.
4. Query for "recent users" should use created_at index.
5. Soft delete means records accumulate; archive old deleted records annually.

---

FUTURE EXPANSION NOTES:
1. Support multi-profile accounts (different identities for one email).
2. Support two-factor authentication (add 2fa_enabled, 2fa_method columns).
3. Support social login (add provider, provider_id columns).
4. Support user preferences and settings (migrate to separate table).
5. Support account tiers and VIP status (add account_tier column).
