Table Name: branches

Purpose:
Store individual branch locations for supermarkets.

Description:
Represents individual physical or operational branches of a supermarket. Each branch has its own location, contact information, and manages its own inventory and pricing.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| supermarket_id | INTEGER | NO | NULL |
| name | TEXT | NO | NULL |
| address | TEXT | YES | NULL |
| city | TEXT | YES | NULL |
| latitude | REAL | YES | NULL |
| longitude | REAL | YES | NULL |
| phone | TEXT | YES | NULL |
| email | TEXT | YES | NULL |
| is_active | BOOLEAN | NO | true |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | YES | NULL |
| deleted_at | TIMESTAMP | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_branches_supermarket: supermarket_id REFERENCES supermarkets(id) ON DELETE RESTRICT

---

UNIQUE CONSTRAINTS:
None (branches can have same name under different supermarkets)

---

CHECK CONSTRAINTS:
- chk_branches_name_not_empty: name != ''
- chk_branches_supermarket_id_not_null: supermarket_id IS NOT NULL
- chk_branches_valid_coordinates: (latitude IS NULL AND longitude IS NULL) OR (latitude IS NOT NULL AND longitude IS NOT NULL AND latitude >= -90 AND latitude <= 90 AND longitude >= -180 AND longitude <= 180)

---

INDEXES:
- idx_branches_supermarket_id: (supermarket_id) - for supermarket branch lookup
- idx_branches_city: (city) - for location-based queries
- idx_branches_is_active: (is_active) - for filtering active branches
- idx_branches_coordinates: (latitude, longitude) - for geospatial queries (SPATIAL INDEX)

---

RELATIONSHIPS:
PARENT:
- supermarkets

CHILD:
- market_products (one branch has many product entries)
- orders (one branch receives many orders)
- offers (branch-level offers)

---

BUSINESS RULES:
1. Branch must be associated with a valid supermarket.
2. Branch name must be unique within a supermarket.
3. Branch cannot be deleted if market_products are assigned to it.
4. Branch can be deactivated instead of deleted.
5. Each branch manages its own pricing and inventory.
6. Orders must reference a specific branch.
7. Coordinates (latitude/longitude) should be provided for location-based queries.

---

VALIDATION RULES:
1. Name must not be empty and not exceed 150 characters.
2. Supermarket_id must reference an existing supermarket.
3. Address, if provided, must not exceed 300 characters.
4. City, if provided, must not exceed 100 characters.
5. Latitude must be between -90 and 90 if provided.
6. Longitude must be between -180 and 180 if provided.
7. Both latitude and longitude must be provided together (not one without the other).
8. Phone and email must follow valid formats if provided.

---

SECURITY RULES:
1. Branch changes must be audited in audit_logs.
2. Only system administrators can create or modify branches.
3. Supermarket owners (supermarket_owner role) can modify branches of their supermarket.
4. Branch deletion must be logged.

---

PERFORMANCE NOTES:
1. Index on supermarket_id is critical for fetching branches of a supermarket.
2. SPATIAL INDEX on (latitude, longitude) enables fast proximity queries.
3. Index on city helps with location-based filtering.
4. Consider geohashing for faster distance calculations at scale.
5. Cache active branches by city for quick access.
6. When branches exceed 10k, consider partitioning by region or city.

---

FUTURE EXPANSION NOTES:
1. Add operating hours (open_time, close_time, or hours table).
2. Add branch manager information (manager_id).
3. Add branch image or banner (image_url).
4. Add branch delivery coverage area (coverage_radius_km).
5. Add branch capacity or queue management.
6. Add branch-specific operational status (online/offline).
7. Add parking availability.
8. Add disabled accessibility information.
