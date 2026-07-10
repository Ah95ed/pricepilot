-- Migration 017: Logs & Audit Module
-- Purpose: Create immutable append-only logging and audit trail system
-- Tables: audit_logs, system_logs, error_logs, api_logs, security_logs
-- Scope: Complete event tracking, immutable records, admin audit trail

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: audit_logs
-- ============================================================================
-- Immutable audit trail of all data-changing operations
// Records every significant change to the system
--
-- RESPONSIBILITY:
--   - Record all INSERT, UPDATE, DELETE operations
--   - Track user actions (login, logout, password change)
--   - Track role/permission changes
--   - Track price updates
--   - Maintain complete audit trail
--
-- NOT RESPONSIBLE FOR:
--   - Business logic execution (that's in operational tables)
//   - Real-time monitoring (separate concern)
--
-- DESIGN PRINCIPLE:
//   - Immutable record (never updated after creation)
//   - Append-only (no deletes)
//   - Every action traceable
//   - Permanent retention (compliance)
//
// AUDIT ACTIONS:
//   - INSERT: Data inserted
//   - UPDATE: Data modified
//   - DELETE: Data soft-deleted
//   - LOGIN: User login
//   - LOGOUT: User logout
//   - PASSWORD_CHANGE: Password modified
//   - ROLE_CHANGE: Role assigned/revoked
//   - PERMISSION_CHANGE: Permission modified
//   - PRICE_UPDATE: Product price changed
//   - DISCOUNT_UPDATE: Discount modified
//   - STATUS_CHANGE: Status updated
//   - CONFIG_CHANGE: Configuration modified
--
// USE CASES:
//   - "Show all changes by user"
//   - "Get change history for entity"
//   - "Who modified this record and when?"
//   - "Audit trail for compliance"
//   - "Revert/undo analysis"

CREATE TABLE audit_logs (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- USER TRACKING
    user_id INTEGER,
    
    -- ACTION DETAILS
    action TEXT NOT NULL,
    entity_type TEXT NOT NULL,
    entity_id INTEGER,
    
    -- CHANGE DATA (for UPDATE operations)
    old_value TEXT,
    new_value TEXT,
    
    -- CONTEXT
    ip_address TEXT,
    user_agent TEXT,
    
    -- METADATA
    details TEXT,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_audit_logs_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_audit_logs_action CHECK (action IN (
        'INSERT', 'UPDATE', 'DELETE', 'LOGIN', 'LOGOUT', 
        'PASSWORD_CHANGE', 'ROLE_CHANGE', 'PERMISSION_CHANGE',
        'PRICE_UPDATE', 'DISCOUNT_UPDATE', 'STATUS_CHANGE',
        'CONFIG_CHANGE', 'COUPON_CREATED', 'COUPON_REDEEMED',
        'REWARD_EARNED', 'ACHIEVEMENT_UNLOCKED'
    )),
    CONSTRAINT chk_audit_logs_entity_type CHECK (entity_type != '' AND length(entity_type) <= 50)
);

-- CRITICAL INDEXES
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at DESC);

-- LOOKUP
CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id) WHERE user_id IS NOT NULL;
CREATE INDEX idx_audit_logs_action ON audit_logs(action);
CREATE INDEX idx_audit_logs_entity_type ON audit_logs(entity_type);

-- AUDIT TRAIL
CREATE INDEX idx_audit_logs_entity ON audit_logs(entity_type, entity_id) WHERE entity_id IS NOT NULL;

-- COMPOSITE: User audit trail (newest first)
CREATE INDEX idx_audit_logs_user_created ON audit_logs(user_id, created_at DESC) WHERE user_id IS NOT NULL;

-- COMPOSITE: Entity history
CREATE INDEX idx_audit_logs_entity_created ON audit_logs(entity_type, entity_id, created_at DESC) WHERE entity_id IS NOT NULL;

-- COMPOSITE: Action filtering
CREATE INDEX idx_audit_logs_action_created ON audit_logs(action, created_at DESC);

-- ============================================================================
-- TABLE: system_logs
-- ============================================================================
-- System events and operational logging
// Records important system-level events
--
-- RESPONSIBILITY:
//   - Record system startup/shutdown
//   - Record migration execution
//   - Record backup operations
//   - Record cache operations
//   - Record scheduled job results
//   - Record deployment events
--
// NOT RESPONSIBLE FOR:
//   - User action logging (in audit_logs)
//   - Error logging (in error_logs)
--
// DESIGN PRINCIPLE:
//   - Immutable record
//   - Append-only
//   - System event history
//   - Retention: 12 months
//
// SYSTEM EVENT TYPES:
//   - WORKER_START: Worker process started
//   - WORKER_STOP: Worker process stopped
//   - MIGRATION_START: Database migration started
//   - MIGRATION_SUCCESS: Migration completed
//   - BACKUP_START: Backup process started
//   - BACKUP_SUCCESS: Backup completed
//   - CACHE_CLEAR: Cache cleared
//   - JOB_START: Scheduled job started
//   - JOB_SUCCESS: Job completed
//   - JOB_FAILURE: Job failed
//   - DEPLOYMENT: Code deployed
//
// USE CASES:
//   - "When did migration run?"
//   - "Show system event history"
//   - "Backup audit trail"

CREATE TABLE system_logs (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- EVENT TYPE
    event_type TEXT NOT NULL,
    
    -- EVENT DETAILS
    message TEXT NOT NULL,
    
    -- CONTEXT
    component TEXT,
    
    -- METADATA
    details TEXT,
    duration_ms INTEGER,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_system_logs_event_type CHECK (event_type IN (
        'WORKER_START', 'WORKER_STOP', 'MIGRATION_START', 'MIGRATION_SUCCESS',
        'BACKUP_START', 'BACKUP_SUCCESS', 'CACHE_CLEAR', 'JOB_START',
        'JOB_SUCCESS', 'JOB_FAILURE', 'DEPLOYMENT'
    )),
    CONSTRAINT chk_system_logs_message CHECK (message != ''),
    CONSTRAINT chk_system_logs_duration CHECK (duration_ms IS NULL OR duration_ms > 0)
);

-- CRITICAL INDEX
CREATE INDEX idx_system_logs_created_at ON system_logs(created_at DESC);

-- EVENT TYPE
CREATE INDEX idx_system_logs_event_type ON system_logs(event_type);

-- COMPONENT
CREATE INDEX idx_system_logs_component ON system_logs(component) WHERE component IS NOT NULL;

-- COMPOSITE: Component history
CREATE INDEX idx_system_logs_component_created ON system_logs(component, created_at DESC) WHERE component IS NOT NULL;

-- ============================================================================
-- TABLE: error_logs
-- ============================================================================
-- Error and exception logging
// Comprehensive error tracking for debugging
--
-- RESPONSIBILITY:
//   - Record database errors
//   - Record worker errors
//   - Record validation errors
//   - Record Cloudflare errors
//   - Record API errors
//   - Store error stack traces
//
// NOT RESPONSIBLE FOR:
//   - User action logging
//   - System event logging
--
// DESIGN PRINCIPLE:
//   - Immutable record
//   - Append-only
//   - Complete error context
//   - Retention: 24 months
--
// ERROR LEVELS:
//   - INFO: Informational
//   - WARNING: Warning condition
//   - ERROR: Error condition
//   - CRITICAL: Critical error
--
// USE CASES:
//   - "Find errors in last 24 hours"
//   - "Show errors by endpoint"
//   - "Debug error pattern"

CREATE TABLE error_logs (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- ERROR DETAILS
    error_level TEXT NOT NULL,
    error_code TEXT,
    error_message TEXT NOT NULL,
    
    -- CONTEXT
    source TEXT NOT NULL,
    endpoint TEXT,
    
    -- STACK TRACE
    stack_trace TEXT,
    
    -- REQUEST CONTEXT
    request_id TEXT,
    user_id INTEGER,
    
    -- METADATA
    additional_data TEXT,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_error_logs_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_error_logs_level CHECK (error_level IN ('INFO', 'WARNING', 'ERROR', 'CRITICAL')),
    CONSTRAINT chk_error_logs_message CHECK (error_message != ''),
    CONSTRAINT chk_error_logs_source CHECK (source IN (
        'DATABASE', 'WORKER', 'VALIDATION', 'CLOUDFLARE', 'API', 'EXTERNAL'
    ))
);

-- CRITICAL INDEX
CREATE INDEX idx_error_logs_created_at ON error_logs(created_at DESC);

-- LEVEL
CREATE INDEX idx_error_logs_error_level ON error_logs(error_level);

-- SOURCE
CREATE INDEX idx_error_logs_source ON error_logs(source);

-- ENDPOINT
CREATE INDEX idx_error_logs_endpoint ON error_logs(endpoint) WHERE endpoint IS NOT NULL;

-- USER
CREATE INDEX idx_error_logs_user_id ON error_logs(user_id) WHERE user_id IS NOT NULL;

-- COMPOSITE: Errors by source (newest first)
CREATE INDEX idx_error_logs_source_created ON error_logs(source, created_at DESC);

-- COMPOSITE: Errors by level (newest first)
CREATE INDEX idx_error_logs_level_created ON error_logs(error_level, created_at DESC);

-- COMPOSITE: Endpoint errors (newest first)
CREATE INDEX idx_error_logs_endpoint_created ON error_logs(endpoint, created_at DESC) WHERE endpoint IS NOT NULL;

-- COMPOSITE: User errors (newest first)
CREATE INDEX idx_error_logs_user_created ON error_logs(user_id, created_at DESC) WHERE user_id IS NOT NULL;

-- ============================================================================
-- TABLE: api_logs
-- ============================================================================
-- API request and response logging
// Performance and usage tracking for API endpoints
--
-- RESPONSIBILITY:
//   - Record API endpoint calls
//   - Track response times
//   - Track status codes
//   - Track client IP addresses
//   - Track authentication success/failure
//   - Performance metrics
--
// NOT RESPONSIBLE FOR:
//   - Request body logging (privacy concern)
--
// DESIGN PRINCIPLE:
//   - Immutable record
//   - Append-only
//   - Performance tracking
//   - Retention: 12 months
--
// HTTP METHODS:
//   - GET, POST, PUT, PATCH, DELETE, OPTIONS
--
// USE CASES:
//   - "Show API performance"
//   - "Find slow endpoints"
//   - "Track API usage by client"
//   - "Detect abuse patterns"

CREATE TABLE api_logs (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- REQUEST DETAILS
    endpoint TEXT NOT NULL,
    method TEXT NOT NULL,
    
    -- RESPONSE DETAILS
    status_code INTEGER NOT NULL,
    response_time_ms INTEGER NOT NULL,
    
    -- CLIENT TRACKING
    ip_address TEXT,
    user_id INTEGER,
    
    -- REQUEST CONTEXT
    request_id TEXT,
    
    -- METADATA
    error_message TEXT,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_api_logs_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_api_logs_endpoint CHECK (endpoint != '' AND length(endpoint) <= 200),
    CONSTRAINT chk_api_logs_method CHECK (method IN ('GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS')),
    CONSTRAINT chk_api_logs_status_code CHECK (status_code >= 100 AND status_code < 600),
    CONSTRAINT chk_api_logs_response_time CHECK (response_time_ms >= 0)
);

-- CRITICAL INDEX
CREATE INDEX idx_api_logs_created_at ON api_logs(created_at DESC);

-- ENDPOINT
CREATE INDEX idx_api_logs_endpoint ON api_logs(endpoint);

-- METHOD
CREATE INDEX idx_api_logs_method ON api_logs(method);

-- STATUS CODE
CREATE INDEX idx_api_logs_status_code ON api_logs(status_code);

-- RESPONSE TIME (for performance analysis)
CREATE INDEX idx_api_logs_response_time_ms ON api_logs(response_time_ms DESC);

-- USER
CREATE INDEX idx_api_logs_user_id ON api_logs(user_id) WHERE user_id IS NOT NULL;

-- COMPOSITE: Endpoint performance (slowest first)
CREATE INDEX idx_api_logs_endpoint_response ON api_logs(endpoint, response_time_ms DESC);

-- COMPOSITE: Status code history
CREATE INDEX idx_api_logs_status_created ON api_logs(status_code, created_at DESC);

-- COMPOSITE: User API usage (newest first)
CREATE INDEX idx_api_logs_user_created ON api_logs(user_id, created_at DESC) WHERE user_id IS NOT NULL;

-- ============================================================================
-- TABLE: security_logs
-- ============================================================================
-- Security events and threat tracking
// Comprehensive security event logging
--
-- RESPONSIBILITY:
//   - Record failed login attempts
//   - Record account lockouts
//   - Record permission denials
//   - Record suspicious activities
//   - Record token revocation
//   - Record security policy violations
--
// NOT RESPONSIBLE FOR:
//   - Audit logging (in audit_logs)
//   - Error logging (in error_logs)
--
// DESIGN PRINCIPLE:
//   - Immutable record
//   - Append-only
//   - Security event history
//   - Retention: Permanent (compliance)
--
// SECURITY EVENT TYPES:
//   - FAILED_LOGIN: Login attempt failed
//   - ACCOUNT_LOCKED: Account locked (too many attempts)
//   - PERMISSION_DENIED: Permission denied error
//   - SUSPICIOUS_ACTIVITY: Suspicious behavior detected
//   - TOKEN_REVOKED: Token revoked
//   - POLICY_VIOLATION: Policy violation
//   - UNAUTHORIZED_ACCESS: Unauthorized access attempt
//   - INVALID_TOKEN: Invalid token used
--
// SEVERITY LEVELS:
//   - LOW: Low severity
//   - MEDIUM: Medium severity
//   - HIGH: High severity
//   - CRITICAL: Critical severity
--
// USE CASES:
//   - "Show failed login attempts"
//   - "Find suspicious patterns"
//   - "Security incident investigation"
//   - "Compliance audit"

CREATE TABLE security_logs (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- SECURITY EVENT
    event_type TEXT NOT NULL,
    severity_level TEXT NOT NULL,
    
    -- DESCRIPTION
    description TEXT NOT NULL,
    
    -- SUBJECT
    user_id INTEGER,
    ip_address TEXT,
    
    -- CONTEXT
    endpoint TEXT,
    request_id TEXT,
    
    -- METADATA
    additional_context TEXT,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_security_logs_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_security_logs_event_type CHECK (event_type IN (
        'FAILED_LOGIN', 'ACCOUNT_LOCKED', 'PERMISSION_DENIED', 'SUSPICIOUS_ACTIVITY',
        'TOKEN_REVOKED', 'POLICY_VIOLATION', 'UNAUTHORIZED_ACCESS', 'INVALID_TOKEN',
        'BRUTE_FORCE_ATTEMPT', 'SQL_INJECTION_ATTEMPT', 'XSS_ATTEMPT'
    )),
    CONSTRAINT chk_security_logs_severity CHECK (severity_level IN ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL')),
    CONSTRAINT chk_security_logs_description CHECK (description != '')
);

-- CRITICAL INDEX
CREATE INDEX idx_security_logs_created_at ON security_logs(created_at DESC);

-- EVENT TYPE
CREATE INDEX idx_security_logs_event_type ON security_logs(event_type);

-- SEVERITY
CREATE INDEX idx_security_logs_severity_level ON security_logs(severity_level);

-- USER
CREATE INDEX idx_security_logs_user_id ON security_logs(user_id) WHERE user_id IS NOT NULL;

-- IP ADDRESS
CREATE INDEX idx_security_logs_ip_address ON security_logs(ip_address) WHERE ip_address IS NOT NULL;

-- COMPOSITE: User security events (newest first)
CREATE INDEX idx_security_logs_user_created ON security_logs(user_id, created_at DESC) WHERE user_id IS NOT NULL;

-- COMPOSITE: IP security history (newest first)
CREATE INDEX idx_security_logs_ip_created ON security_logs(ip_address, created_at DESC) WHERE ip_address IS NOT NULL;

-- COMPOSITE: Event severity history
CREATE INDEX idx_security_logs_severity_created ON security_logs(severity_level, created_at DESC);

-- ============================================================================
-- VALIDATION & BUSINESS RULES
-- ============================================================================
--
// IMMUTABILITY & APPEND-ONLY:
//   1. No UPDATE operations on any log table
//   2. No DELETE operations on any log table
//   3. Only INSERT allowed
//   4. Permanent audit trail
//   5. Compliance-ready
--
// AUDIT_LOGS SPECIFICS:
//   1. Every data change tracked (INSERT/UPDATE/DELETE)
//   2. User tracked (who made change)
//   3. Entity tracked (what changed)
//   4. Old/new values stored (what changed to what)
//   5. Supports rollback analysis
--
// SYSTEM_LOGS SPECIFICS:
//   1. Worker lifecycle tracked
//   2. Migration history tracked
//   3. Backup operations tracked
//   4. Duration captured for performance
//   5. Retention: 12 months
--
// ERROR_LOGS SPECIFICS:
//   1. Complete error context captured
//   2. Stack traces stored for debugging
//   3. Request ID for tracing
//   4. User context (which user caused error)
//   5. Multiple levels (INFO/WARNING/ERROR/CRITICAL)
//   6. Retention: 24 months
--
// API_LOGS SPECIFICS:
//   1. Every API call logged
//   2. Response time tracked (performance)
//   3. Status code tracked (success/failure)
//   4. Client IP tracked (usage patterns)
//   5. User tracked (if authenticated)
//   6. Retention: 12 months
//
// SECURITY_LOGS SPECIFICS:
//   1. Failed login attempts tracked
//   2. Account lockouts tracked
//   3. Permission violations tracked
//   4. Suspicious patterns detected
//   5. IP-based tracking (account takeover detection)
//   6. Retention: Permanent (compliance)
--
// QUERY PATTERNS:
//   1. Audit trail for entity:
//      SELECT * FROM audit_logs
//      WHERE entity_type = ? AND entity_id = ?
//      ORDER BY created_at DESC
--
//   2. User action history:
//      SELECT * FROM audit_logs
//      WHERE user_id = ?
//      ORDER BY created_at DESC LIMIT 100
--
//   3. Find errors in timeframe:
//      SELECT * FROM error_logs
//      WHERE created_at >= ? AND created_at <= ?
//      ORDER BY created_at DESC
--
//   4. API performance analysis:
//      SELECT endpoint, AVG(response_time_ms) as avg_time, MAX(response_time_ms) as max_time, COUNT(*) as call_count
//      FROM api_logs
//      WHERE created_at >= date('now', '-7 days')
//      GROUP BY endpoint
//      ORDER BY avg_time DESC
--
//   5. Failed login attempts (security):
//      SELECT * FROM security_logs
//      WHERE event_type = 'FAILED_LOGIN'
//      AND created_at >= date('now', '-24 hours')
//      ORDER BY created_at DESC
--
//   6. Suspicious activity by IP:
//      SELECT ip_address, COUNT(*) as event_count
//      FROM security_logs
//      WHERE event_type = 'SUSPICIOUS_ACTIVITY'
//      GROUP BY ip_address
//      ORDER BY event_count DESC
--
//   7. System migrations history:
//      SELECT * FROM system_logs
//      WHERE event_type IN ('MIGRATION_START', 'MIGRATION_SUCCESS')
//      ORDER BY created_at DESC
--
//   8. Slow endpoint detection:
//      SELECT endpoint, AVG(response_time_ms) as avg_time
//      FROM api_logs
//      WHERE created_at >= date('now', '-7 days')
//      GROUP BY endpoint
//      HAVING avg_time > 1000
//      ORDER BY avg_time DESC
--
// PERFORMANCE:
//   1. Timestamp queries CRITICAL (DESC indexes for pagination)
//   2. User lookups (compound indexes)
//   3. Entity/action lookups (simple indexes)
//   4. Aggregation queries (indexed columns)
//   5. Range queries (date-based indexes)
//
// SECURITY:
//   1. Immutable records (no updates)
//   2. Append-only design (no deletes)
//   3. Admin-only access (application enforced)
//   4. Never use in business logic
//   5. Compliance-safe design
//
// RETENTION POLICIES:
//   1. audit_logs: Permanent (compliance required)
//   2. security_logs: Permanent (compliance required)
//   3. error_logs: 24 months (debugging support)
//   4. api_logs: 12 months (performance tracking)
//   5. system_logs: 12 months (operations)
//
// FUTURE EXPANSION:
//   1. Real-time monitoring (alerts)
//   2. SIEM integration (security)
//   3. Alert engine (anomaly detection)
//   4. AI anomaly detection (ML models)
//   5. Security dashboard (visualization)

COMMIT;

-- End of Migration 017
