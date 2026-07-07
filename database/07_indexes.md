# Part 07 — Index Strategy

## Suggested Indexes

- users: email, status
- products: barcode, category_id, brand_id
- supermarkets: name, slug
- branches: supermarket_id, city
- market_products: product_id, branch_id, price
- price_history: market_product_id, changed_at
- orders: user_id, status, created_at
- coupons: code, status, expiry_date
- reviews: target_type, target_id

## Purpose

Indexes improve lookup speed for searches, filtering, pricing comparisons, and reporting.
