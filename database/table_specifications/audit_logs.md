Table Name: audit_logs

Purpose:
Store comprehensive audit trail of all system events.

Description:
Immutable append-only log of all important system actions. Tracks who did what, when, and to which entity. Critical for security and compliance.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| user_id | INTEGER | YES | NULL |
| entity_type | TEXT | NO | NULL |
| entity_id | INTEGER | YES | NULL |
| action | TEXT | NO | NULL |
| old_values | TEXT | YES | NULL |
| new_values | TEXT | YES | NULL |
| metadata | TEXT | YES | NULL |
| ip_address | TEXT | YES | NULL |
| user_agent | TEXT | YES | NULL |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_audit_logs_user: user_id REFERENCES users(id) ON DELETE SET NULL

---

UNIQUE CONSTRAINTS:
None

---

CHECK CONSTRAINTS:
- chk_audit_logs_entity_type_not_empty: entity_type != ''
- chk_audit_logs_action_not_empty: action != ''

---

INDEXES:
- idx_audit_logs_user_id: (user_id) - for user's actions
- idx_audit_logs_entity: (entity_type, entity_id) - for entity change history (CRITICAL)
- idx_audit_logs_action: (action) - for action-specific queries
- idx_audit_logs_created_at: (created_at) - for time-range queries (CRITICAL)
- idx_audit_logs_user_created: (user_id, created_at) - for user's recent actions

---

RELATIONSHIPS:
PARENT:
- users (optional, system actions may not have user_id)

CHILD:
- None (immutable log)

---

BUSINESS RULES:
1. Audit log is immutable; records cannot be modified or deleted.
2. Every important system action must be logged.
3. User_id is null for system-initiated actions.
4. Entity_type and entity_id identify which record was affected.
5. Action describes what operation was performed.
6. Old_values and new_values capture before/after state (optional).

---

VALIDATION RULES:
1. User_id, if provided, must reference an existing user.
2. Entity_type must not be empty.
3. Action must not be empty.
4. Entity_id, if provided, should be positive.

---

SECURITY RULES:
1. Audit logs are immutable and should not be user-modifiable.
2. Only administrators can query audit logs.
3. Should not expose sensitive data in old_values/new_values.
4. Passwords, API keys, etc. should not be logged.
5. IP address and user agent should be logged for security analysis.

---

PERFORMANCE NOTES:
1. APPEND-ONLY table; very high insert rate.
2. Composite index (entity_type, entity_id) is CRITICAL for entity history.
3. Index on created_at is CRITICAL for time-range queries.
4. When records exceed 100M, partition by created_at (monthly/yearly).
5. Archive very old records (>2 years) to separate storage.
6. Consider querying from archive for historical analysis.

---

FUTURE EXPANSION NOTES:
1. Add event_id for correlation of related events.
2. Add severity_level for event classification.
3. Add system_component for module/service identification.
4. Add correlation_id for tracing distributed requests.
5. Add request_id for linking to HTTP requests.
6. Add affected_user_ids for multi-user operations.
7. Add automatic_or_manual flag.
