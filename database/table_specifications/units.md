Table Name: units

Purpose:
Define measurement units for products.

Description:
Stores standard units of measurement such as kilogram (kg), piece, liter (L), box. Units are used to standardize quantity representation across products.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| name | TEXT | NO | NULL |
| symbol | TEXT | YES | NULL |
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
- uq_units_name: UNIQUE (name)
- uq_units_symbol: UNIQUE (symbol)

---

CHECK CONSTRAINTS:
- chk_units_name_not_empty: name != ''

---

INDEXES:
- idx_units_name: (name) - for unit lookup
- idx_units_is_active: (is_active) - for filtering active units

---

RELATIONSHIPS:
PARENT:
- None

CHILD:
- products (many products use one unit)

---

BUSINESS RULES:
1. Unit name must be unique.
2. Unit symbol must be unique if provided.
3. System must have predefined units: piece, kg, g, L, ml, box, pack.
4. Unit cannot be deleted if products are assigned to it.
5. Unit can be deactivated instead of deleted.

---

VALIDATION RULES:
1. Name must not be empty and not exceed 50 characters.
2. Symbol, if provided, must not exceed 10 characters.
3. Name and symbol must not contain special characters (except space and hyphen for name).
4. Symbol should follow ISO 80000 standard if applicable.

---

SECURITY RULES:
1. Unit changes must be audited in audit_logs.
2. Only admin users can manage units.
3. Unit modification must be logged.

---

PERFORMANCE NOTES:
1. Expected very low cardinality (10-20 units); caching strongly recommended.
2. Load all active units into application cache at startup.
3. Unit lookup should not require database queries (use cache).
4. Consider pre-loading units in a singleton or service layer.

---

FUTURE EXPANSION NOTES:
1. Add unit category (weight, volume, count, etc.).
2. Add conversion factors between units (e.g., 1 kg = 1000 g).
3. Add unit abbreviations for different languages.
4. Add unit icons or visual representations.
5. Add custom units per supermarket or region.
