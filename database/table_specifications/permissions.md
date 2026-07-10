Table Name: permissions

Purpose:
Define granular permissions that can be granted to roles.

Description:
Stores individual permissions (e.g., create_product, view_prices, manage_users). Each permission has a unique key and optional description. Permissions are linked to roles through a junction table.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| key | TEXT | NO | NULL |
| description | TEXT | YES | NULL |
| is_active | BOOLEAN | NO | true |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
None (standalone)

---

UNIQUE CONSTRAINTS:
- uq_permissions_key: UNIQUE (key)

---

CHECK CONSTRAINTS:
- chk_permissions_key_not_empty: key != ''

---

INDEXES:
- idx_permissions_key: (key) - for permission lookup
- idx_permissions_is_active: (is_active) - for filtering active permissions

---

RELATIONSHIPS:
PARENT:
- None

CHILD:
- role_permissions (many roles can have one permission)

---

BUSINESS RULES:
1. Permission key must be unique.
2. Permission key must follow the pattern: action_resource (e.g., create_product, view_orders).
3. Permission cannot be deleted if roles depend on it.
4. Permission can be deactivated instead of deleted.
5. System must have at least core permissions defined.

---

VALIDATION RULES:
1. Key must not be empty and must not exceed 100 characters.
2. Key must use snake_case only (lowercase letters and underscores).
3. Key must follow pattern: [action]_[resource] or [action]_[resource]_[scope].
4. Description, if provided, must not exceed 500 characters.

---

SECURITY RULES:
1. Permission changes must be audited in audit_logs.
2. Only system administrators can manage permissions.
3. Permission assignment to roles must be logged.
4. Enforcement of permissions must be checked at API layer.

---

PERFORMANCE NOTES:
1. Index on key is critical for permission verification during request handling.
2. Expected very low cardinality (10-50 permissions); caching recommended.
3. Consider loading all permissions into application cache on startup.
4. Permission checks should not require database queries (use cache).

---

FUTURE EXPANSION NOTES:
1. Add permission groups (e.g., product_management, user_management).
2. Add permission inheritance (parent_permission_id).
3. Add resource-specific permissions (e.g., view_product_123).
4. Add time-limited permissions (expires_at).
5. Add permission metadata for UI display (category, icon).
