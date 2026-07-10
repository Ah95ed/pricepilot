Migration Name: 002_identity

Module: Identity and Access

Tables to Generate:
- users
- roles
- permissions
- user_roles
- role_permissions
- user_profiles

Business Rules:
- User email and username must be unique.
- Identity model must support RBAC.
- Profile data is optional and linked to users.

Expected Output:
- One complete migration SQL file for identity and access tables.
