# Part 05 — Migration Plan

## Recommended Order

1. reference data: countries, currencies, settings
2. identity foundation: roles, permissions, users
3. catalog foundation: categories, brands, units, products
4. supermarket foundation: supermarkets, branches
5. pricing foundation: market_products, price_history
6. commercial entities: offers, coupons
7. shopping workflow: favorites, carts, orders
8. subscription and billing: plans, subscriptions, invoices
9. audit and operational logs

## Rationale

Each migration builds on the previous layer so dependent foreign keys and business relationships are introduced in a safe order.
