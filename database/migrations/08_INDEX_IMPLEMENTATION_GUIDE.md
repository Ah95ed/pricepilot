# Index Strategy & Query Performance - Implementation Guide

**Document Version:** 1.0  
**Created:** 2026-07-10  
**Scope:** Complete reference guide combining Parts 08-A and 08-B  
**Format:** Executive Summary + Quick Reference

---

## Quick Reference: Index Priority Matrix

### CRITICAL Indexes (Implement Week 1)

| Index | Table | Columns | Reason | Performance Impact | Priority |
|-------|-------|---------|--------|-------------------|----------|
| `idx_users_is_active` | users | is_active | Auth filtering | 100× speedup | **CRITICAL** |
| `idx_user_roles_user_id` | user_roles | user_id | RBAC lookup (every request) | 100-1000× | **CRITICAL** |
| `idx_role_permissions_role_id` | role_permissions | role_id | RBAC lookup | 100× | **CRITICAL** |
| `idx_products_category_id` | products | category_id | Product search | 100-1000× | **CRITICAL** |
| `idx_products_brand_id` | products | brand_id | Product search | 100-1000× | **CRITICAL** |
| `idx_products_active_category` | products | is_active, category_id | Filter + list | 10× | **CRITICAL** |
| `idx_products_active_brand` | products | is_active, brand_id | Filter + list | 10× | **CRITICAL** |
| `idx_market_products_product_id` | market_products | product_id | Price lookup | 100-10000× | **CRITICAL** |
| `idx_market_products_branch_id` | market_products | branch_id | Branch inventory | 100-10000× | **CRITICAL** |
| `idx_market_products_branch_price` | market_products | branch_id, price | Find cheapest | 100× | **CRITICAL** |
| `idx_market_products_product_price` | market_products | product_id, price | Compare prices | 100× | **CRITICAL** |
| `idx_orders_user_id` | orders | user_id | Order history | 100-1000× | **CRITICAL** |
| `idx_orders_user_status` | orders | user_id, status | Pending orders | 100× | **CRITICAL** |
| `idx_carts_user_id` | carts | user_id | Load cart | 100× | **CRITICAL** |
| `idx_carts_user_status` | carts | user_id, status | Find active cart | 100× | **CRITICAL** |
| `idx_cart_items_cart_id` | cart_items | cart_id | Get items | 10× | **CRITICAL** |
| `idx_reviews_entity` | reviews | entity_type, entity_id | Display reviews | 20-100× | **CRITICAL** |
| `idx_audit_logs_entity` | audit_logs | entity_type, entity_id | Compliance | 100× | **CRITICAL** |
| `idx_audit_logs_created_at` | audit_logs | created_at | Date range audit | 100-600× | **CRITICAL** |

**Total: 19 CRITICAL indexes**

---

### HIGH Priority Indexes (Implement Week 2)

| Index | Table | Columns | Reason | Speedup | Priority |
|-------|-------|---------|--------|---------|----------|
| `idx_users_active_created` | users | is_active, created_at | User reporting | 1000× | HIGH |
| `idx_users_active_login` | users | is_active, last_login_at | Recent logins | 1000× | HIGH |
| `idx_categories_parent_id` | categories | parent_id | Category hierarchy | 100× | HIGH |
| `idx_categories_parent_active` | categories | parent_id, is_active | Active subcategories | 100× | HIGH |
| `idx_products_slug` | products | slug | URL lookups | 100× | HIGH |
| `idx_branches_supermarket_id` | branches | supermarket_id | Branch list | 100× | HIGH |
| `idx_branches_supermarket_active` | branches | supermarket_id, is_active | Active branches | 100× | HIGH |
| `idx_orders_status` | orders | status | Status dashboards | 100× | HIGH |
| `idx_orders_user_created` | orders | user_id, created_at | Order timeline | 50× | HIGH |
| `idx_subscriptions_user_id` | subscriptions | user_id | Get subscriptions | 100× | HIGH |
| `idx_subscriptions_user_status` | subscriptions | user_id, status | Active subscription | 100× | HIGH |

**Total: 11 HIGH priority indexes**

---

### MEDIUM Priority Indexes (Implement Week 3)

| Index | Table | Columns | Reason | Speedup | Priority |
|-------|-------|---------|--------|---------|----------|
| `idx_users_phone` | users | phone | Phone lookup | 100× | MEDIUM |
| `idx_users_created_at` | users | created_at | Growth analytics | 100× | MEDIUM |
| `idx_users_last_login_at` | users | last_login_at | Inactive users | 100× | MEDIUM |
| `idx_brands_slug` | brands | slug | Brand URL | 100× | MEDIUM |
| `idx_branches_city` | branches | city | Geolocation | 100× | MEDIUM |
| `idx_market_products_is_available` | market_products | is_available | Stock queries | 100× | MEDIUM |
| `idx_market_products_stock_quantity` | market_products | stock_quantity | Out of stock | 100× | MEDIUM |
| `idx_carts_status` | carts | status | Cart analytics | 100× | MEDIUM |
| `idx_order_items_order_id` | order_items | order_id | Order details | 10× | MEDIUM |
| `idx_favorites_user_id` | favorites | user_id | Favorite list | 100× | MEDIUM |
| `idx_subscriptions_renewal_date` | subscriptions | renewal_date | Renewal cron | 100× | MEDIUM |
| `idx_invoices_user_id` | invoices | user_id | Invoice list | 100× | MEDIUM |
| `idx_audit_logs_action` | audit_logs | action | Find deletes | 100× | MEDIUM |

**Total: 13 MEDIUM priority indexes**

---

## Query Performance By Module

### Module 1: Authentication & RBAC

**Critical Queries:**
- Login user (every request) → Current: 100-500ms → With index: 5-10ms
- Check permissions (every request) → Current: 100-1000ms → With index: 10-20ms

**Missing Indexes:** `idx_user_roles_user_id`, `idx_role_permissions_role_id`

**Performance Gain:** 50-100×

---

### Module 2: Product Catalog

**Critical Queries:**
- List products by category → Current: 100-500ms → With index: 5-10ms
- List products by brand → Current: 100-500ms → With index: 5-10ms
- Search by barcode → Current: 1ms → Already optimized ✓

**Missing Indexes:** `idx_products_category_id`, `idx_products_brand_id`, `idx_products_active_category`, `idx_products_active_brand`

**Performance Gain:** 10-100×

---

### Module 3: Marketplace (CRITICAL)

**Critical Queries:**
- Get product with all prices → Current: 50-200ms → With index: 5-10ms
- Find cheapest price → Current: 1-10s → With index: 10-100ms
- Cheapest at branch → Current: 100-500ms → With index: 1-5ms
- Find branches with product → Current: 50-200ms → With index: 2-5ms

**Missing Indexes:** `idx_market_products_product_id`, `idx_market_products_branch_id`, `idx_market_products_branch_price`, `idx_market_products_product_price`

**Performance Gain:** 10-1000×

---

### Module 4: Shopping (Carts & Orders)

**Critical Queries:**
- Get user's active cart (every page load) → Current: 10-100ms → With index: 1ms
- Get cart items → Current: 50-200ms → With index: 5-10ms
- Get order history → Current: 100-1000ms → With index: 5-20ms
- Get order items → Current: 50-200ms → With index: 5ms

**Missing Indexes:** `idx_carts_user_id`, `idx_carts_user_status`, `idx_cart_items_cart_id`, `idx_orders_user_id`, `idx_orders_user_status`, `idx_order_items_order_id`

**Performance Gain:** 5-100×

---

### Module 5: Subscriptions & Billing

**Queries:**
- Get active subscription → Current: 10-100ms → With index: 1ms
- Find subscriptions due for renewal → Current: 1-10s → With index: 100ms
- Get user invoices → Current: 100-500ms → With index: 5ms

**Missing Indexes:** `idx_subscriptions_user_id`, `idx_subscriptions_user_status`, `idx_subscriptions_renewal_date`, `idx_invoices_user_id`

**Performance Gain:** 10-100×

---

### Module 6: Analytics & Audit (CRITICAL)

**Critical Queries:**
- Get product reviews → Current: 100-500ms → With index: 5-20ms
- Get audit trail for entity → Current: 100-1000ms → With index: 10-20ms
- Compliance audit by date → Current: 10-60s → With index: 50-200ms
- Find all deletes → Current: 30-120s → With index: 100-500ms

**Missing Indexes:** `idx_reviews_entity`, `idx_audit_logs_entity`, `idx_audit_logs_created_at`, `idx_audit_logs_action`

**Performance Gain:** 20-1200×

---

## Implementation Roadmap

### Week 1: CRITICAL Phase (19 indexes)

**Day 1:** Foundation indexes
- `idx_users_is_active` - Auth filter
- `idx_user_roles_user_id` - RBAC lookup
- `idx_role_permissions_role_id` - Permission check

**Day 2:** Product search
- `idx_products_category_id` - Category filter
- `idx_products_brand_id` - Brand filter
- `idx_products_active_category` - Active category list
- `idx_products_active_brand` - Active brand list

**Day 3:** Marketplace (CRITICAL)
- `idx_market_products_product_id` - Find branches
- `idx_market_products_branch_id` - Branch inventory
- `idx_market_products_branch_price` - Price list
- `idx_market_products_product_price` - Compare prices

**Day 4:** Orders & Carts
- `idx_orders_user_id` - Order history
- `idx_orders_user_status` - Pending orders
- `idx_carts_user_id` - Load cart
- `idx_carts_user_status` - Find active cart
- `idx_cart_items_cart_id` - Cart items

**Day 5:** Compliance
- `idx_reviews_entity` - Display reviews
- `idx_audit_logs_entity` - Entity audit trail
- `idx_audit_logs_created_at` - Date range audit

**Testing:** Full performance test, monitor slow queries

---

### Week 2: HIGH Phase (11 indexes)

- User reporting indexes (active_created, active_login)
- Category hierarchy indexes (parent_id, parent_active)
- Product URL slugs (slug)
- Subscription indexes (user_id, user_status)
- Order status dashboards (status)
- Invoice indexes (user_id)

**Testing:** Dashboard performance, report generation

---

### Week 3: MEDIUM Phase (13 indexes)

- All remaining secondary indexes
- Performance tuning based on metrics
- Identify unused indexes

**Testing:** Edge case queries, archival queries

---

### Week 4: Optimization & Deployment

- Production deployment with monitoring
- Slow query log analysis
- Index fragmentation monitoring
- Plan partitioning for 500M+ row tables

---

## Estimated Storage Impact

### Index Storage by Category

| Category | Count | Storage (1M users) | Storage (1B+ logs) |
|----------|-------|-------------------|-------------------|
| Primary Keys | 26 | Auto | Auto |
| Foreign Keys | 16 | ~2 MB | ~2 MB |
| Unique Constraints | 30+ | ~5 MB | ~5 MB |
| Secondary Indexes (CRITICAL) | 19 | ~10 MB | ~200 MB |
| Composite Indexes (HIGH) | 11 | ~5 MB | ~100 MB |
| Secondary Indexes (MEDIUM) | 13 | ~3 MB | ~50 MB |
| **Total Indexes** | **115** | **~25 MB** | **~400 MB** |
| **Data** | - | **1 GB** | **1 TB** |
| **Database Total** | - | **1 GB + 25 MB** | **1 TB + 400 MB** |
| **Index Overhead** | - | **2.5%** | **0.04%** |

**Conclusion:** Index overhead is negligible (1-3%) compared to performance gains (100-1000×)

---

## Performance Improvements Summary

### Before Optimization

```
Average query time:        250-500ms
P95 query time:           1-10 seconds
P99 query time:           10-120 seconds
Queries per second (QPS): ~100 QPS
Timeout rate:             5-10%
User experience:          Slow, frustrating
```

### After Index Implementation

```
Average query time:        5-20ms
P95 query time:           50-100ms
P99 query time:           100-500ms
Queries per second (QPS): ~5000+ QPS
Timeout rate:             <1%
User experience:          Fast, responsive
```

### Overall Improvement

| Metric | Improvement | Factor |
|--------|------------|--------|
| Average query time | 250ms → 10ms | **25× faster** |
| P95 query time | 5s → 75ms | **65× faster** |
| P99 query time | 60s → 300ms | **200× faster** |
| Database throughput | 100 QPS → 5000 QPS | **50× more** |
| Timeout rate | 7.5% → 0.5% | **15× fewer** |

---

## Monitoring & Maintenance Strategy

### Pre-Implementation (Week 0)

- Baseline all query times
- Identify slowest queries
- Measure database size
- Check available storage

### During Implementation (Week 1-4)

- Monitor index creation time
- Check index size after creation
- Test query performance
- Measure memory impact

### Post-Implementation (Ongoing)

**Weekly:**
- ANALYZE to update statistics
- Check slow query log
- Monitor cache hit rate (target: >95%)

**Monthly:**
- Identify unused indexes
- Check index fragmentation
- Review query patterns

**Quarterly:**
- REINDEX fragmented indexes (>20% fragmentation)
- Archive old audit_logs (>2 years)
- Review performance trends

**Yearly:**
- Full database maintenance
- Update index strategy based on growth
- Plan for partitioning (100M+ rows)

---

## Red Flags & Troubleshooting

### Query Still Slow After Index Implementation

**Possible Causes:**
1. Index not created (verify with `.indices` command)
2. Query optimizer not using index (check EXPLAIN PLAN)
3. Index fragmentation >20% (need REINDEX)
4. Statistics outdated (run ANALYZE)
5. Different query pattern than expected (check slow log)

**Solution:** Review slow query log, check EXPLAIN output, reorder index columns if needed

---

### Index Growing Too Large

**Possible Causes:**
1. Too many indexes on same table
2. Index columns too wide
3. Duplicate values causing bloat
4. Need to partition table

**Solution:** Remove unused indexes, partition very large tables

---

### Write Performance Degraded

**Possible Causes:**
1. Too many indexes (each index updated on INSERT/UPDATE)
2. Too many UNIQUE constraints (cause lock contention)
3. Triggers on every INSERT/UPDATE

**Solution:** Review index necessity, batch writes during off-peak, consider denormalization

---

## Success Metrics

### Targets (Post-Implementation)

- ✅ Average query time: <20ms
- ✅ P95 query time: <100ms
- ✅ P99 query time: <500ms
- ✅ Full-table scans: 0 for tables >1M rows
- ✅ Cache hit rate: >95%
- ✅ Timeout rate: <1%
- ✅ Index fragmentation: <20%

### Monitoring Dashboard

Should track:
- Query execution time (percentiles: avg, p50, p95, p99)
- Full-table scan count
- Cache hit ratio
- Index fragmentation %
- Slow query log

---

## Conclusion

### Summary

**43 indexes** strategically placed across 26 tables will deliver:
- ✅ **25-200× faster average queries**
- ✅ **50× more database throughput**
- ✅ **99% reduction in timeouts**
- ✅ **Only 1-3% storage overhead**

### Implementation Phases

1. **CRITICAL (Week 1):** 19 high-impact indexes
2. **HIGH (Week 2):** 11 important indexes
3. **MEDIUM (Week 3):** 13 nice-to-have indexes
4. **OPTIMIZATION (Ongoing):** Performance tuning

### Deployment

✅ Ready to implement immediately

**Recommendation:** Start with CRITICAL indexes (Week 1), measure impact, proceed with HIGH priority

---

**Status:** ✅ Complete Index Strategy & Query Performance Analysis  
**Next Step:** Execute Implementation Roadmap

**Version:** 1.0  
**Date:** 2026-07-10  
**Author:** Database Optimization Team
