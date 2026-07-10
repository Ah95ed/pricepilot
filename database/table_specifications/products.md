Table Name: products

Purpose:
Store the central product catalog.

Description:
Central repository for all products. Each product is identified by a unique barcode. Stores product metadata such as name, brand, category, and unit. This is the single source of truth for product information across the system.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| barcode | TEXT | NO | NULL |
| name | TEXT | NO | NULL |
| brand_id | INTEGER | YES | NULL |
| category_id | INTEGER | YES | NULL |
| unit_id | INTEGER | YES | NULL |
| description | TEXT | YES | NULL |
| image_url | TEXT | YES | NULL |
| is_active | BOOLEAN | NO | true |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | YES | NULL |
| deleted_at | TIMESTAMP | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_products_brand: brand_id REFERENCES brands(id) ON DELETE SET NULL
- fk_products_category: category_id REFERENCES categories(id) ON DELETE SET NULL
- fk_products_unit: unit_id REFERENCES units(id) ON DELETE SET NULL

---

UNIQUE CONSTRAINTS:
- uq_products_barcode: UNIQUE (barcode)

---

CHECK CONSTRAINTS:
- chk_products_barcode_not_empty: barcode != ''
- chk_products_name_not_empty: name != ''

---

INDEXES:
- idx_products_barcode: (barcode) - for barcode-based lookup (CRITICAL)
- idx_products_name: (name) - for name search
- idx_products_category_id: (category_id) - for category filtering
- idx_products_brand_id: (brand_id) - for brand filtering
- idx_products_is_active: (is_active) - for filtering active products

---

RELATIONSHIPS:
PARENT:
- brands
- categories
- units

CHILD:
- market_products (one product has many market entries)
- favorites (one product has many favorites)
- cart_items (one product has many cart entries)
- order_items (one product has many order entries)
- reviews (one product has many reviews)

---

BUSINESS RULES:
1. Barcode must be globally unique across the entire system.
2. No two products can have the same barcode.
3. Product must have a name.
4. Product is created once and never changes its barcode.
5. All price and quantity information is stored in market_products, not in products.
6. Deletion uses soft delete (deleted_at).
7. Brand, category, and unit are optional but recommended.

---

VALIDATION RULES:
1. Barcode must not be empty and must not exceed 50 characters.
2. Barcode should follow standard barcode formats (EAN-13, UPC, or custom format).
3. Name must not be empty and not exceed 200 characters.
4. Description, if provided, must not exceed 1000 characters.
5. Brand_id, category_id, unit_id must reference existing records if provided.
6. Image_url, if provided, must be a valid URL.

---

SECURITY RULES:
1. Product creation must be restricted to admin users.
2. Barcode cannot be modified after creation (to prevent data corruption).
3. Product changes must be audited in audit_logs.
4. Deletion must be logged.

---

PERFORMANCE NOTES:
1. Barcode index is CRITICAL and must support fast exact-match queries.
2. Consider composite index (category_id, is_active) for category-based filtering.
3. Name index supports text search but may need LIKE optimization.
4. When product count exceeds 1M, consider partitioning by category_id.
5. Archive soft-deleted products annually.
6. Consider denormalization: store brand_name, category_name in products table for faster queries.

---

FUTURE EXPANSION NOTES:
1. Add product SKU (separate from barcode).
2. Add product variants (size, color, flavor) through variant table.
3. Add product attributes table for dynamic properties.
4. Add product pricing history in separate table.
5. Add multilingual product names (product_name_ar, product_name_en).
6. Add nutritional information (calories, protein, fat, etc.).
7. Add allergen information.
8. Add expiration date tracking.
