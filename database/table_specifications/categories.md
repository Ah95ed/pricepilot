Table Name: categories

Purpose:
Organize products into logical hierarchical categories.

Description:
Stores product categories such as Vegetables, Dairy, Beverages. Supports hierarchical structure with parent_id for subcategories. Each category has a unique name and slug for URL-friendly reference.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| name | TEXT | NO | NULL |
| slug | TEXT | NO | NULL |
| description | TEXT | YES | NULL |
| parent_id | INTEGER | YES | NULL |
| is_active | BOOLEAN | NO | true |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | YES | NULL |
| deleted_at | TIMESTAMP | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_categories_parent: parent_id REFERENCES categories(id) ON DELETE RESTRICT

---

UNIQUE CONSTRAINTS:
- uq_categories_slug: UNIQUE (slug)

---

CHECK CONSTRAINTS:
- chk_categories_name_not_empty: name != ''
- chk_categories_slug_not_empty: slug != ''
- chk_categories_no_self_parent: parent_id != id

---

INDEXES:
- idx_categories_parent_id: (parent_id) - for hierarchical queries
- idx_categories_slug: (slug) - for URL-friendly lookup
- idx_categories_is_active: (is_active) - for filtering active categories

---

RELATIONSHIPS:
PARENT:
- categories (self-referencing for hierarchy)

CHILD:
- categories (child categories)
- products (many products belong to one category)

---

BUSINESS RULES:
1. Category name must be unique at each level (sibling uniqueness).
2. Category cannot be its own parent.
3. Category hierarchical depth should not exceed 5 levels.
4. Category cannot be deleted if products are assigned to it.
5. Category can be deactivated instead of deleted.
6. slug must be URL-safe (lowercase, alphanumeric, hyphens only).

---

VALIDATION RULES:
1. Name must not be empty and not exceed 100 characters.
2. Slug must not be empty, not exceed 100 characters, and follow URL-safe format.
3. Description, if provided, must not exceed 500 characters.
4. Parent_id must point to an existing category if provided.
5. Circular references must be prevented (category cannot be ancestor of itself).

---

SECURITY RULES:
1. Category changes must be audited in audit_logs.
2. Only admin users can manage categories.
3. Category deletion or modification must be logged.

---

PERFORMANCE NOTES:
1. Index on parent_id is critical for hierarchical queries.
2. Index on slug helps with URL-based category lookups.
3. Consider caching category tree in application memory.
4. Recursive queries for subcategories may need optimization (closure table or materialized path).
5. Depth-first search should use iterative approach to avoid stack overflow.

---

FUTURE EXPANSION NOTES:
1. Add category metadata (image_url, icon_url for display).
2. Add category ranking or priority for sorting.
3. Add seasonal categories (seasonal_start_date, seasonal_end_date).
4. Add multi-language support (category_name_ar, category_name_en).
5. Add category attributes or filters (e.g., weight_unit, temperature_control).
