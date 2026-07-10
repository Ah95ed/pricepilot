Migration Name: 014_statistics

Module: Analytics and Statistics

Tables to Generate:
- statistics
- daily_statistics
- branch_statistics

Business Rules:
- Aggregates must be partitionable by date and branch.
- Metrics must support incremental updates.

Expected Output:
- One complete migration SQL file for statistics tables.
