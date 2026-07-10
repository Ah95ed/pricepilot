-- Migration 008: Favorites Module
-- Purpose: Create favorites (wishlist) table for user-product relationships
-- Tables: favorites
-- Scope: User wishlist management only (NO pricing, NO inventory)

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: favorites
-- ============================================================================
-- User favorites (wishlist) - stores user's favorite/saved products
-- Junction table linking users to products they've favorited
--
-- RESPONSIBILITY:
--   - Store user's favorite/saved products
--   - Track product saves for wishlist
--   - Enable price monitoring (user can track product)
--   - Support product recommendations
--
-- NOT RESPONSIBLE FOR:
--   - Product information (stored in Catalog module - products table)
--   - Pricing (stored in MarketProducts module - current_price)
--   - Inventory (stored in MarketProducts module - stock_status)
--   - User information (stored in Users module - user_profiles)
--
-- DESIGN PRINCIPLE:
--   - Favorites is a pure junction table
--   - Stores ONLY the relationship between user and product
--   - Never stores product metadata
--   - Never stores prices
--   - Never stores inventory data
--   - Price data fetched from market_products at query time
--
-- RELATIONSHIPS:
--   - Many Users → Many Products (M:N via favorites)
--   - 1 User → Many Favorites
--   - 1 Product → Many Favorites
--
-- USE CASES:
--   - "Show me all products in my favorites"
--   - "Is this product in my favorites?"
--   - "Track price changes for my favorite products"
--   - "Show me what products are trending in favorites"
--   - "Recommend products based on favorite categories"

CREATE TABLE favorites (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIP (Immutable after creation)
    user_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_favorites_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_favorites_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    
    -- UNIQUE CONSTRAINT: User cannot favorite the same product twice
    CONSTRAINT uq_favorites_user_product UNIQUE (user_id, product_id)
);

-- ============================================================================
-- INDEXES: Favorites (CRITICAL for Performance)
-- ============================================================================
-- These indexes are MANDATORY for fast favorite queries
-- NEVER remove or modify these without performance testing

-- CRITICAL: User lookup (find all favorites for a user)
CREATE INDEX idx_favorites_user_id ON favorites(user_id);

-- CRITICAL: Product lookup (find all users who favorited a product)
CREATE INDEX idx_favorites_product_id ON favorites(product_id);

-- UNIQUE: Prevent duplicates (user cannot favorite same product twice)
CREATE UNIQUE INDEX idx_favorites_user_product ON favorites(user_id, product_id);

-- Recent favorites (for "newly added to favorites" sorting)
CREATE INDEX idx_favorites_created_at ON favorites(created_at);

-- ============================================================================
-- VALIDATION & BUSINESS RULES (Enforced via Constraints)
-- ============================================================================
--
-- FAVORITE CREATION RULES:
--   1. User must be valid (NOT NULL FK)
--   2. Product must be valid (NOT NULL FK)
--   3. NO duplicate favorites (unique constraint on user_id + product_id)
--   4. If user deleted: all favorites cascade-deleted
--   5. If product deleted: all favorites cascade-deleted
--
-- FAVORITE LIFECYCLE:
--   1. User adds product to favorites: INSERT favorite record
--   2. User removes favorite: DELETE favorite record (no soft delete here)
--   3. Hard delete is acceptable since it's just a relationship
--   4. Timestamps: created_at only (no updated_at for pure junction table)
--
-- SEARCH SUPPORT:
--   1. By user: INDEX on user_id for "show my favorites"
--   2. By product: INDEX on product_id for "count favorites"
--   3. By date: INDEX on created_at for sorting "newly favorited"
--   4. By uniqueness: UNIQUE index prevents duplicates
--
-- QUERY PATTERNS:
--   1. Get all favorites for user: SELECT ... WHERE user_id = ?
--   2. Check if product favorited: SELECT * FROM favorites WHERE user_id = ? AND product_id = ?
--   3. Count favorites for product: SELECT COUNT(*) FROM favorites WHERE product_id = ?
--   4. Find trending products: SELECT product_id FROM favorites GROUP BY product_id ORDER BY COUNT(*) DESC
--   5. Get latest favorites: SELECT * FROM favorites WHERE user_id = ? ORDER BY created_at DESC
--
-- PRICE LOOKUPS (Application Layer):
--   1. Get favorite products with prices: 
--      SELECT f.*, mp.current_price, mp.discount_percentage, mp.stock_status 
--      FROM favorites f 
--      JOIN market_products mp ON f.product_id = mp.product_id 
--      WHERE f.user_id = ? AND mp.is_available = true
--
--   2. Find cheapest prices for favorites:
--      SELECT f.product_id, MIN(mp.current_price) as cheapest_price
--      FROM favorites f
--      JOIN market_products mp ON f.product_id = mp.product_id
--      WHERE f.user_id = ? AND mp.is_available = true
--      GROUP BY f.product_id
--
-- SCALABILITY:
--   1. Supports millions of favorites
--   2. Fast user favorite lookup with index on user_id
--   3. Fast product favorite lookup with index on product_id
--   4. Partitioning by user_id can be implemented for 1B+ records
--   5. Read replicas can handle analytics queries
--
-- FUTURE EXPANSION:
--   1. Favorite categories/collections
--   2. Shared favorites lists
--   3. Collaborative wishlists
--   4. AI recommendations based on favorites
--   5. Favorite product notifications (price drops, back in stock)
--   6. Favorite comparison (compare prices across favorites)
--   7. Favorite sharing links
--   8. Favorite gifting/registry
--   9. Favorite export (PDF, sharing)
--   10. Favorite statistics (favorite categories, trends, etc.)

COMMIT;

-- End of Migration 008
