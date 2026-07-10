-- Migration 009: Shopping Cart Module
-- Purpose: Create shopping cart and cart items tables for user shopping workflows
-- Tables: shopping_carts, cart_items
-- Scope: User shopping intent management (NO pricing storage, NO inventory reservation)

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: shopping_carts
-- ============================================================================
-- User shopping cart - stores user's shopping intent
-- One active cart per user (1:1 relationship with users)
--
-- RESPONSIBILITY:
--   - Store user's shopping cart
--   - Track cart metadata (item count, estimated total, last update)
--   - Maintain cart status
--   - Store audit trail
--
-- NOT RESPONSIBLE FOR:
--   - Product information (stored in Catalog module - products table)
--   - Pricing (stored in MarketProducts module - current_price)
--   - Inventory (stored in MarketProducts module - available_quantity)
--   - Individual items (stored in cart_items table)
--
-- DESIGN PRINCIPLE:
--   - Shopping cart is a pure container for user shopping intent
--   - Stores ONLY metadata and relationships
--   - Never stores fixed prices (prices fetched from market_products at query time)
--   - Never reserves or reduces inventory
--   - One active cart per user
--
-- RELATIONSHIPS:
--   - 1:1 with users (each user has max 1 active cart)
--   - 1:* with cart_items (cart contains many items)
--
-- USE CASES:
--   - "Show me my shopping cart"
--   - "How many items in my cart?"
--   - "What is my estimated total?"
--   - "When was my cart last updated?"
--   - "Find cheapest market for my cart"
--   - "Split cart across multiple markets for best price"

CREATE TABLE shopping_carts (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- LINK TO USER (1:1 relationship)
    user_id INTEGER NOT NULL UNIQUE,
    
    -- CART METADATA
    total_items INTEGER NOT NULL DEFAULT 0,
    estimated_total_price DECIMAL(12, 2) DEFAULT 0.00,
    
    -- PRICE TRACKING
    last_price_update_at TIMESTAMP,
    
    -- CART STATUS
    status TEXT NOT NULL DEFAULT 'active',
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_shopping_carts_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_shopping_carts_total_items CHECK (total_items >= 0),
    CONSTRAINT chk_shopping_carts_estimated_total CHECK (estimated_total_price >= 0),
    CONSTRAINT chk_shopping_carts_status CHECK (status IN ('active', 'abandoned', 'converted'))
);

-- CRITICAL INDEXES
CREATE UNIQUE INDEX idx_shopping_carts_user_id ON shopping_carts(user_id);

-- STATUS INDEXES
CREATE INDEX idx_shopping_carts_status ON shopping_carts(status);
CREATE INDEX idx_shopping_carts_last_price_update_at ON shopping_carts(last_price_update_at);

-- SOFT DELETE
CREATE INDEX idx_shopping_carts_deleted_at ON shopping_carts(deleted_at);

-- ============================================================================
-- TABLE: cart_items
-- ============================================================================
-- Individual items in shopping cart
-- Junction table linking carts to products with quantity and notes
--
-- RESPONSIBILITY:
--   - Store individual cart items
--   - Track product quantity in cart
--   - Store user notes/special requests for items
--   - Track add/update timestamps
--
-- NOT RESPONSIBLE FOR:
--   - Product information (stored in products table)
--   - Pricing (stored in market_products table)
--   - Inventory status (stored in market_products table)
--   - Cart metadata (stored in shopping_carts table)
--
-- DESIGN PRINCIPLE:
--   - Each item is a product + quantity combination in a cart
--   - No duplicate products per cart (UNIQUE on cart_id + product_id)
--   - Adding same product again increases quantity (not a new record)
--   - Notes support for special requests/preferences
--   - No price storage - prices always fetched from market_products
--
-- DUPLICATE PREVENTION:
--   - UNIQUE(cart_id, product_id) prevents product duplication
--   - When same product added again, UPDATE quantity instead of INSERT
--   - Application layer handles: IF EXISTS UPDATE ELSE INSERT
--
-- RELATIONSHIPS:
--   - Many Items → One Cart
--   - Many Items → One Product
--   - Item quantity can be any positive integer
--
-- USE CASES:
--   - "Add product to cart"
--   - "Remove product from cart"
--   - "Update product quantity"
--   - "Add special instructions for product"
--   - "Show all items in my cart with prices"

CREATE TABLE cart_items (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIPS
    cart_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    
    -- ITEM DETAILS
    quantity INTEGER NOT NULL,
    notes TEXT,
    
    -- AUDIT TRAIL
    added_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_cart_items_cart FOREIGN KEY (cart_id) REFERENCES shopping_carts(id) ON DELETE CASCADE,
    CONSTRAINT fk_cart_items_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    
    -- UNIQUE CONSTRAINT: No duplicate products per cart
    CONSTRAINT uq_cart_items_cart_product UNIQUE (cart_id, product_id),
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_cart_items_quantity CHECK (quantity > 0),
    CONSTRAINT chk_cart_items_notes CHECK (notes IS NULL OR length(notes) <= 500)
);

-- CRITICAL INDEXES
CREATE INDEX idx_cart_items_cart_id ON cart_items(cart_id);

-- PRODUCT LOOKUP
CREATE INDEX idx_cart_items_product_id ON cart_items(product_id);

-- UNIQUE: Prevent duplicates (product cannot appear twice in same cart)
CREATE UNIQUE INDEX idx_cart_items_cart_product ON cart_items(cart_id, product_id);

-- SORTING & FILTERING
CREATE INDEX idx_cart_items_added_at ON cart_items(added_at);

-- SOFT DELETE
CREATE INDEX idx_cart_items_deleted_at ON cart_items(deleted_at);

-- ============================================================================
-- VALIDATION & BUSINESS RULES
-- ============================================================================
--
-- SHOPPING CART RULES:
--   1. Each user has at most ONE active shopping cart
--   2. Cart can be 'active', 'abandoned', or 'converted'
--   3. Only 'active' carts are accessible for editing
--   4. Soft delete is enforced (deleted_at)
--   5. Abandoned carts tracked for analytics
--   6. Converted carts indicate order was created
--
-- CART ITEM RULES:
--   1. Each product appears at most once per cart
--   2. Quantity must be positive (> 0)
--   3. Notes are optional (max 500 chars)
--   4. Same product added twice = quantity update (not new record)
--   5. Deleting cart cascades to all items
--   6. Deleting product cascades to cart items
--   7. Soft delete on items for historical tracking
--
-- PRICING STRATEGY (Application Layer):
--   1. Get cart items: SELECT * FROM cart_items WHERE cart_id = ?
--   2. Get current prices: SELECT current_price FROM market_products WHERE product_id IN (...)
--   3. Calculate totals in application (prices change frequently)
--   4. Store estimated_total in shopping_carts (for UI/UX only, not source of truth)
--   5. Always recalculate before order placement
--
-- ADDING ITEMS TO CART:
--   1. Check if cart exists: SELECT * FROM shopping_carts WHERE user_id = ? AND status = 'active'
--   2. Create if not exists: INSERT INTO shopping_carts (user_id, status) VALUES (?, 'active')
--   3. Check if product already in cart: SELECT * FROM cart_items WHERE cart_id = ? AND product_id = ?
--   4. If EXISTS: UPDATE cart_items SET quantity = quantity + ?, updated_at = CURRENT_TIMESTAMP
--   5. If NOT EXISTS: INSERT INTO cart_items (cart_id, product_id, quantity, notes) VALUES (?, ?, ?, ?)
--   6. Update cart: UPDATE shopping_carts SET total_items = (SELECT SUM(quantity) FROM cart_items WHERE cart_id = ?), updated_at = CURRENT_TIMESTAMP
--
-- REMOVING ITEMS FROM CART:
--   1. DELETE FROM cart_items WHERE cart_id = ? AND product_id = ?
--   2. If cart is empty: Mark as 'abandoned' OR keep for future
--   3. Update cart totals: UPDATE shopping_carts SET total_items = ...
--
-- UPDATING QUANTITY:
--   1. UPDATE cart_items SET quantity = ?, updated_at = CURRENT_TIMESTAMP WHERE cart_id = ? AND product_id = ?
--   2. If quantity becomes 0: DELETE or SET quantity to 0 (design choice)
--   3. Update cart totals
--
-- PRICE CALCULATION (QUERY PATTERNS):
--   1. Cart with current prices:
--      SELECT ci.id, ci.product_id, ci.quantity, ci.notes, mp.current_price, 
--             (ci.quantity * mp.current_price) as subtotal
--      FROM cart_items ci
--      JOIN market_products mp ON ci.product_id = mp.product_id
--      WHERE ci.cart_id = ? AND mp.is_available = true
--
--   2. Find cheapest markets for cart:
--      SELECT ci.product_id, ci.quantity, mp.branch_id, b.supermarket_id, mp.current_price,
--             (ci.quantity * mp.current_price) as subtotal
--      FROM cart_items ci
--      JOIN market_products mp ON ci.product_id = mp.product_id
--      JOIN branches b ON mp.branch_id = b.id
--      WHERE ci.cart_id = ? AND mp.is_available = true
--      ORDER BY b.supermarket_id, mp.current_price
--
--   3. Split cart across markets:
--      SELECT ci.product_id, ci.quantity, b.supermarket_id, SUM(mp.current_price * ci.quantity) as total
--      FROM cart_items ci
--      JOIN market_products mp ON ci.product_id = mp.product_id
--      JOIN branches b ON mp.branch_id = b.id
--      WHERE ci.cart_id = ?
--      GROUP BY ci.product_id, b.supermarket_id
--      ORDER BY total ASC
--
--   4. Recommended single market:
--      SELECT b.supermarket_id, SUM(mp.current_price * ci.quantity) as total
--      FROM cart_items ci
--      JOIN market_products mp ON ci.product_id = mp.product_id
--      JOIN branches b ON mp.branch_id = b.id
--      WHERE ci.cart_id = ?
--      GROUP BY b.supermarket_id
--      ORDER BY total ASC
--      LIMIT 1
--
-- CART STATUS TRANSITIONS:
--   1. active → abandoned: User inactive for X days or manual
--   2. active → converted: Order created from cart
--   3. abandoned → active: User reopens cart (UPDATE status = 'active')
--   4. Soft delete (deleted_at): User explicitly deletes cart
--
-- SCALABILITY:
--   1. Supports millions of active carts
--   2. Fast item lookup with index on cart_id
--   3. Prevents duplicates with unique index
--   4. Soft delete for historical analysis
--   5. Partitioning by user_id possible for 1B+ records
--   6. Archive abandoned carts to separate table
--
-- FUTURE EXPANSION:
--   1. Multiple shopping lists (not just one cart)
--   2. Shared carts (family, group shopping)
--   3. Recurring shopping (save cart template)
--   4. Cart comparison (same cart, different markets)
--   5. Smart suggestions (based on cart history)
--   6. Voice shopping integration
--   7. AI shopping assistant
--   8. Cart sharing links
--   9. Cart export (PDF, list)
--   10. Saved carts (template/history)

-- ============================================================================
-- TRIGGERS: Auto-update timestamps
-- ============================================================================

CREATE TRIGGER trig_shopping_carts_on_update
AFTER UPDATE ON shopping_carts
FOR EACH ROW
BEGIN
    UPDATE shopping_carts SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_cart_items_on_update
AFTER UPDATE ON cart_items
FOR EACH ROW
BEGIN
    UPDATE cart_items SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

COMMIT;

-- End of Migration 009
