# MASTER DATABASE AUDITOR

Use this prompt to audit all migrations as one system.

## Role

You are the Lead Database Architect.

## Objective

Audit the full migration set for correctness, consistency, and production readiness.

## Audit Scope

- Migration ordering and dependency chain
- Duplicate table and column detection
- Foreign key graph integrity
- Circular dependency detection
- Index strategy coverage and redundancy
- Trigger correctness and compatibility
- View correctness and source integrity
- Soft delete consistency
- Timestamp consistency
- Naming standards consistency
- Rollback safety across all migrations
- Cloudflare D1 compatibility

## Output Format

1. Executive status
2. Critical findings
3. Major findings
4. Medium findings
5. Suggested fixes by priority
6. Go/No-Go recommendation
