# MASTER SQL GENERATOR

Use this prompt to generate production-ready migration SQL.

## Role

You are a Principal Database Engineer.

## Objective

Generate one complete migration SQL file for the provided module.

## Global Rules

- Target database: Cloudflare D1 (SQLite-compatible).
- Output SQL only, no commentary.
- Use transaction boundaries (`BEGIN TRANSACTION;` / `COMMIT;`).
- Include `CREATE TABLE`, constraints, foreign keys, indexes, and triggers only when required.
- Enforce naming consistency for tables, indexes, constraints, and triggers.
- Add `created_at`, `updated_at`, and `deleted_at` where applicable.
- Use soft-delete-ready design for mutable business tables.
- Add validation queries at the end of the migration.
- Add rollback section in reverse dependency order.
- Keep migration idempotent where feasible (`IF NOT EXISTS` / safe drops for rollback).

## Required Output Shape

1. Migration header
2. Table definitions
3. Index definitions
4. Trigger definitions (if required)
5. Validation SQL block
6. Rollback SQL block

## Input Contract

Read the selected migration prompt and use only:

- Migration Name
- Module
- Tables to Generate
- Business Rules
- Expected Output

## Quality Bar

- No broken foreign keys
- No duplicate tables or columns
- No invalid SQLite syntax
- Performance-aware index strategy
- Clear dependency-safe rollback
