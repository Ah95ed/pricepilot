Migration Name: 015_logs

Module: Audit and System Logs

Tables to Generate:
- audit_logs
- system_logs
- error_logs

Business Rules:
- Log tables are append-only.
- Severity and source fields must support filtering.

Expected Output:
- One complete migration SQL file for log tables.
