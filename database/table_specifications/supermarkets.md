Table Name: supermarkets

Purpose:
Store supermarket chain or organization information.

Description:
Represents supermarket chains, retailers, or organizations that own multiple branches. Stores high-level organization data such as name, contact information, and status.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| name | TEXT | NO | NULL |
| slug | TEXT | NO | NULL |
| description | TEXT | YES | NULL |
| phone | TEXT | YES | NULL |
| email | TEXT | YES | NULL |
| website_url | TEXT | YES | NULL |
| is_active | BOOLEAN | NO | true |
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
- uq_supermarkets_name: UNIQUE (name)
- uq_supermarkets_slug: UNIQUE (slug)

---

CHECK CONSTRAINTS:
- chk_supermarkets_name_not_empty: name != ''
- chk_supermarkets_slug_not_empty: slug != ''

---

INDEXES:
- idx_supermarkets_name: (name) - for supermarket lookup
- idx_supermarkets_slug: (slug) - for URL-friendly lookup
- idx_supermarkets_is_active: (is_active) - for filtering active supermarkets

---

RELATIONSHIPS:
PARENT:
- None

CHILD:
- branches (one supermarket has many branches)
- offers (supermarket-level offers)
- reviews (one supermarket has many reviews)

---

BUSINESS RULES:
1. Supermarket name must be unique.
2. Slug must be unique and URL-safe.
3. Supermarket must have at least one branch to operate.
4. Supermarket cannot be deleted if branches are assigned to it.
5. Supermarket can be deactivated instead of deleted.
6. Supermarket status determines visibility in the platform.

---

VALIDATION RULES:
1. Name must not be empty and not exceed 150 characters.
2. Slug must not be empty, not exceed 150 characters, and follow URL-safe format.
3. Email, if provided, must be a valid email address.
4. Phone, if provided, must be a valid phone number format.
5. Website_url, if provided, must be a valid URL.

---

SECURITY RULES:
1. Supermarket changes must be audited in audit_logs.
2. Only system administrators can create or modify supermarkets.
3. Deletion must be logged.
4. Supermarket users (supermarket_owner role) can only modify their own supermarket.

---

PERFORMANCE NOTES:
1. Index on name and slug helps with supermarket lookup.
2. Index on is_active helps filter active supermarkets for display.
3. Expected low to moderate cardinality (10-100 supermarkets).
4. Consider caching active supermarkets.

---

FUTURE EXPANSION NOTES:
1. Add supermarket logo or image (logo_url).
2. Add supermarket registration date and KYC verification.
3. Add supermarket tier or classification (premium, standard).
4. Add supermarket coverage area or region.
5. Add supermarket rating and review count.
6. Add supermarket owner or manager information (owner_id).
