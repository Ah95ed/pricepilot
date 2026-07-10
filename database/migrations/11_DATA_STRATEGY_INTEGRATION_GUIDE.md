# Part 11: Data Strategy Integration Guide

**Document Version:** 1.0  
**Created:** 2026-07-10  
**Scope:** Integration guide for seed data and demo data strategy  
**Status:** ✅ Production Ready

---

## Overview: Two-Document Strategy

### Part 11-A: Seed Data Plan
📄 **File:** `11-A_SEED_DATA_PLAN.md`

Defines **minimal essential data** for system bootstrap:

| Component | Count | Purpose |
|---|---|---|
| System Roles | 4 | RBAC foundation |
| Permissions | 40+ | Access control |
| Admin Account | 1 | Bootstrap user |
| Categories | 28 | Product hierarchy |
| Units | 20 | Measurement definitions |
| Brands | 50 | Brand master data |
| Settings | 45 | System configuration |
| Subscription Plans | 3 | Pricing tiers |
| **TOTAL** | **190+** | System ready to function |

**Key Insight:** Seed data is MINIMAL, ESSENTIAL, and loads in <5 seconds. System works immediately after load.

---

### Part 11-B: Demo Data Plan
📄 **File:** `11-B_DEMO_DATA_PLAN.md`

Defines **realistic, logical test data** for demonstrations:

| Component | Count | Purpose |
|---|---|---|
| Users | 20 | Diverse personas |
| Supermarkets | 5 | Market positioning |
| Branches | 12 | Geographic coverage |
| Products | 150 | Real products |
| Pricing | 500+ | Store-specific prices |
| Offers | 4 | Active deals |
| Coupons | 4 | Promotional campaigns |
| Orders | 3+ | Purchase journeys |
| Search Queries | 20+ | User behavior |
| Shopping Lists | 3 | Recurring patterns |
| **TOTAL** | **700+** | Realistic ecosystem |

**Key Insight:** Demo data is REALISTIC, COHERENT, and supports actual business scenarios. Perfect for demonstrations and testing.

---

## Data Loading Strategy

### Phase 1: Seed Data (Production Deployment)

**When:** First system deployment (production)  
**What:** 190+ seed entries  
**Duration:** <5 seconds  
**Impact:** System becomes functional  

**Loading Order:**
```
1. Roles (4)                          → System RBAC foundation
2. Permissions (40+)                  → Access control setup
3. Units (20)                         → Measurement definitions
4. Categories (28)                    → Product hierarchy
5. Brands (50)                        → Brand master data
6. Settings (45)                      → System configuration
7. Subscription Plans (3)             → Pricing tiers
8. Role → Permission Mapping          → Link permissions to roles
9. Admin Account (1)                  → Bootstrap super-admin
```

**Verification:**
- [ ] All roles exist and are active
- [ ] All permissions mapped to roles
- [ ] Admin account created with full permissions
- [ ] Categories have proper hierarchy (no cycles)
- [ ] All settings present and correct
- [ ] Subscription plans visible in UI

---

### Phase 2: Demo Data (Staging/QA Testing)

**When:** After seed data, before user acceptance testing  
**What:** 700+ demo entries  
**Duration:** 10-30 seconds  
**Impact:** System populated with realistic scenarios  

**Loading Order:**
```
1. Supermarkets (5)                   → Market entities
2. Branches (12)                      → Physical locations
3. Users (20)                         → Test personas
4. Products (150)                     → Product catalog
5. Market Prices (500+)               → Branch-specific pricing
6. Offers (4)                         → Active deals
7. Coupons (4)                        → Promotional campaigns
8. Shopping Carts (3)                 → In-progress purchases
9. Orders (3+)                        → Completed purchases
10. Search History (20+)              → User behavior
11. Shopping Lists (3)                → Saved lists
```

**Verification:**
- [ ] All supermarkets exist with branches
- [ ] All products searchable
- [ ] Pricing varies realistically by store
- [ ] Offers/coupons active and valid
- [ ] User accounts created with realistic data
- [ ] Search history generates meaningful suggestions
- [ ] Shopping lists can be shared
- [ ] Order fulfillment workflow testable

---

### Phase 3: User Acceptance Testing (Real Data)

**When:** After demo data verification, before production  
**What:** Customer/stakeholder data  
**Duration:** Varies (customer onboarding)  
**Impact:** Real business scenarios tested  

**Data Source:**
- Real customers provided by stakeholder
- Real supermarkets participating
- Real product catalogs
- Real pricing from market partners

---

## Data Volume Summary

### By Phase

| Phase | Seed | Demo | Real (Estimate) |
|---|---|---|---|
| Roles | 4 | - | - |
| Permissions | 40+ | - | - |
| Users | 1 (admin) | 20 | 100,000+ |
| Supermarkets | - | 5 | 50+ |
| Branches | - | 12 | 500+ |
| Products | - | 150 | 50,000+ |
| Market_Products | - | 500+ | 25M |
| Orders | - | 3+ | 100M/year |
| Search Queries | - | 20+ | 1B/year |
| **Total Entries** | **90** | **700+** | **1T+** |

---

## Use Cases by Data Set

### Seed Data Use Cases

| Use Case | Supported? | How |
|---|---|---|
| System bootstrap | ✅ YES | Minimal config |
| Admin login | ✅ YES | Admin user created |
| Product creation | ✅ YES | Categories, brands, units ready |
| User registration | ✅ YES | Roles available for assignment |
| Subscription signup | ✅ YES | Plans available |
| Permission testing | ✅ YES | Permissions defined |
| System configuration | ✅ YES | Settings present |
| **Shopping demo** | ❌ NO | Need actual products |
| **Dashboard demo** | ❌ NO | Need order data |
| **Analytics testing** | ❌ NO | Need realistic data volume |

---

### Demo Data Use Cases

| Use Case | Supported? | How |
|---|---|---|
| System bootstrap | ✅ YES | Seed included in bootstrap |
| Admin login | ✅ YES | Admin user created |
| Product browsing | ✅ YES | 150 real products |
| Price comparison | ✅ YES | Varied pricing by store |
| Coupon application | ✅ YES | 4 active coupons |
| Shopping cart | ✅ YES | 3 example carts |
| Checkout workflow | ✅ YES | 3 completed orders |
| User search history | ✅ YES | 20+ queries per user |
| Dashboard analytics | ✅ YES | Orders with data |
| Recommendation demo | ✅ YES | User purchase patterns |
| Sales reporting | ✅ YES | Order data available |
| **Scale testing** | ❌ NO | Only 700 entries |
| **Load testing** | ❌ NO | Too small dataset |
| **Real business** | ❌ NO | Demo data only |

---

## Implementation Details

### Seed Data File Format

```
/database/seeds/
├─ 001_roles.json
│  └─ [{"id": 1, "name": "admin", ...}, ...]
├─ 002_permissions.json
│  └─ [{"id": 1, "key": "auth_login", ...}, ...]
├─ 003_units.json
│  └─ [{"id": 1, "name": "Kilogram", ...}, ...]
├─ 004_categories.json
│  └─ [{"id": 1, "name": "Groceries", ...}, ...]
├─ 005_brands.json
│  └─ [{"id": 1, "name": "Coca-Cola", ...}, ...]
├─ 006_settings.json
│  └─ [{"key": "app_name", "value": "PricePilot", ...}, ...]
├─ 007_subscription_plans.json
│  └─ [{"id": 1, "name": "Free", ...}, ...]
├─ 008_role_permissions.json
│  └─ [{"role_id": 1, "permission_id": 1}, ...]
├─ 009_admin_user.json
│  └─ [{"id": 1, "email": "admin@...", ...}]
└─ README.md
```

---

### Demo Data File Format

```
/database/demo/
├─ 001_supermarkets.json
│  └─ [{"id": 1, "name": "SaveMore", ...}, ...]
├─ 002_branches.json
│  └─ [{"id": 101, "supermarket_id": 1, ...}, ...]
├─ 003_demo_users.json
│  └─ [{"id": 1001, "email": "alice...", ...}, ...]
├─ 004_demo_products.json
│  └─ [{"id": 1001, "name": "Tomatoes", ...}, ...]
├─ 005_market_products.json
│  └─ [{"product_id": 1001, "branch_id": 101, "price": ...}, ...]
├─ 006_offers.json
│  └─ [{"id": 501, "title": "Fresh Tomatoes...", ...}, ...]
├─ 007_coupons.json
│  └─ [{"id": 601, "code": "WELCOME10", ...}, ...]
├─ 008_demo_orders.json
│  └─ [{"id": 2001, "user_id": 1001, ...}, ...]
├─ 009_search_history.json
│  └─ [{"user_id": 1001, "query": "cheap milk", ...}, ...]
├─ 010_shopping_lists.json
│  └─ [{"id": 3001, "user_id": 1001, ...}, ...]
└─ README.md
```

---

## Seed Data Deployment Checklist

### Pre-Deployment
- [ ] All JSON seed files prepared
- [ ] Validation schemas defined
- [ ] Rollback procedure documented
- [ ] Database backed up
- [ ] Staging environment tested

### Deployment Steps
1. [ ] Load roles (4 entries)
2. [ ] Load permissions (40+ entries)
3. [ ] Load units (20 entries)
4. [ ] Load categories (28 entries)
5. [ ] Load brands (50 entries)
6. [ ] Load settings (45 entries)
7. [ ] Load subscription plans (3 entries)
8. [ ] Map role → permissions
9. [ ] Create admin account

### Post-Deployment Validation
- [ ] Verify all 190+ entries present
- [ ] Check role-permission mapping correct
- [ ] Admin login works
- [ ] Categories have proper hierarchy
- [ ] Subscription plans appear in API
- [ ] Settings values accessible
- [ ] No data integrity errors

### Time Estimate
- Total deployment time: <5 minutes
- Manual verification: 10 minutes
- Rollback time (if needed): <2 minutes

---

## Demo Data Deployment Checklist

### Pre-Deployment
- [ ] Seed data verified (CRITICAL dependency)
- [ ] All JSON demo files prepared
- [ ] Data volume estimates verified
- [ ] Database capacity confirmed
- [ ] Staging environment backed up

### Deployment Steps
1. [ ] Load supermarkets (5 entries)
2. [ ] Load branches (12 entries)
3. [ ] Load users (20 personas)
4. [ ] Load products (150 items)
5. [ ] Load market_products pricing (500+)
6. [ ] Load offers (4 campaigns)
7. [ ] Load coupons (4 promotions)
8. [ ] Load orders (3+ transactions)
9. [ ] Load search history (20+ queries)
10. [ ] Load shopping lists (3 lists)

### Post-Deployment Validation
- [ ] All 700+ entries present
- [ ] Product search working
- [ ] Price display correct
- [ ] Coupon application working
- [ ] User search history populated
- [ ] Order history visible
- [ ] Analytics queries functional
- [ ] No duplicate data

### Time Estimate
- Total deployment time: 10-30 seconds
- Manual verification: 15 minutes
- Rollback time (if needed): <5 minutes

---

## Data Maintenance

### When to Refresh Seed Data?

**Never** - Seed data is permanent foundation

**When to Update:**
- New system roles added (uncommon)
- Major permission restructuring (rare)
- Business rules change significantly (annual)
- New subscription tiers launched (quarterly)

---

### When to Refresh Demo Data?

**Regularly** - Keep demo current

**Schedule:**
- Monthly: Update offers/coupons to current promotions
- Quarterly: Add new products/brands
- Yearly: Refresh user personas based on learnings

**Before Major Demos:**
- Refresh all pricing to current rates
- Update offers to active campaigns
- Add latest products to catalog
- Ensure all features working in demo

---

## Troubleshooting Guide

### Issue 1: Admin Account Creation Fails

**Cause:** Missing role assignment  
**Fix:** Verify admin role (ID=1) exists before creating user  
**Prevention:** Load roles before users

---

### Issue 2: Product Prices Not Showing

**Cause:** Market_products entries missing  
**Fix:** Verify market_products loaded with product_id and branch_id  
**Prevention:** Validate foreign keys exist

---

### Issue 3: Coupons Not Applying

**Cause:** Coupon code mismatched or expired  
**Fix:** Check coupon status = ACTIVE and end_date > TODAY  
**Prevention:** Set coupon end_date to future date

---

### Issue 4: Search History Empty

**Cause:** User never performed searches  
**Fix:** This is expected for new demo data, searches accumulate over time  
**Prevention:** Demo data includes search history entries

---

### Issue 5: Shopping Lists Not Visible

**Cause:** User permission missing (view_own_lists)  
**Fix:** Verify user role has shopping_list permissions  
**Prevention:** Customer role includes list viewing by default

---

## Performance Considerations

### Seed Data Load Performance

**Dataset Size:** 190 entries  
**Load Time:** <5 seconds  
**Network Traffic:** <1 MB  
**Database Impact:** Negligible  

**Performance Bottleneck:** None expected (minimal data)

---

### Demo Data Load Performance

**Dataset Size:** 700+ entries  
**Load Time:** 10-30 seconds  
**Network Traffic:** ~5-10 MB  
**Database Impact:** Minimal (still test volume)  

**Performance Bottlenecks:**
- Large JSON parsing (500+ market_products)
- Foreign key lookups during insertion
- Index updates during bulk load

**Optimization:**
- Batch insert in transaction
- Disable indexes during load
- Re-enable indexes after load
- Use direct SQL load (faster than API)

---

## Data Privacy & Security

### Seed Data Sensitivity

| Component | Sensitivity | Storage |
|---|---|---|
| Roles | Public | Source control (Git) |
| Permissions | Public | Source control |
| Units | Public | Source control |
| Categories | Public | Source control |
| Brands | Public | Source control |
| Settings | Internal | Env vars (not Git) |
| Subscription Plans | Public | Source control |
| Admin Credentials | **SECRET** | Secure vault only |

**Admin Account:** Generated during deployment, credentials never in Git/source control

---

### Demo Data Sensitivity

| Component | Sensitivity | Storage |
|---|---|---|
| Supermarkets | Public | Source control |
| Branches | Public | Source control |
| Demo Products | Public | Source control |
| Pricing | Internal | Source control (test only) |
| Demo Users | Internal | Test environment only |
| Search Queries | Internal | Test environment only |
| Orders | Internal | Test environment only |
| Coupons | Internal | Test environment only |

**Rule:** Never use demo data credentials in production

---

## Backup & Recovery

### Seed Data Backup

**Frequency:** After each production deployment  
**Method:** Commit JSON files to Git  
**Recovery:** Restore from Git tag  
**Time to Recover:** <5 minutes  

---

### Demo Data Backup

**Frequency:** Before major demo or testing cycle  
**Method:** Database snapshot + JSON export  
**Recovery:** Restore snapshot or re-load JSON  
**Time to Recover:** 5-30 minutes  

---

## Documentation

### For Developers

**Read:** 11-A_SEED_DATA_PLAN.md, 11-B_DEMO_DATA_PLAN.md  
**Understand:** Data structure, dependencies, load order  
**Action:** Implement data loaders using provided JSON specs  

---

### For QA

**Read:** 11-B_DEMO_DATA_PLAN.md  
**Understand:** Test scenarios, user personas, realistic data  
**Action:** Design test cases based on demo data  

---

### For Ops/DevOps

**Read:** Part 11 Integration Guide (this document)  
**Understand:** Deployment procedures, rollback, troubleshooting  
**Action:** Automate seed/demo data loading in CI/CD pipeline  

---

### For Product/Stakeholders

**Read:** 11-B_DEMO_DATA_PLAN.md (Scenarios section)  
**Understand:** Realistic user journeys, feature capabilities  
**Action:** Use demo system for stakeholder presentations  

---

## Summary: Complete Data Strategy

### Seed Data (Production)
- ✅ 190+ minimal entries
- ✅ Loads in <5 seconds
- ✅ System immediately functional
- ✅ RBAC, configuration, settings ready
- ✅ In source control (Git)

### Demo Data (Staging)
- ✅ 700+ realistic entries
- ✅ Loads in 10-30 seconds
- ✅ Supports feature demos
- ✅ Realistic user journeys
- ✅ For testing and stakeholder presentations

### Together
- ✅ System bootstrap complete (seed)
- ✅ Feature demonstrations ready (demo)
- ✅ QA testing scenarios supported (demo)
- ✅ Realistic business scenarios (demo)
- ✅ Production ready (seed)

---

**Status:** ✅ **Data Strategy Complete**

**Next Steps:**
1. Implement seed data loaders
2. Implement demo data loaders
3. Test in staging environment
4. Deploy seed to production
5. Load demo for QA/testing
6. Use system for feature demos

---

**Version:** 1.0  
**Created:** 2026-07-10  
**Format:** Engineering Plan (No SQL Code)  
**Owner:** Database Architecture Team

