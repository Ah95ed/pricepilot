Table Name: brands

Purpose:
Store product brand information.

Description:
Represents brand entities such as Nestlé, Coca-Cola, or local brands. Each brand has a unique name and optional metadata like website URL.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| name | TEXT | NO | NULL |
| slug | TEXT | NO | NULL |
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
- uq_brands_name: UNIQUE (name)
- uq_brands_slug: UNIQUE (slug)

---

CHECK CONSTRAINTS:
- chk_brands_name_not_empty: name != ''
- chk_brands_slug_not_empty: slug != ''

---

INDEXES:
- idx_brands_name: (name) - for brand lookup
- idx_brands_slug: (slug) - for URL-friendly lookup
- idx_brands_is_active: (is_active) - for filtering active brands

---

RELATIONSHIPS:
PARENT:
- None

CHILD:
- products (many products belong to one brand)

---

BUSINESS RULES:
1. Brand name must be unique.
2. Brand slug must be unique and URL-safe.
3. Brand cannot be deleted if products are assigned to it.
4. Brand can be deactivated instead of deleted.
5. All active brands should be displayed in product filters.

---

VALIDATION RULES:
1. Name must not be empty and not exceed 150 characters.
2. Slug must not be empty, not exceed 150 characters, and follow URL-safe format.
3. Website_url, if provided, must be a valid URL.
4. Slug must be unique and cannot be changed after creation without impact analysis.

---

SECURITY RULES:
1. Brand changes must be audited in audit_logs.
2. Only admin users can manage brands.
3. Brand deletion or modification must be logged.

---

PERFORMANCE NOTES:
1. Index on name helps with brand autocomplete.
2. Index on slug helps with URL-based lookups.
3. Expected moderate cardinality (100-1000 brands); caching optional.
4. Consider loading active brands into cache.

---

FUTURE EXPANSION NOTES:
1. Add brand logo URL (logo_url).
2. Add brand category or classification (e.g., premium, standard, local).
3. Add brand origin country (country_id).
4. Add brand contact information (email, phone).
5. Add brand metrics (product_count, customer_rating).
