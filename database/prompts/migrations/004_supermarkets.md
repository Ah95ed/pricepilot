Migration Name: 004_supermarkets

Module: Supermarket and Branch Management

Tables to Generate:
- supermarkets
- branches
- branch_locations
- market_settings
- market_contacts

Business Rules:
- One supermarket can have many branches.
- Each branch can have one location profile.
- Market settings are branch-level and unique per branch.

Expected Output:
- One complete migration SQL file for supermarket and branch tables.
