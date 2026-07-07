# Part 01 — Database Architecture

## Overview

PricePilot uses a modular database architecture designed for a multi-supermarket, multi-branch retail system.

## Modules

### 1. identity module
Responsible for users, roles, permissions, and authentication-related identity data.

### 2. catalog module
Responsible for products, categories, brands, units, and product master data.

### 3. supermarket module
Responsible for supermarkets, branches, locations, and branch-level business context.

### 4. pricing module
Responsible for prices, price history, and market-specific product pricing.

### 5. shopping module
Responsible for carts, orders, order items, favorites, and shopping workflows.

### 6. subscription module
Responsible for subscription plans, subscriptions, invoices, and billing-related entities.

### 7. coupon module
Responsible for coupons, promotion rules, and coupon usage tracking.

### 8. analytics module
Responsible for search logs, audit logs, review aggregation, and reporting-oriented data.

### 9. system module
Responsible for reference data, settings, currencies, countries, and global configuration.

## Design Principles

- product is created once and priced many times.
- pricing is stored per supermarket or branch rather than on the central product record.
- core business entities should support auditability and soft delete where appropriate.
- the design should remain scalable for future modules such as loyalty, delivery, and ai-driven price analysis.
