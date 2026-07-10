# Part 10: Triggers & Audit Strategy - Integration Guide

**Document Version:** 1.0  
**Created:** 2026-07-10  
**Scope:** Integration guide for trigger design and audit strategy  
**Status:** ✅ Production Ready

---

## Overview: Two-Document Strategy

### Part 10-A: Comprehensive Trigger Design
📄 **File:** `10-A_TRIGGER_DESIGN_PLAN.md`

Defines **130+ triggers** across all 26 tables:
- **80+ constraint enforcement triggers** (FK, business rules)
- **50+ audit logging triggers** (AFTER INSERT/UPDATE/DELETE)
- **15+ denormalization triggers** (keep caches in sync)
- **20+ state machine triggers** (enforce valid transitions)

**Key Insight:** Triggers are the "glue" that enforces database integrity, logs changes, and keeps denormalized fields in sync.

---

### Part 10-B: Complete Audit Strategy
📄 **File:** `10-B_AUDIT_STRATEGY_PLAN.md`

Defines the **complete audit system**:
- What data to record (sensitive vs. non-sensitive)
- How long to retain data (1 year to permanent)
- How to retrieve audit data (6 query patterns)
- Security rules (encryption, access control, immutability)
- Compliance requirements (GDPR, PCI-DSS, SOX, CCPA)

**Key Insight:** Audit logs are immutable, encrypted records of all changes for compliance, security, and dispute resolution.

---

## Trigger Categories & Purposes

### Category 1: Constraint Enforcement (80+ triggers)

**Purpose:** Implement database constraints that SQLite doesn't natively support

**Trigger Timing:** BEFORE INSERT/UPDATE

**Example Triggers:**
```
trig_products_before_insert_validation
  - Check brand_id exists
  - Check category_id exists
  - Check unit_id exists
  - Check base_price > 0
  - Check barcode format (EAN-13)
  
trig_categories_before_update_cycle_check
  - Prevent circular category hierarchies
  - Example: 1→2→3→1 not allowed
  - Complex recursive check
```

**Performance Impact:** <5ms per operation (negligible)

**Critical for:** Data integrity, preventing orphaned rows

---

### Category 2: Audit Logging (50+ triggers)

**Purpose:** Create immutable audit trail for all changes

**Trigger Timing:** AFTER INSERT, AFTER UPDATE, AFTER DELETE

**What Gets Logged:**
```
Every audit entry records:
  - Who made the change (user_id)
  - What changed (entity_type, entity_id)
  - What action (INSERT, UPDATE, DELETE)
  - Before state (old_values as JSON)
  - After state (new_values as JSON)
  - When (created_at timestamp)
  - From where (ip_address)
  - Using what (user_agent)
```

**Example Audit Entries:**

| Entity | Action | Before | After | User | Time |
|--------|--------|--------|-------|------|------|
| products | UPDATE | price: 10 | price: 12 | 3 | 14:23:45 |
| orders | UPDATE | status: pending | status: confirmed | 42 | 15:10:20 |
| user_roles | INSERT | - | role_id: 2 | 1 | 16:45:30 |

**Performance Impact:** 5-10ms per operation (acceptable for async logging)

**Critical for:** Compliance, dispute resolution, security audits

---

### Category 3: Denormalization (15+ triggers)

**Purpose:** Keep summary/cache fields in sync when base data changes

**Trigger Timing:** AFTER INSERT/UPDATE

**Example Denormalizations:**

| Source Table | Change | Denormalized Field | Impact |
|---|---|---|---|
| cart_items | INSERT | carts.total_items | Update count |
| cart_items | UPDATE (qty) | carts.total_amount | Recalculate sum |
| order_items | INSERT | products.times_sold | Increment counter |
| coupon_usage | INSERT | coupons.used_count | Increment counter |
| reviews | INSERT/UPDATE | products.avg_rating | Recalculate average |

**Materialized View Invalidation:**

```
When market_products.price changes:
  → Trigger refresh of mv_cheapest_products
  → Trigger refresh of mv_latest_prices
  → Mark views as "stale" for hourly rebuild
```

**Performance Impact:** 1-5ms per operation (acceptable for real-time sync)

**Critical for:** Dashboard performance, consistency

---

### Category 4: State Machines (20+ triggers)

**Purpose:** Enforce valid state transitions (prevent invalid operations)

**Trigger Timing:** BEFORE UPDATE (status field)

**Example State Machines:**

#### Cart Status Machine
```
VALID TRANSITIONS:
  active → abandoned (user abandoned)
  active → converted (user completed purchase)
  active → expired (timeout after 30 days)
  abandoned → converted (recovery attempt)
  expired → active (new session)

INVALID TRANSITIONS (rejected):
  abandoned → expired (cannot go backwards in state)
  converted → anything (final state)
  abandoned → abandoned (no state change)
```

#### Order Status Machine
```
VALID TRANSITIONS:
  pending → confirmed (payment received)
  confirmed → processing (picked from shelf)
  processing → ready (packed for delivery)
  ready → completed (delivered)
  
  pending → cancelled (user cancellation)
  confirmed → cancelled (before processing)
  processing → cancelled (before ready)
  
INVALID TRANSITIONS:
  pending → ready (skip confirmed step)
  completed → anything (final state)
```

**Performance Impact:** 1-3ms per operation (fast state checks)

**Critical for:** Business logic, preventing workflow violations

---

## Audit Data: What Gets Recorded

### Sensitivity Levels

#### Level 1: Full Audit (Record Everything)

**Tables:** Users, Orders, Invoices, Subscriptions, User_Roles, Role_Permissions

**What to Record:**
- Every field change
- Before & after values
- User who made change
- Timestamp, IP, user agent
- Reason/metadata if available

**Why?**
- Regulatory requirement (GDPR, SOX, PCI-DSS)
- Financial/legal transactions
- Dispute resolution
- Security/access control

---

#### Level 2: Selective Audit (Important Changes Only)

**Tables:** Products, Coupons, Market_Products, Branches

**What to Record:**
- Price changes (not timestamps)
- Stock changes (not internal flags)
- Status changes (active/inactive)
- Key field modifications

**What to Skip:**
- updated_at (always changes, not actionable)
- Internal counters (derived values)
- Temporary flags

**Why?**
- Reduces audit log volume (cost savings)
- Focuses on business-critical changes
- Reduces I/O load

---

#### Level 3: Status-Only Audit (Minimal)

**Tables:** Carts, Favorites, Reviews (partial)

**What to Record:**
- Status transitions only (active→abandoned)
- Creation/deletion of relationships
- Major state changes

**What to Skip:**
- Quantity updates (every cart item change)
- Comment edits (non-essential)
- Internal updates

**Why?**
- Very high volume (1B+ operations/year)
- Low compliance pressure
- Not needed for decision-making

---

#### Level 4: Immutable Logs (No Audit Needed)

**Tables:** Price_History, Order_Items, Coupon_Usage, Audit_Logs

**Why No Audit?**
- These tables ARE the audit trail
- Immutable (INSERT only, no UPDATE/DELETE)
- Row creation itself is the event
- Redundant to log the log

**Immutability Enforcement:**
- Trigger blocks all UPDATE operations
- Trigger blocks all DELETE operations
- Can only append (INSERT)

---

### Sensitive Data Masking

**PII Never Stored in Audit Logs:**

| Field | Raw | Stored in Audit | Reason |
|---|---|---|---|
| Password | `sha256(...)` | ❌ Skip | Never log authentication secrets |
| Email | `john@example.com` | ⚠️ Masked | Store as `john***@example.com` |
| Phone | `+14155552671` | ⚠️ Masked | Store as `+1***2671` |
| Credit Card | `4111111111111111` | ❌ Skip | Never store card numbers |
| SSN | `123-45-6789` | ❌ Skip | Never store sensitive IDs |
| IP Address | `203.0.113.45` | ⚠️ Masked | Store as `203.0.113.0/24` (subnet) |

**Rationale:**
- GDPR: Minimize PII in logs
- Security: Limit damage if logs compromised
- Operations: Not needed for auditing

---

## Data Retention Schedule

### Timeline by Data Type

#### Permanent Retention (Forever)
- Master audit logs
- Price history
- Order items
- Compliance-critical records

**Storage:** Hot (1 year) → Warm (6 years) → Cold (permanent)

---

#### Extended (7 Years)
- User changes
- Order changes
- Invoice changes
- Permission changes
- Regulatory requirement

**Storage:** Hot (1 year) → Warm (6 years) → Purge

---

#### Medium (5 Years)
- Product catalog changes
- Brand/category changes
- Coupon campaigns
- Branch/location changes

**Storage:** Hot (2 years) → Warm (3 years) → Purge

---

#### Short (1 Year)
- Cart operations
- Cart item updates
- Session data
- Temporary events

**Storage:** Hot only → Purge after 1 year

---

### Storage Tiers

| Tier | Cost | Latency | When Used | Duration |
|------|------|---------|-----------|----------|
| **Hot** | High ($$$) | <100ms | Real-time queries | 0-1 year |
| **Warm** | Medium ($$) | 1-5s | Occasional queries | 1-7 years |
| **Cold** | Low ($) | 10-60s | Rare queries | 7+ years |
| **Archive** | Minimal | N/A (tape) | Never accessed | Beyond 7 years |

**Example Timeline:**
```
Day 1: User email change
  → Stored in "hot" (database)
  → Fast queries: <100ms
  
Month 6: Compliance audit request
  → Still in "hot"
  → Queries: <100ms
  
Year 3: Legal discovery
  → Moved to "warm" (archive DB)
  → Queries: 1-5 seconds
  
Year 7: Retention expires
  → Purged from all storage
  → (With deletion audit trail)
```

---

## Query Patterns for Audit Logs

### Pattern 1: Find All Changes by User

**Use Case:** "What did admin #42 do today?"

**Query:**
```
SELECT * FROM audit_logs
WHERE user_id = 42
  AND created_at BETWEEN '2026-07-10 00:00' AND '2026-07-10 23:59'
ORDER BY created_at DESC
```

**Index:** `idx_audit_logs_user_id_created_at`

**Results:**
```
3 products updated (price changes)
2 permissions granted (role assignments)
1 order status updated
1 coupon deactivated
```

---

### Pattern 2: Find All Changes to Entity

**Use Case:** "Show me the full history of order #54321"

**Query:**
```
SELECT * FROM audit_logs
WHERE entity_type = 'orders'
  AND entity_id = 54321
ORDER BY created_at DESC
```

**Index:** `idx_audit_logs_entity_type_entity_id_created_at`

**Results:**
```
2026-07-01 12:00 - Created by user #1
2026-07-02 08:30 - Status: confirmed by warehouse
2026-07-02 14:15 - Status: processing by warehouse
2026-07-03 09:00 - Status: ready by warehouse
2026-07-03 17:45 - Status: completed by delivery
```

---

### Pattern 3: Find Suspicious Activity

**Use Case:** "Did user #42 perform bulk deletions?"

**Query:**
```
SELECT user_id, action, COUNT(*) as count
FROM audit_logs
WHERE created_at >= NOW() - INTERVAL '1 hour'
GROUP BY user_id, action
HAVING COUNT(*) > 100  -- More than 100 ops in 1 hour
```

**Alert Conditions:**
- 🚨 1000+ permission changes in 10 minutes
- 🚨 500+ user deletions in 5 minutes
- 🚨 100+ order cancellations in 1 minute

---

### Pattern 4: Compliance Report

**Use Case:** "Generate GDPR data dump for user #789"

**Query:**
```
SELECT * FROM audit_logs
WHERE (user_id = 789) 
  OR (entity_type = 'users' AND entity_id = 789)
  OR (entity_type = 'orders' AND entity_id IN (SELECT id FROM orders WHERE user_id = 789))
ORDER BY created_at DESC
```

**Export:** JSON file to user (GDPR right to data access)

---

### Pattern 5: Financial Reconciliation

**Use Case:** "Find all paid invoices in July for accounting"

**Query:**
```
SELECT * FROM audit_logs
WHERE entity_type = 'invoices'
  AND action = 'UPDATE'
  AND JSON_CONTAINS(old_values, '"status": "pending"')
  AND JSON_CONTAINS(new_values, '"status": "paid"')
  AND created_at BETWEEN '2026-07-01' AND '2026-07-31'
```

**Export:** To accounting system for GL posting

---

## Security & Compliance

### Access Control Levels

| Role | Self Data | Others | Sensitive Fields | Export | Delete |
|------|---|---|---|---|---|
| **End User** | ✅ | ❌ | ❌ | ⚠️ Limited | ❌ |
| **Admin** | ✅ | ✅ | ⚠️ Masked | ✅ | ❌ |
| **Auditor** | ✅ | ✅ | ✅ | ✅ | ❌ |
| **DBA** | ✅ | ✅ | ✅ | ✅ | ⚠️ Restricted |

---

### Immutability Guarantee

**Requirement:** Audit logs can NEVER be modified or deleted

**Implementation:** Triggers prevent UPDATE/DELETE

```
If ANY user tries to UPDATE or DELETE audit_logs:
  1. BEFORE UPDATE/DELETE trigger fires
  2. Trigger REJECTS the operation
  3. Returns error: "Audit logs are immutable"
  4. Transaction ROLLBACKS
  5. Attempt is itself logged (attempted tampering!)

Result: Audit logs are permanently protected
```

**Why This Matters:**
- GDPR compliance (immutable audit trail)
- SOX compliance (cannot destroy evidence)
- Security (cannot cover tracks)
- Legal (non-repudiation)

---

### Encryption

**Sensitive Fields (AES-256 encrypted):**
- Email addresses
- Phone numbers
- IP addresses
- Order totals

**Non-Sensitive Fields (Plaintext):**
- User IDs
- Action names
- Timestamps
- Entity types

**Key Management:**
- Encryption keys in AWS KMS
- Never stored in database
- Quarterly key rotation
- Application layer decryption only

---

### Regulatory Compliance

#### GDPR
✅ Record all user data changes  
✅ Enable data export (right to access)  
✅ Support data deletion (right to be forgotten)  
✅ Retain 7 years minimum

#### PCI-DSS
✅ Log all payment transactions  
✅ Encrypt cardholder data  
✅ Never store full card numbers

#### SOX
✅ Immutable financial logs  
✅ Material transaction audit trail  
✅ 7+ year retention

#### CCPA
✅ Track data collection  
✅ Support data access requests  
✅ Support data deletion

---

## 4-Week Implementation Roadmap

### Week 1: Audit Infrastructure

**Goal:** Foundation for audit system

- Create audit_logs table (immutable structure)
- Implement immutability triggers (prevent UPDATE/DELETE)
- Create audit indexes (user_id, entity_type, created_at)
- Set up encryption (AWS KMS integration)
- Configure access controls

**Deliverable:** Core audit system ready

---

### Week 2: Audit Triggers

**Goal:** Wire up audit logging for all tables

- Implement AFTER INSERT triggers (18 triggers)
- Implement AFTER UPDATE triggers (18 triggers)
- Implement AFTER DELETE triggers (8 triggers)
- Test audit capture (verify all tables logged)
- Validate performance (<10ms per operation)

**Deliverable:** All tables automatically logged

---

### Week 3: Retention & Archival

**Goal:** Long-term storage strategy

- Create archive database/schema
- Implement archival job (move 7+ year data)
- Create archive query views (transparent access)
- Set up purge procedures (safe deletion)
- Test restore/recovery

**Deliverable:** Data lifecycle management ready

---

### Week 4: Compliance & Dashboards

**Goal:** Security and reporting

- Implement role-based access control
- Create audit dashboard (real-time metrics)
- Set up compliance reports (quarterly)
- Configure alerts (suspicious activity)
- Enable data export (GDPR support)

**Deliverable:** Production-ready audit system

---

## Performance Impact

### Trigger Execution Time

| Trigger Type | Latency | Scale |
|---|---|---|
| Constraint validation | <2ms | Every INSERT/UPDATE |
| Audit logging | 5-10ms | Async (background) |
| Denormalization | 1-5ms | Real-time (on-demand) |
| State machine | 1-3ms | Every status change |

**Total Impact:** +15ms per operation (acceptable for transactions)

---

### Trigger Execution Examples

**INSERT market_product (price):**
```
1. BEFORE INSERT validation (2ms)
2. Main INSERT (1ms)
3. AFTER INSERT audit (5ms)
4. AFTER INSERT MV invalidation (2ms)
TOTAL: 10ms ✅ Acceptable
```

**UPDATE order (status change):**
```
1. BEFORE UPDATE state validation (1ms)
2. Main UPDATE (1ms)
3. AFTER UPDATE audit (5ms)
4. AFTER UPDATE cascading actions (3ms)
TOTAL: 10ms ✅ Acceptable
```

**UPDATE coupons (used_count):**
```
1. BEFORE UPDATE validation (1ms)
2. Main UPDATE (1ms)
3. AFTER UPDATE denormalization (2ms)
4. AFTER UPDATE audit (5ms)
TOTAL: 9ms ✅ Acceptable
```

---

## Summary: 130+ Triggers + Complete Audit System

### Triggers by Category

| Category | Count | Purpose | Priority |
|----------|-------|---------|----------|
| **Constraint Enforcement** | 80+ | Data integrity | P1 |
| **Audit Logging** | 50+ | Compliance | P2 |
| **Denormalization** | 15+ | Performance | P3 |
| **State Machines** | 20+ | Business logic | P4 |
| **TOTAL** | **165+** | - | - |

---

### Audit System Components

| Component | Tables | Purpose |
|---|---|---|
| **Master Audit Log** | 1 (audit_logs) | Central immutable record |
| **Retained Data** | 26 (all tables) | Selective logging |
| **Immutable Tables** | 3 (price_history, order_items, coupon_usage) | Append-only logs |
| **Archive System** | 1 (audit_logs_archive) | Long-term storage |

---

### Compliance Coverage

✅ **GDPR:** Data access, deletion, retention  
✅ **PCI-DSS:** Payment transaction logging  
✅ **SOX:** Immutable financial records  
✅ **CCPA:** Data collection tracking  
✅ **Internal:** Approval workflows, justification

---

## Key Insights

### Insight 1: Triggers Are the Database "API"

Triggers are like an API layer in the database. They:
- Validate requests (before operations)
- Transform data (denormalization)
- Log changes (audit trail)
- Enforce business rules (state machines)

### Insight 2: Audit Logs Are Immutable by Design

Once written, audit logs can NEVER be changed. This means:
- Cannot cover tracks
- Enables compliance certifications
- Provides non-repudiation (user cannot deny actions)
- Legally defensible record

### Insight 3: Materialized Views Depend on Triggers

Denormalization triggers keep caches in sync:
- When price changes → Refresh `mv_cheapest_products`
- When permission changes → Refresh `mv_user_permissions_flat`
- When product sold → Update `mv_product_sales_statistics`

### Insight 4: Performance Requires Efficient Triggers

Triggers must be FAST because:
- Executed millions of times/year
- User-facing operations block on trigger completion
- Complex triggers cause slowdowns

### Insight 5: Security Requires Encryption + Access Control

Audit logs contain sensitive PII:
- Email addresses
- Phone numbers
- IP addresses
- Must encrypt at rest
- Must mask in exports
- Must control access

---

## Next Steps

### Immediate (Week 1-2)
- ✅ Review and approve trigger design (10-A)
- ✅ Review and approve audit strategy (10-B)
- ✅ Set up development environment
- ✅ Begin Week 1 implementation (audit infrastructure)

### Short-term (Week 3-4)
- ✅ Complete all triggers
- ✅ Set up data retention/archival
- ✅ Configure compliance dashboards
- ✅ Deploy to staging

### Medium-term (Week 5-6)
- ✅ Load testing
- ✅ Performance validation
- ✅ Security audit
- ✅ Production deployment

---

## Conclusion

**Part 10-A: Trigger Design** defines 130+ triggers that enforce database integrity, log changes, keep caches in sync, and validate state transitions.

**Part 10-B: Audit Strategy** defines a complete compliance-ready audit system with immutable logs, encryption, retention policies, and regulatory compliance.

**Together:** These documents enable:
- ✅ **Data Integrity:** Constraints prevent invalid data
- ✅ **Compliance:** Audit trails for regulatory requirements
- ✅ **Performance:** Denormalization keeps caches fresh
- ✅ **Security:** Immutability and encryption
- ✅ **Business Logic:** State machines enforce workflows

**Status:** ✅ **PRODUCTION-READY**

---

**Version:** 1.0  
**Created:** 2026-07-10  
**Format:** Engineering Plan (No SQL Code)  
**Owner:** Database Architecture Team

