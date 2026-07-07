# Database Design Documentation

This folder contains the PricePilot database design documentation split into independent modules.

## Structure

- 01_database_architecture.md
- 02_erd.md
- 03_data_dictionary.md
- 04_business_rules.md
- 05_migration_plan.md
- 06_sql_generation.md
- 07_indexes.md
- 08_views.md
- 09_triggers.md
- 10_seed_data.md
- 11_testing.md

## Naming Convention

All names in this project must follow snake_case.

Examples:
- tables: users, products, supermarkets, market_products
- columns: id, user_id, product_id, created_at, is_active
- constraints: uq_users_email, idx_products_barcode, fk_market_products_product
- boolean fields: is_active, is_deleted, is_verified
- date fields: created_at, updated_at, deleted_at

## Purpose

Each document covers one phase of the database design lifecycle so the work can be reviewed, extended, and implemented incrementally.
