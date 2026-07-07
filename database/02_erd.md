# Part 02 — ERD

## Entity Relationships

### One to one
- a user may have one active cart representation in a simplified model.

### One to many
- one supermarket has many branches.
- one category has many products.
- one brand has many products.
- one product can appear in many supermarket or branch pricing contexts.
- one market_product can have many price_history entries.
- one user can have many favorites.
- one cart can have many cart_items.
- one order can have many order_items.
- one user can have many orders.
- one coupon can have many coupon_usage records.

### Many to many
- users and roles.
- roles and permissions.
- offers and their target entities.

## Relationship Rationale

These relationships reflect the business model where the product catalog is centralized while pricing and commercial actions are applied per market or branch.
