Table Name: roles

Purpose:
Define business roles that can be assigned to users.

Description:
Represents system roles such as customer, admin, supermarket_owner, staff. Each role has a unique name and optional description. Roles are linked to permissions through a junction table.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| name | TEXT | NO | NULL |
| description | TEXT | YES | NULL |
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
- uq_roles_name: UNIQUE (name)

---

CHECK CONSTRAINTS:
- chk_roles_name_not_empty: name != ''

---

INDEXES:
- idx_roles_name: (name) - for role lookup
- idx_roles_is_active: (is_active) - for filtering active roles

---

RELATIONSHIPS:
PARENT:
- None

CHILD:
- user_roles (many users can have one role)
- role_permissions (one role has many permissions)

---

BUSINESS RULES:
1. Role name must be unique.
2. System must have at least one role defined.
3. Default roles: customer, admin, supermarket_owner.
4. Role cannot be deleted if users are assigned to it.
5. Role can be deactivated (is_active = false) instead of deleted.

---

VALIDATION RULES:
1. Name must not be empty and must not exceed 100 characters.
2. Description, if provided, should not exceed 500 characters.
3. Name should use snake_case for consistency.
4. Name must not contain special characters except underscore.

---

SECURITY RULES:
1. Roles determine access level; changes must be audited.
2. Role deletion or modification must be logged in audit_logs.
3. Only system administrators can manage roles.
4. Role assignment must be logged in audit_logs.

---

PERFORMANCE NOTES:
1. Index on name is critical for role lookup during authentication.
2. is_active index helps filter available roles for assignment.
3. Expected low cardinality (5-20 roles); performance not a concern.
4. Consider caching roles in application memory.

---

FUTURE EXPANSION NOTES:
1. Add role hierarchy (parent_role_id for nested roles).
2. Add role priority or weight for conflict resolution.
3. Add custom role creation by organizations.
4. Add time-limited roles (expires_at for temporary assignments).
5. Add role metadata (color, icon) for UI display.
