# Database Prompt Kit

This folder contains reusable prompt templates for database work.

## Structure

- `MASTER_SQL_GENERATOR.md`: Global rules for generating migration SQL.
- `MASTER_SQL_REVIEWER.md`: Global rules for reviewing and auto-fixing SQL.
- `MASTER_DATABASE_AUDITOR.md`: Global prompts for cross-migration database audits.
- `MASTER_DATABASE_TESTER.md`: Global prompts for database validation and test generation.
- `migrations/*.md`: Module-specific prompt inputs.

## How To Use

1. Pick a migration prompt from `migrations/`.
2. Combine it with `MASTER_SQL_GENERATOR.md` to generate SQL.
3. Run `MASTER_SQL_REVIEWER.md` to review and auto-fix generated SQL.
4. Run `MASTER_DATABASE_AUDITOR.md` for whole-schema checks.
5. Run `MASTER_DATABASE_TESTER.md` to generate and validate tests.

## Usage Order

1. `MASTER_SQL_GENERATOR.md` + one migration prompt
2. `MASTER_SQL_REVIEWER.md`
3. `MASTER_DATABASE_AUDITOR.md`
4. `MASTER_DATABASE_TESTER.md`

## Notes

- Master files hold global rules.
- Migration files stay short and module-specific.
- Avoid duplicating global rules inside migration prompts.
