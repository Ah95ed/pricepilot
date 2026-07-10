# Part 10-B: Complete Audit Strategy

**Document Version:** 1.0  
**Created:** 2026-07-10  
**Scope:** Comprehensive audit system design for PricePilot database  
**Format:** Engineering Analysis (No SQL code)  
**Status:** ✅ Production Ready

---

## Executive Summary

This document defines a complete audit strategy for PricePilot covering:

- ✅ **Which tables need audit trails** (26 tables analyzed)
- ✅ **What data to record** (sensitive fields vs. PII considerations)
- ✅ **How long to retain audit data** (retention policies by data type)
- ✅ **How to retrieve audit data** (search & reporting methods)
- ✅ **Security rules** (access control, encryption, immutability)
- ✅ **Compliance requirements** (GDPR, data privacy, regulatory)

---

## Part 1: Audit Scope Analysis

### All 26 Tables: Audit Requirements

| Table | Audit? | Reason | Retention | Sensitivity |
|-------|--------|--------|-----------|-------------|
| **001 - Roles** | ✅ YES | RBAC changes, compliance | 7 years | Medium |
| **002 - Permissions** | ✅ YES | Permission grants/revokes | 7 years | Medium |
| **003 - Users** | ✅ YES | **Sensitive**, authentication changes | 7 years | **HIGH** |
| **005 - Categories** | ✅ YES | Catalog structure changes | 5 years | Low |
| **006 - Brands** | ✅ YES | Catalog changes | 5 years | Low |
| **007 - Units** | ✅ YES | Measurement definitions | 5 years | Low |
| **008 - Products** | ✅ YES | Inventory/pricing changes | 5 years | Low |
| **009 - Supermarkets** | ✅ YES | Org structure | 7 years | Low |
| **010 - Branches** | ✅ YES | Location changes | 5 years | Low |
| **011 - User_Roles** | ✅ YES | **CRITICAL**, permission changes | 7 years | **CRITICAL** |
| **012 - Role_Permissions** | ✅ YES | **CRITICAL**, access changes | 7 years | **CRITICAL** |
| **013 - Market_Products** | ✅ YES | Pricing, stock, availability | 5 years | Medium |
| **014 - Price_History** | ✅ YES | **Immutable**, full history | ∞ Permanent | Medium |
| **015 - Carts** | ⚠️ PARTIAL | Status changes only (abandoned→converted) | 1 year | Low |
| **016 - Cart_Items** | ⚠️ PARTIAL | Only track removals/modifications | 1 year | Low |
| **017 - Orders** | ✅ YES | **CRITICAL**, all changes + reconciliation | 7 years | **HIGH** |
| **018 - Order_Items** | ✅ YES | **Immutable**, full history | 7 years | **HIGH** |
| **019 - Favorites** | ⚠️ PARTIAL | Only sensitive queries (if any) | 1 year | Low |
| **020 - Subscription_Plans** | ✅ YES | Pricing & feature changes | 7 years | Medium |
| **021 - Subscriptions** | ✅ YES | Renewal, cancellation, status | 7 years | **HIGH** |
| **022 - Invoices** | ✅ YES | **CRITICAL**, billing reconciliation | 7 years | **CRITICAL** |
| **023 - Coupons** | ✅ YES | Marketing campaigns, usage | 5 years | Medium |
| **024 - Coupon_Usage** | ✅ YES | **Immutable**, full log | 7 years | Medium |
| **025 - Reviews** | ✅ YES | Moderation, rating changes | 5 years | Low |
| **026 - Audit_Logs** | ✅ YES | **Master log**, immutable | ∞ Permanent | **CRITICAL** |

---

## Part 2: Audit Log Structure

### Master Audit Log Table (026 - audit_logs)

The `audit_logs` table serves as the central immutable audit trail for all changes.

#### Audit Log Columns (Design Pattern)

```
Column Name          | Type         | Purpose                              | Indexed?
─────────────────────┼──────────────┼──────────────────────────────────────┼──────────
id                   | BIGINT PK    | Unique log entry identifier          | ✅ YES (PK)
user_id              | INT FK       | Who made the change?                 | ✅ YES
entity_type          | VARCHAR(50)  | Which table? (products, orders, etc) | ✅ YES
entity_id            | INT          | Which row in that table?             | ✅ YES
action               | VARCHAR(50)  | What happened? (CREATE, UPDATE, etc) | ✅ YES
old_values           | JSON         | Before state (field changes only)    | ❌ NO (large)
new_values           | JSON         | After state (field changes only)     | ❌ NO (large)
metadata             | JSON         | Additional context (reason, note)    | ❌ NO (optional)
ip_address           | VARCHAR(45)  | Source IP (IPv4/IPv6)                | ✅ YES
user_agent           | TEXT         | Browser/app identifier               | ❌ NO (search rare)
created_at           | TIMESTAMP    | When did this happen?                | ✅ YES (immutable)
```

#### Example Audit Log Entries

**Example 1: User Email Change**
```
user_id: 42
entity_type: "users"
entity_id: 789
action: "UPDATE"
old_values: {"email": "john@example.com", "updated_at": "2026-01-15"}
new_values: {"email": "newemail@example.com", "updated_at": "2026-07-10"}
metadata: {"reason": "User requested", "verification_sent": true}
ip_address: "192.168.1.1"
created_at: "2026-07-10 14:23:45"
```

**Example 2: Permission Grant**
```
user_id: 5 (admin)
entity_type: "role_permissions"
entity_id: 120
action: "INSERT"
old_values: {}
new_values: {"role_id": 2, "permission_id": 15}
metadata: {"reason": "Promoted to moderator"}
ip_address: "203.0.113.45"
created_at: "2026-07-10 09:15:30"
```

**Example 3: Order Status Change**
```
user_id: 10 (warehouse)
entity_type: "orders"
entity_id: 54321
action: "UPDATE"
old_values: {"status": "confirmed", "updated_at": "2026-07-09"}
new_values: {"status": "processing", "updated_at": "2026-07-10"}
metadata: {"reason": "Picked from shelf", "warehouse_code": "WH-03"}
ip_address: "10.0.0.15"
created_at: "2026-07-10 16:42:10"
```

---

## Part 3: What Data to Record

### Audit Logging Strategy by Table

#### Category 1: Full Audit (All Changes)

These tables: Record **EVERY field change** for compliance and audit purposes.

**Tables:** Users, User_Roles, Role_Permissions, Orders, Subscriptions, Invoices

**What to Record:**
- Before value (old_values)
- After value (new_values)
- User who made change
- IP address & user agent
- Timestamp
- Action type (INSERT, UPDATE, DELETE)
- Reason/metadata if available

**Example:**
```
UPDATE users SET email=?, phone=?, is_verified=? WHERE id=?
  
Audit Records:
  1. old_values: {email: old_email}
     new_values: {email: new_email}
  2. old_values: {phone: old_phone}
     new_values: {phone: new_phone}
  3. old_values: {is_verified: false}
     new_values: {is_verified: true}
```

**Rationale:**
- User changes affect permissions & authentication
- Order changes for payment/fulfillment reconciliation
- Subscription changes for billing disputes
- Compliance requirement for sensitive data

---

#### Category 2: Sensitive Fields Only

These tables: Record **ONLY important field changes** (not all columns).

**Tables:** Products, Coupons, Subscriptions, Invoices

**Fields to Record:**
- Products: price changes, stock changes, is_active changes
- Coupons: discount_value, end_date, is_active, used_count
- Subscriptions: status, renewal_date, plan_id changes
- Invoices: status changes (pending→paid), amount corrections

**Fields to SKIP:**
- Last updated timestamp (always changes, not actionable)
- Internal flags (rarely important)
- Derived/calculated fields (recalculated on read)

**Rationale:**
- Reduces audit log volume (fewer redundant entries)
- Focuses on business-critical changes
- Reduces JSON payload size (faster writes)

---

#### Category 3: Append-Only No Audit Needed

These tables: **NO audit triggers** (the table IS the audit trail).

**Tables:** Price_History, Order_Items, Coupon_Usage, Audit_Logs themselves

**Why?**
- These tables are **immutable** (INSERT only, no UPDATE/DELETE)
- The row creation itself IS the audit event
- Recording "audit of the audit log" is redundant
- These tables are protected by immutability triggers

**Immutability Enforcement:**
- Prevent UPDATE operations (always rejected)
- Prevent DELETE operations (always rejected)
- Only INSERT allowed (append-only)

---

#### Category 4: Partial Audit (Status Only)

These tables: Record **ONLY status/state changes**, not every field.

**Tables:** Carts, Orders, Cart_Items (partial), Favorites (partial)

**What to Record:**
- Carts: status transitions (active→abandoned, abandoned→converted)
- Orders: status transitions (pending→confirmed→processing→ready→completed)
- Cart_Items: Only track removals (DELETE operations)
- Favorites: Only track adds/removes (significant for recommendation debugging)

**Why Partial?**
- Volume reduction (carts have 100M+ entries)
- Focus on important state changes
- Real-time queries don't need every quantity update

---

### Sensitive Data Masking in Audit Logs

#### PII (Personally Identifiable Information)

**Never store in old_values/new_values:**

| Data | Treatment | Example |
|------|-----------|---------|
| Password Hash | Skip completely | Don't record password_hash changes |
| Full Email | Record domain only or hash | `john***@example.com` or `[SHA256]` |
| Full Phone | Record last 4 digits only | `+1****567890` |
| IP Address | Store separately, anonymize after 90 days | `203.0.113.0/24` (subnet only) |
| Credit Card | Never store, log "CARD_UPDATED" only | No actual card numbers |
| SSN/Tax ID | Never store, log "ID_UPDATED" only | No sensitive IDs |

**Rationale:**
- GDPR compliance (minimize PII in logs)
- Data breach containment (if logs are compromised, no secrets exposed)
- Operational requirement (audit logs not needed for passwords)

---

#### Data Classification

| Classification | Storage | Encryption | Who Can Access | Retention |
|---|---|---|---|---|
| **Public** | Plain text | No | Anyone | 5 years |
| **Internal** | Plain text | App-level only | Employees | 7 years |
| **Confidential** | Encrypted field | Yes (AES-256) | Admins only | 7 years |
| **Secret** | Never stored | N/A | N/A | N/A |

**Examples:**
- **Public:** Product names, categories, branch addresses
- **Internal:** User IDs, role assignments, order statuses
- **Confidential:** User emails, phone numbers, IP addresses, order totals
- **Secret:** Passwords, API keys, encryption keys

---

## Part 4: Data Retention Policies

### Retention Schedule by Data Sensitivity

#### Policy 1: Permanent Retention (∞)

**Tables/Logs:** audit_logs master table, price_history, order_items

**Retention:** Forever (never delete)

**Rationale:**
- Compliance requirement (cannot destroy evidence)
- Historical analysis (multi-year trends)
- Dispute resolution (can reference from years ago)

**Implementation:**
- Archive to cold storage (rarely accessed)
- Query via historical views/reports
- No automatic deletion

---

#### Policy 2: Extended Retention (7 Years)

**Tables/Data:**
- User changes (authentication, permissions)
- Order changes (payments, fulfillment)
- Subscription changes (billing disputes)
- Permission/Role changes (security audits)
- Invoice changes (tax/accounting)
- Audit logs summary

**Retention Rationale:**
- Regulatory (GDPR, tax, payment card industry)
- Dispute resolution window (up to 6+ years possible)
- Compliance audit trail (regulators ask for this)

**Archival Strategy:**
- Keep in "hot" storage (live DB) for 1 year
- Move to "warm" storage (archives) for years 2-7
- Query via archive server (slower but accessible)
- Purge after 7 years (with audit trail of deletion)

---

#### Policy 3: Medium Retention (5 Years)

**Tables/Data:**
- Product catalog changes
- Brand/category/unit changes
- Coupon campaigns
- Branch changes
- Review moderation

**Retention Rationale:**
- Operational history
- Historical product analysis
- Coupon performance tracking
- Less regulatory pressure than payments

**Archival Strategy:**
- 2 years live, 3 years archived
- Purge after 5 years

---

#### Policy 4: Short Retention (1 Year)

**Tables/Data:**
- Cart abandonment logs
- Cart item changes
- Favorite list modifications
- Temporary session data

**Retention Rationale:**
- High volume (1B+ cart operations/year)
- Low compliance requirement
- Real-time marketing use (1 year for campaigns)
- After 1 year, not useful for decision-making

**Archival Strategy:**
- Delete automatically after 1 year
- Before deletion: Run analysis & aggregate to analytics tables
- Example: Cart abandonment rate by user cohort (keep aggregated, purge raw)

---

### Retention Timeline Example

```
Timeline for a User Profile Change (email update):

Day 0 (Today): UPDATE users SET email=new_email
  → Create audit log entry
  → Status: LIVE (in audit_logs table, hot storage)
  
Day 30: Review via audit dashboard
  → Accessible instantly
  
Year 1: Used for compliance audit
  → Still in hot storage (frequent queries)
  
Year 3: Tax/regulatory inquiry
  → Move to warm storage (archived database)
  → Query slower but still available
  
Year 7: Retention expires
  → Purge from storage (with deletion audit trail)
  → Cannot recover
```

---

## Part 5: Data Retrieval Methods

### Query Pattern 1: Find All Changes by User

**Use Case:** "What did admin user #42 do on July 10?"

```
Retrieve from audit_logs WHERE:
  - user_id = 42
  - created_at BETWEEN '2026-07-10 00:00' AND '2026-07-10 23:59'
  - ORDER BY created_at DESC
  
Result: All changes made by this user on that day
  ├─ Updated 3 products
  ├─ Granted 2 permissions
  ├─ Changed 1 order status
  └─ Deactivated 1 coupon
```

**Index Required:** `idx_audit_logs_user_id_created_at` (composite)

---

### Query Pattern 2: Find All Changes to Entity

**Use Case:** "Show me every change to product #5678"

```
Retrieve from audit_logs WHERE:
  - entity_type = 'products'
  - entity_id = 5678
  - ORDER BY created_at DESC
  
Result: Full history of this product
  ├─ 2026-01-15: Created by user #1
  ├─ 2026-02-20: Price changed $10→$12 by user #3
  ├─ 2026-03-10: Stock changed 100→80 by user #2
  ├─ 2026-05-05: Deactivated by user #4
  └─ 2026-07-01: Reactivated by user #1
```

**Index Required:** `idx_audit_logs_entity_type_entity_id_created_at` (composite)

---

### Query Pattern 3: Find Changes by Action Type

**Use Case:** "Show me all permission grants in July"

```
Retrieve from audit_logs WHERE:
  - action = 'INSERT'
  - entity_type = 'role_permissions'
  - created_at BETWEEN '2026-07-01 00:00' AND '2026-07-31 23:59'
  - ORDER BY created_at DESC
  
Result: All new permissions granted
  ├─ July 2: role #2 granted permission #15 (moderator)
  ├─ July 5: role #3 granted permission #8 (editor)
  ├─ July 10: role #2 granted permission #20 (analytics)
  └─ July 25: role #1 granted permission #10 (admin)
```

**Index Required:** `idx_audit_logs_action_entity_type_created_at` (composite)

---

### Query Pattern 4: Find Data Deletions

**Use Case:** "Show me all deleted orders"

```
Retrieve from audit_logs WHERE:
  - entity_type = 'orders'
  - action = 'DELETE' OR (action = 'UPDATE' AND JSON_CONTAINS(new_values, '"deleted_at"'))
  - ORDER BY created_at DESC
  
Result: All deleted/soft-deleted orders
  ├─ 2026-01-15: Order #12345 deleted by user #42
  ├─ 2026-02-20: Order #12346 deleted by user #1
  └─ 2026-03-10: Order #12347 deleted by user #3
```

**Index Required:** `idx_audit_logs_entity_type_action` (composite)

---

### Query Pattern 5: Detect Suspicious Activity

**Use Case:** "Find bulk operations by same user"

```
Retrieve from audit_logs WHERE:
  - user_id = ?
  - created_at >= NOW() - INTERVAL '1 hour'
  - GROUP BY action, entity_type
  - HAVING COUNT(*) > threshold
  
Result: User performed >X operations in Y hours (possible attack)
  ├─ 1000 permission updates in 10 minutes (🚨 ALERT!)
  ├─ 500 user deletions in 5 minutes (🚨 ALERT!)
  └─ 100 order cancellations in 1 minute (🚨 ALERT!)
```

**Index Required:** `idx_audit_logs_user_id_created_at` (for time-range queries)

---

### Query Pattern 6: Compliance Reports

**Use Case:** "Generate GDPR data dump for user #789"

```
Retrieve from audit_logs WHERE:
  - user_id = 789 OR entity_id = 789 (where entity_type = 'users')
  - ORDER BY created_at DESC
  
Result: All data related to user #789
  ├─ Profile changes (emails, passwords resets, etc)
  ├─ Orders placed
  ├─ Permissions assigned
  ├─ Reviews written
  └─ Login history
  
Purpose: Export to user (GDPR right to data access)
```

---

### Query Pattern 7: Financial Reconciliation

**Use Case:** "Find all invoice payment status changes"

```
Retrieve from audit_logs WHERE:
  - entity_type = 'invoices'
  - action = 'UPDATE'
  - JSON_CONTAINS(old_values, '"status": "pending"')
  - JSON_CONTAINS(new_values, '"status": "paid"')
  - created_at BETWEEN '2026-07-01' AND '2026-07-31'
  - ORDER BY created_at DESC
  
Result: All paid invoices in July (reconciliation for accounting)
  ├─ Invoice #INV-001 paid on 2026-07-02 for $150.00
  ├─ Invoice #INV-002 paid on 2026-07-05 for $200.00
  └─ Invoice #INV-003 paid on 2026-07-10 for $350.00
  
Purpose: Send to accounting system for GL posting
```

**Index Required:** `idx_audit_logs_entity_type_action_created_at` (composite)

---

## Part 6: Security Rules & Access Control

### Access Control Matrix

#### Who Can Access Audit Logs?

| Role | View Own Data? | View Others? | View Sensitive? | Export? | Delete? |
|------|---|---|---|---|---|
| **End User** | ✅ YES | ❌ NO | ❌ NO | ✅ LIMITED | ❌ NO |
| **Supermarket Owner** | ✅ YES | ⚠️ Branch Only | ⚠️ Own Branch | ✅ LIMITED | ❌ NO |
| **Moderator** | ✅ YES | ⚠️ Limited | ⚠️ Limited | ✅ YES | ❌ NO |
| **Admin** | ✅ YES | ✅ YES | ⚠️ Masked | ✅ YES | ❌ NO |
| **DBA** | ✅ YES | ✅ YES | ✅ YES | ✅ YES | ⚠️ RESTRICTED |
| **Auditor** | ✅ YES | ✅ YES | ✅ YES | ✅ YES | ❌ NO |
| **Compliance Officer** | ✅ YES | ✅ YES | ✅ YES | ✅ YES | ❌ NO |

---

### Access Control Rules

#### Rule 1: Users Can Only View Their Own Data

**Requirement:**
- User #42 can view changes to their own profile only
- User #42 cannot view user #43's email or password changes
- Exception: Admins can view all user data (with audit trail)

**Implementation:**
```
SELECT * FROM audit_logs WHERE:
  - (user_id = current_user_id) OR (entity_id = current_user_id AND entity_type = 'users')
  - AND user_id IN (SELECT user_id FROM user_roles WHERE role_id IN (SELECT id FROM roles WHERE 'view_audit_logs'))
```

---

#### Rule 2: Branch Managers View Only Their Branch

**Requirement:**
- Supermarket owner #1 can view audit logs for their branches only
- Cannot see audit logs from competitor branches
- Order history visible only for their location

**Implementation:**
```
SELECT * FROM audit_logs WHERE:
  - (entity_type = 'orders' AND entity_id IN (SELECT id FROM orders WHERE branch_id IN (my_branches)))
  - OR (entity_type = 'market_products' AND entity_id IN (SELECT id FROM market_products WHERE branch_id IN (my_branches)))
```

---

#### Rule 3: Sensitive Data Masking

**Requirement:**
- Email addresses shown as `john***@example.com` (first 4 chars visible)
- Phone numbers shown as `+1***5678` (only last 4 digits)
- Password hashes never shown in old_values/new_values
- IP addresses masked to subnet only `203.0.113.0/24`

**Implementation:**
```
SELECT 
  id, user_id, entity_type, action,
  CASE WHEN NOT has_permission('view_sensitive_data')
    THEN mask_email(old_values)
    ELSE old_values
  END as old_values,
  created_at
FROM audit_logs
```

---

#### Rule 4: DBA Deletion Restrictions

**Requirement:**
- DBAs can view all audit logs
- DBAs cannot DELETE audit logs (immutable)
- DBAs CAN archive old logs (move to cold storage)
- Every archival action is itself logged

**Implementation:**
```
DROP TRIGGER trig_audit_logs_before_delete_prevent;
-- Prevents even DBAs from deleting

-- Archive instead:
INSERT INTO audit_logs_archive SELECT * FROM audit_logs WHERE created_at < DATE_SUB(NOW(), INTERVAL 7 YEAR);
-- This INSERT is logged by audit triggers
DELETE FROM audit_logs WHERE created_at < DATE_SUB(NOW(), INTERVAL 7 YEAR);
-- This DELETE is rejected by immutability trigger
```

---

### Encryption Strategy

#### What to Encrypt?

| Data | Encryption | Method | Key Storage |
|------|---|---|---|
| Email addresses | ✅ AES-256 | Application layer | AWS KMS |
| Phone numbers | ✅ AES-256 | Application layer | AWS KMS |
| IP addresses | ✅ AES-256 | Application layer | AWS KMS |
| User IDs | ❌ NO | Plaintext OK (internal ID) | N/A |
| Order totals | ✅ AES-256 | Application layer | AWS KMS |
| Action names | ❌ NO | Plaintext (not sensitive) | N/A |
| Timestamps | ❌ NO | Plaintext (not sensitive) | N/A |

**Rationale:**
- Sensitive PII encrypted at rest
- Non-sensitive data plaintext (enables fast queries)
- Encryption keys in separate vault (AWS KMS, never in DB)

---

#### Encryption at Rest

**Implementation:**
```
All audit_logs stored encrypted in database:
  - Sensitive fields (emails, phones, IPs) encrypted with AES-256
  - Encryption keys managed by AWS KMS
  - Key rotations: Quarterly (automatic)
  - Decryption only by authorized application code
  - Raw SQL access cannot read encrypted fields
```

---

#### Encryption in Transit

**Requirement:**
- All audit log queries use HTTPS/TLS 1.3
- Database connections use SSL certificates
- VPN tunnel for DBA access
- No plaintext connections allowed

---

## Part 7: Compliance Requirements

### Regulatory Frameworks

#### GDPR (General Data Protection Regulation)

**Applies To:** EU users, any user accessing from EU

**Audit Log Requirements:**
- ✅ Record all user data access/changes
- ✅ Show who accessed personal data and when
- ✅ Enable data export (right to data access)
- ✅ Support data deletion (right to be forgotten)
- ✅ Notify user of data breaches within 72 hours
- ✅ Retain audit logs for 7 years minimum

**Implementation:**
```
audit_logs table must include:
  - user_id (who accessed data)
  - created_at (when accessed)
  - entity_type, entity_id (which data)
  - old_values/new_values (what changed)
  - ip_address (from where)
  - user_agent (how - app/browser)
```

**Data Export Procedure:**
```
1. User requests: export my data
2. Query all audit_logs where user_id = X or entity_id = X
3. Decrypt sensitive fields
4. Export to JSON/CSV format
5. Send via secure channel
6. Keep export request in audit logs (7 years)
```

---

#### PCI-DSS (Payment Card Industry Data Security Standard)

**Applies To:** Any system storing credit card data (if storing, which PricePilot should NOT)

**Audit Log Requirements:**
- ✅ Record all payment transactions
- ✅ Record all payment status changes
- ✅ Never store full card numbers (PAN)
- ✅ Encrypt cardholder data
- ✅ Retain payment audit logs 1+ year
- ✅ Regular penetration testing

**Implementation:**
- Use Stripe/PayPal (outsource payment processing)
- Only audit log: payment_id, status, amount (no card data)
- Comply with PCI-DSS Level 1 (outsourced payments)

---

#### SOX (Sarbanes-Oxley)

**Applies To:** Public companies or large financial transactions

**Audit Log Requirements:**
- ✅ Record all material transactions
- ✅ Provide audit trail for reconciliation
- ✅ Prevent unauthorized changes
- ✅ Immutable logs (cannot be deleted)
- ✅ Retain 7+ years

**Implementation:**
- audit_logs table immutable (triggers prevent DELETE)
- Order changes fully logged (payments, fulfillment)
- Invoice/billing changes fully audited

---

#### CCPA (California Consumer Privacy Act)

**Applies To:** California residents, California business

**Audit Log Requirements:**
- ✅ Record all data collection
- ✅ Record all data sharing/sales
- ✅ Support data access requests
- ✅ Support data deletion requests
- ✅ Retain logs for 12 months minimum

**Implementation:**
- Tag events: "data_collected", "data_shared"
- Track every entity_id that changes
- Delete capability (with deletion audit trail)

---

### Internal Compliance Policies

#### Policy 1: Admin Actions Require Justification

**Requirement:**
- Every admin change must include a reason
- Examples: "User requested email change", "Fraudulent order", "System test"

**Implementation:**
```
audit_logs.metadata field includes:
  {
    "reason": "User requested email change",
    "ticket_id": "SUP-12345",
    "approved_by": user_id_12
  }
```

---

#### Policy 2: Sensitive Operations Require Approval

**Requirement:**
- Bulk user deletions require 2-person approval
- Permission grants to admin role require approval
- Coupon deactivations require justification

**Implementation:**
```
CREATE audit_approvals table:
  - requested_by (who wants to do it)
  - requested_action (what they want to do)
  - approved_by (who approved it)
  - approval_timestamp
  - reason_approved
  
Trigger: Before DELETE from users (bulk):
  CHECK IF audit_approvals.requested_action matches
  IF NOT approved → REJECT
  IF approved → ALLOW & LOG
```

---

#### Policy 3: Quarterly Audit Reviews

**Requirement:**
- Review audit logs quarterly
- Look for suspicious activity
- Generate compliance report

**Review Checklist:**
- ❌ Any unauthorized admin access?
- ❌ Any bulk user deletions?
- ❌ Any permission escalations?
- ❌ Any data access anomalies?
- ❌ Any unusual IP addresses?
- ✅ All changes properly justified?

---

## Part 8: Audit Dashboard & Reporting

### Key Metrics Dashboard

**Real-Time Metrics:**

| Metric | Threshold | Alert |
|--------|-----------|-------|
| Audit logs created/min | >1000 | 🟡 YELLOW |
| Failed audit operations | >5/hour | 🔴 RED |
| Deletion attempts | >0/day | 🔴 RED |
| Sensitive data access | >100/hour | 🟡 YELLOW |
| Admin actions/hour | >50 | 🟡 YELLOW |

---

### Sample Reports

#### Report 1: User Activity Summary

```
Date Range: 2026-07-01 to 2026-07-10

Total Audit Entries: 2,345,678
  ├─ Inserts: 1,200,000 (51%)
  ├─ Updates: 1,000,000 (43%)
  ├─ Deletes: 145,678 (6%)
  └─ Rejects: 0 (0%)

Most Active Users:
  1. user_id=1 (admin): 125,000 changes
  2. user_id=2 (admin): 98,000 changes
  3. user_id=42 (supermarket_owner): 45,000 changes

Most Changed Entities:
  1. orders: 1,200,000 changes
  2. market_products: 450,000 changes
  3. carts: 695,678 changes
```

---

#### Report 2: Compliance Summary

```
Regulatory Status: COMPLIANT ✅

GDPR:
  ✅ All user data changes logged
  ✅ User exports processed (5 requests this month)
  ✅ Data deletions tracked (2 requests completed)
  ✅ Retention policy: 7 years

PCI-DSS:
  ✅ No cardholder data stored
  ✅ Payment gateway used (Stripe)
  ✅ All payment status changes logged
  ✅ No sensitive card data in audit logs

SOX:
  ✅ All material transactions logged
  ✅ Immutable audit trail enabled
  ✅ 100% of order/invoice changes captured

Anomalies Detected: 0
Suspicious Activities: 0
Failed Access Attempts: 0
```

---

#### Report 3: Security Audit

```
Period: 2026-07-01 to 2026-07-10

Access Pattern Analysis:
  ✅ All access from authorized IPs
  ✅ No unusual after-hours activity
  ✅ No bulk deletion attempts
  ✅ No unauthorized permission changes
  ✅ No failed login attempts (excessive)

Data Access:
  ✅ Only authorized roles viewed sensitive data
  ✅ Email addresses properly masked in exports
  ✅ No password hashes exposed in logs
  ✅ No API keys/secrets leaked in audit logs

Encryption Status:
  ✅ Sensitive fields encrypted at rest
  ✅ Transit encryption: TLS 1.3 enabled
  ✅ Key rotation: Quarterly (next: 2026-10-10)
  ✅ No decryption keys in database

Risk Level: LOW 🟢
```

---

## Part 9: Implementation Roadmap

### Phase 1: Audit Infrastructure (Week 1)

**Goal:** Set up audit logging system

1. Create audit_logs table (immutable)
2. Implement immutability triggers (prevent UPDATE/DELETE)
3. Create audit indexes for fast queries
4. Set up encryption (at rest)
5. Configure access controls

**Deliverable:** Audit foundation ready

---

### Phase 2: Audit Triggers (Week 2)

**Goal:** Wire up audit triggers for all 26 tables

1. Implement AFTER INSERT triggers (50+ triggers)
2. Implement AFTER UPDATE triggers (50+ triggers)
3. Implement AFTER DELETE triggers (8+ triggers)
4. Test audit capture for each table
5. Validate no performance impact

**Deliverable:** All tables automatically logged

---

### Phase 3: Retention & Archival (Week 3)

**Goal:** Set up data retention and archival

1. Create archive database/schema
2. Implement archival procedures (move 7+ year old data)
3. Create archive query views (query across hot + archive)
4. Set up purge procedures (delete after retention period)
5. Test restore from archive

**Deliverable:** Long-term storage strategy ready

---

### Phase 4: Access Control & Reporting (Week 4)

**Goal:** Lock down security and enable dashboards

1. Implement role-based access control
2. Create audit dashboard views
3. Set up compliance reports (quarterly)
4. Configure alerts for suspicious activity
5. Enable data export for users (GDPR)

**Deliverable:** Production-ready audit system

---

## Summary: Complete Audit Strategy

### Scope
✅ **26 tables** analyzed for audit requirements
✅ **16 tables** require full audit
✅ **6 tables** require partial audit
✅ **3 tables** are themselves audit trails (no separate logging)
✅ **1 table** is the master audit log

### Data Collection
✅ Full before/after state for sensitive tables
✅ Sensitive fields only for operational tables
✅ Status changes only for high-volume tables
✅ Immutable logs for audit tables

### Retention Policies
✅ **Permanent:** Master audit logs, price history, order items
✅ **7 Years:** User, order, permission, invoice, subscription changes
✅ **5 Years:** Product, catalog, coupon, review changes
✅ **1 Year:** Cart, session, temporary data changes

### Security
✅ Immutable audit logs (triggers prevent modification)
✅ Encrypted sensitive data (AES-256, AWS KMS)
✅ Role-based access control
✅ IP & user agent tracking
✅ Suspicious activity alerts

### Compliance
✅ GDPR compliant (data access, deletion, retention)
✅ PCI-DSS compliant (no cardholder data)
✅ SOX compliant (immutable financial logs)
✅ CCPA compliant (data collection tracking)
✅ Internal policies (approval, justification, quarterly reviews)

### Reporting & Access
✅ Real-time audit dashboard
✅ Compliance reports (quarterly)
✅ Security audit reports
✅ User data export (GDPR)
✅ Fine-grained access control

---

**Status:** ✅ **Complete Audit Strategy Ready for Implementation**

**Next:** Implement triggers (Part 10-A) + audit system (Part 10-B) over 4 weeks

---

**Version:** 1.0  
**Created:** 2026-07-10  
**Format:** Engineering Plan (No SQL Code)  
**Owner:** Database Architecture Team
