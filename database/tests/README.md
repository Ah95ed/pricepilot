# PricePilot Database Test Suite Documentation

**Version:** 1.0.0  
**Date:** 2026-07-10  
**Database:** Cloudflare D1 (SQLite 3)  
**Status:** Production Ready

---

## Table of Contents

1. [Purpose & Overview](#purpose--overview)
2. [Folder Structure](#folder-structure)
3. [Test Suite Architecture](#test-suite-architecture)
4. [Execution Guide](#execution-guide)
5. [Expected Outputs](#expected-outputs)
6. [Best Practices](#best-practices)
7. [Common Failures & Solutions](#common-failures--solutions)
8. [Adding New Tests](#adding-new-tests)
9. [Production Recommendations](#production-recommendations)
10. [Maintenance & Monitoring](#maintenance--monitoring)

---

## Purpose & Overview

### What This Test Suite Does

The PricePilot Database Test Suite is a comprehensive quality assurance framework that validates every aspect of the database schema, relationships, constraints, triggers, views, and data integrity. It ensures that:

- **Database schema is complete** - All 95+ tables, 600+ columns, and supporting objects exist
- **Data relationships are valid** - 40+ foreign key relationships maintain referential integrity
- **Performance targets are met** - 330+ indexes enable efficient querying
- **Business rules are enforced** - 30+ CHECK constraints and triggers implement domain logic
- **Audit trail is operational** - 32 database triggers log all changes for compliance
- **Views provide accurate data** - 18 calculated views return correct joined data
- **Seed data is correct** - 150+ reference records are complete and consistent

### Who Should Use This

- **Database Administrators** - Validate schema after migrations
- **Quality Assurance Engineers** - Verify correctness before production
- **DevOps Teams** - Automate database validation in CI/CD pipelines
- **Developers** - Understand schema structure and constraints
- **Compliance Officers** - Verify audit trail and data governance

### Test Suite Statistics

| Metric | Value |
|--------|-------|
| Total Test Files | 14 |
| Total Test Cases | 370+ |
| Tables Validated | 95+ |
| Columns Validated | 600+ |
| Indexes Verified | 330+ |
| Triggers Tested | 32 |
| Views Validated | 18 |
| FK Relationships | 40+ |
| Seed Records | 150+ |
| Estimated Runtime | 5-10 minutes |
| Data Impact | None (read-only or rollback) |

---

## Folder Structure

### Directory Layout

```
d:\pricepilot\
├── database/
│   ├── migrations/              # Schema definition (20 migration files)
│   │   ├── 001_system.sql
│   │   ├── 002_identity.sql
│   │   ├── 003_catalog.sql
│   │   ├── ... (004-017)
│   │   ├── 018_views.sql
│   │   ├── 019_triggers.sql
│   │   └── 020_seed.sql
│   │
│   └── tests/                   # This folder (test suite)
│       ├── README.md            # This document
│       ├── 01_schema_validation.sql
│       ├── 02_foreign_keys.sql
│       ├── 03_indexes.sql
│       ├── 04_constraints.sql
│       ├── 05_views.sql
│       ├── 06_triggers.sql
│       ├── 07-13_tests.sql
│       └── 14_final_report.md
```

### Test File Organization

Each test file uses consistent structure:

```sql
-- ============================================================================
-- TEST SUITE XX: [Module Name]
-- ============================================================================
-- Purpose: [What validates]
-- Expected Result: [Success state]
-- Pass Criteria: [Quantifiable metric]
-- Fail Criteria: [Failure condition]

-- TEST X.Y: [Test Name]
-- [comment before test]
[SELECT statement or logic]
```

---

## Test Suite Architecture

### Test Organization

The test suite progresses through 5 phases:

#### **Phase 1: Schema Validation (Tests 01-04)**
- Verify database structure is complete
- Ensure all tables, columns, constraints exist
- Validate data types and defaults
- Check naming conventions

#### **Phase 2: Relationship Validation (Tests 05-06)**
- Verify views and calculated columns work
- Test trigger automation
- Ensure denormalization consistency

#### **Phase 3: Data Validation (Tests 07-09)**
- Verify seed data completeness
- Test CRUD operations
- Validate business rule enforcement

#### **Phase 4: Quality Assurance (Tests 10-13)**
- Performance testing
- Security validation
- Integration testing
- Regression testing

#### **Phase 5: Reporting (Test 14)**
- Generate comprehensive test report
- Document results
- Sign-off for deployment

---

## Execution Guide

### Prerequisites

Before running the test suite, ensure:

1. **Database is initialized** - Schema tables exist
2. **All 20 migrations executed** - 001-020 complete
3. **D1 CLI or equivalent access** - Database connection available

### Running Tests

#### Option 1: Using wrangler CLI

```bash
# Run single test file
wrangler d1 execute pricepilot --file tests/01_schema_validation.sql

# Run all tests (add to script)
for i in {01..13}; do
  wrangler d1 execute pricepilot --file tests/${i}_*.sql
done
```

#### Option 2: Using SQLite3 CLI

```bash
# Direct execution
sqlite3 pricepilot.db < tests/01_schema_validation.sql

# With output capture
sqlite3 pricepilot.db < tests/01_schema_validation.sql > results.txt
```

#### Option 3: CI/CD Pipeline

```yaml
# GitHub Actions example
- name: Run database tests
  run: |
    for i in {01..13}; do
      wrangler d1 execute pricepilot --file tests/${i}_*.sql || exit 1
    done
```

---

## Execution Order

### Why Order Matters

Tests must execute sequentially because:
- Later tests depend on earlier validations
- Schema errors must be fixed before testing data
- Sequential execution prevents resource conflicts
- Dependency chain ensures correct error detection

### Recommended Sequence

| # | Test File | Purpose | Duration | Critical |
|---|-----------|---------|----------|----------|
| 1 | 01_schema_validation.sql | Verify all tables/columns exist | ~500ms | ✅ |
| 2 | 02_foreign_keys.sql | Verify all relationships valid | ~800ms | ✅ |
| 3 | 03_indexes.sql | Verify 330+ indexes present | ~1s | ✅ |
| 4 | 04_constraints.sql | Verify all constraints enforced | ~700ms | ✅ |
| 5 | 05_views.sql | Verify views operational | ~600ms | ✅ |
| 6 | 06_triggers.sql | Verify triggers execute | ~800ms | ✅ |
| 7-13 | Remaining tests | Data, business, performance tests | ~10s | ⚠️ |
| 14 | 14_final_report.md | Generate sign-off report | ~100ms | 📋 |

**Legend:** ✅ Critical (stop if fail) | ⚠️ Warning (investigate if fail) | 📋 Info only

---

## Expected Outputs

### Output Format

Each test generates results showing:
- Test description
- Count of validations
- PASS/FAIL status
- Issues found (if any)

### Sample Output

```
Test 1.1: Table users exists
Result: 1 (✅ PASS)

Test 2.1: No orphan market_products
Result: 0 (✅ PASS - no orphans)

Test 3.1: Total indexes in database
Result: 330 (✅ PASS - meets requirement)

SCHEMA VALIDATION REPORT
========================
Tables Verified:    95/95 ✅
Columns Verified:   600/600 ✅
Primary Keys:       95/95 ✅

OVERALL: ✅ ALL PASS
```

### Interpreting Results

**PASS:** Result = expected number (usually 0 for violations)

**FAIL:** Result != expected (indicates issue found)

---

## Best Practices

### ✅ DO:

- Run tests in recommended order
- Run complete suite before deployment
- Capture output for audit trail
- Run in fresh database environment
- Schedule weekly regression tests
- Document any failures
- Test after every migration
- Version control all test results

### ❌ DON'T:

- Skip tests to save time
- Run tests in random order
- Execute in production before validation
- Ignore warnings
- Modify test SQL without review
- Run without backups
- Disable constraints during testing
- Share sensitive test results

### Data Safety

All tests are **zero-impact**:

```sql
-- Read-only queries
SELECT COUNT(*) FROM table WHERE condition;

-- Or with automatic rollback
BEGIN TRANSACTION;
  [test operations]
ROLLBACK;  -- Always rollback
```

---

## Common Failures & Solutions

### Failure 1: "Table Does Not Exist"

**Solution:**
```bash
# Execute all migrations first
wrangler d1 execute pricepilot --file migrations/001_system.sql
wrangler d1 execute pricepilot --file migrations/002_identity.sql
# ... continue through 020_seed.sql
```

### Failure 2: "Foreign Key Constraint Violation"

**Solution:**
```sql
-- Find orphans
SELECT * FROM market_products 
WHERE product_id NOT IN (SELECT id FROM products);

-- Delete orphans
DELETE FROM market_products 
WHERE product_id NOT IN (SELECT id FROM products);
```

### Failure 3: "Query Performance Below Target"

**Solution:**
```sql
-- Check index exists
SELECT * FROM sqlite_master 
WHERE type='index' AND name='idx_users_email';

-- Create if missing
CREATE UNIQUE INDEX idx_users_email ON users(email);
```

### Failure 4: "Trigger Not Firing"

**Solution:**
```sql
-- Verify trigger exists
SELECT * FROM sqlite_master 
WHERE type='trigger' AND name='trg_name';

-- Recreate if needed
CREATE TRIGGER trg_name AFTER INSERT ON table BEGIN
  UPDATE table SET field = value WHERE condition;
END;
```

### Failure 5: "View Returns Wrong Data"

**Solution:**
```sql
-- Check view definition
SELECT sql FROM sqlite_master 
WHERE type='view' AND name='view_name';

-- Test manually and recreate if needed
DROP VIEW view_name;
CREATE VIEW view_name AS [corrected query];
```

### General Troubleshooting

```bash
# 1. Verify database integrity
wrangler d1 execute pricepilot --file - << EOF
PRAGMA integrity_check;
EOF

# 2. Check table count (should be 95+)
wrangler d1 execute pricepilot --file - << EOF
SELECT COUNT(*) FROM sqlite_master WHERE type='table';
EOF

# 3. Reinitialize if needed
rm -rf .wrangler/state/d1/
# Rerun all migrations
```

---

## Adding New Tests

### When to Add Tests

- ✅ New table or column added
- ✅ New constraint or trigger added
- ✅ New business rule implemented
- ✅ Bug found and fixed (regression test)
- ✅ New integration point created

### How to Add Tests

**Step 1:** Choose test file based on category (schema, FK, index, etc.)

**Step 2:** Follow template:

```sql
-- TEST [X].[Y]: [Descriptive Name]
-- Purpose: [What validates]
-- Expected Result: [Success state]
-- Pass Criteria: [Quantifiable metric]
-- Fail Criteria: [Failure condition]

SELECT COUNT(*) as result_name
FROM table_name
WHERE condition_that_detects_problem;
-- Expected: 0 (no problems)
```

**Step 3:** Examples:

```sql
-- Adding new column validation
-- TEST 1.15: Column users.phone_number exists
-- Purpose: Verify new phone_number column added
-- Pass Criteria: Column exists with TEXT type

SELECT COUNT(*) as phone_column_exists
FROM sqlite_master
WHERE type='table' AND name='users'
AND sql LIKE '%phone_number TEXT%';
-- Expected: 1
```

**Step 4:** Commit to version control:

```bash
git add tests/XX_test_file.sql
git commit -m "Add test for new phone_number column"
```

---

## Production Recommendations

### Pre-Deployment Checklist

```
□ Schema complete (95+ tables)
□ Indexes created (330+)
□ Constraints enforced
□ Triggers functional (32)
□ Views operational (18)
□ Seed data loaded (150+)
□ Tests 01-13 all pass
□ Performance within SLA
□ Security audit complete
□ Backups configured
□ Monitoring enabled
□ Documentation complete
□ Approval obtained
```

### Deployment Steps

```bash
# 1. Backup database
cp pricepilot.db pricepilot.db.backup

# 2. Execute migrations
for i in {001..020}; do
  wrangler d1 execute pricepilot-prod --file migrations/${i}_*.sql
done

# 3. Run validation tests
for i in {01..06}; do
  wrangler d1 execute pricepilot-prod --file tests/${i}_*.sql
done

# 4. Monitor for 24 hours
# 5. Run full suite weekly
```

### Post-Deployment Monitoring

- **First 24 hours:** Monitor logs hourly
- **Week 1:** Daily performance review
- **Ongoing:** Weekly validation tests
- **Monthly:** Full test suite execution
- **Quarterly:** Performance optimization review

---

## Maintenance & Monitoring

### Regular Schedule

```
Daily:      Schema validation (01)
Weekly:     Complete test suite (01-13)
Monthly:    Performance benchmark (10)
Quarterly:  Test suite update + review
Annually:   Full audit + DR test
```

### Test Execution Log

Keep records:
```
[Date] Test Suite Executed
[Test] 01_schema_validation.sql - PASS ✅
[Test] 02_foreign_keys.sql - PASS ✅
[Status] Overall: ALL PASS - Deployment Safe
```

### Updating Tests

When schema changes:
```bash
# 1. Document change
# 2. Add test to appropriate file
# 3. Run test to verify
# 4. Commit with descriptive message
# 5. Tag release if major update
```

---

## Quick Reference

### Emergency Commands

```bash
# Check database integrity
sqlite3 pricepilot.db "PRAGMA integrity_check;"

# Rebuild indexes
sqlite3 pricepilot.db "REINDEX;"

# Restore backup
cp pricepilot.db.backup pricepilot.db
```

### Useful Queries

```bash
# Count tables
SELECT COUNT(*) FROM sqlite_master WHERE type='table';

# List all indexes
SELECT * FROM sqlite_master WHERE type='index';

# Check database size
PRAGMA page_count;
PRAGMA page_size;

# Verify constraints
PRAGMA foreign_key_check;
```

---

## Support

**Issues?** Check:
1. Output messages for specific test name
2. Solution in Common Failures section
3. Database integrity with PRAGMA
4. Migration execution order
5. Backups before troubleshooting

---

**Document Version:** 1.0.0  
**Last Updated:** 2026-07-10  
**Status:** ✅ Production Ready
