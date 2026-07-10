-- Migration 010: Search Module
-- Purpose: Create search history, popular searches, and search keywords analytics tables
-- Tables: search_history, popular_searches, search_keywords
-- Scope: Search data analytics and user search experience improvement (NO product/pricing storage)

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: search_history
-- ============================================================================
-- User search history - immutable audit log of all searches
-- Stores every search query for analytics and personalization
--
-- RESPONSIBILITY:
--   - Record every user search
--   - Track search type (text, barcode, brand, category, voice, AI)
--   - Store search text and results count
--   - Maintain audit trail of search activity
--
-- NOT RESPONSIBLE FOR:
--   - Product information (stored in Catalog module - products table)
--   - Pricing (stored in MarketProducts module)
--   - Search results (queries against products table done at runtime)
--   - User information (stored in Identity module)
--
-- DESIGN PRINCIPLE:
--   - Search history is an immutable audit log
--   - Appends only, no updates
--   - Never stores product data
--   - Never stores prices
--   - Privacy-respecting with user deletion support
--
-- RELATIONSHIPS:
--   - Many Searches → One User
--   - 1 User → Many Searches
--
-- USE CASES:
--   - "Show me my search history"
--   - "What did I search last week?"
--   - "Find trending search terms"
--   - "Analyze search behavior"
--   - "Provide personalized suggestions"
--   - "Enable autocomplete"
--   - "Support for voice search queries"
--   - "Support for AI search queries"

CREATE TABLE search_history (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIP
    user_id INTEGER NOT NULL,
    
    -- SEARCH DATA
    search_text TEXT NOT NULL,
    search_type TEXT NOT NULL DEFAULT 'text',
    results_count INTEGER,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_search_history_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_search_history_text_not_empty CHECK (search_text != '' AND length(search_text) <= 500),
    CONSTRAINT chk_search_history_type CHECK (search_type IN ('text', 'barcode', 'brand', 'category', 'voice', 'ai')),
    CONSTRAINT chk_search_history_results_count CHECK (results_count IS NULL OR results_count >= 0)
);

-- CRITICAL INDEXES
CREATE INDEX idx_search_history_search_text ON search_history(search_text);

-- USER LOOKUP
CREATE INDEX idx_search_history_user_id ON search_history(user_id);

-- TIME-BASED QUERIES
CREATE INDEX idx_search_history_created_at ON search_history(created_at);

-- SEARCH TYPE FILTERING
CREATE INDEX idx_search_history_search_type ON search_history(search_type);

-- COMPOSITE: User's recent searches
CREATE INDEX idx_search_history_user_created ON search_history(user_id, created_at DESC);

-- SOFT DELETE
CREATE INDEX idx_search_history_deleted_at ON search_history(deleted_at);

-- ============================================================================
-- TABLE: popular_searches
-- ============================================================================
-- Aggregate popular search terms across all users
-- Tracks most searched keywords for recommendations and trending
--
-- RESPONSIBILITY:
--   - Store popular/trending search keywords
--   - Track search frequency (count)
--   - Maintain popularity rankings
--   - Link to products (optional)
--
-- NOT RESPONSIBLE FOR:
--   - User search history (stored in search_history table)
--   - Product information (stored in products table)
--   - Individual user data
--
-- DESIGN PRINCIPLE:
--   - Popular searches are aggregated (deduplicated) keywords
--   - Counts are updated, never deleted
--   - Immutable collection for analytics
--   - Snapshot of trending search terms
--
-- DUPLICATE PREVENTION:
--   - UNIQUE constraint on search_text prevents duplicates
--   - Updates increment count, no new records
--   - When search_text appears: IF EXISTS UPDATE count ELSE INSERT
--
-- RELATIONSHIPS:
--   - Many Popular Searches could link to Products (optional)
--   - Many Searches aggregate from search_history
--
-- USE CASES:
--   - "Show trending searches"
--   - "What are users searching for most?"
--   - "Recommend popular products based on search"
--   - "Display trending categories"
--   - "Fuel autocomplete suggestions"

CREATE TABLE popular_searches (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- KEYWORD DATA
    search_text TEXT NOT NULL UNIQUE,
    search_count INTEGER NOT NULL DEFAULT 1,
    
    -- OPTIONAL PRODUCT LINK
    product_id INTEGER,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_popular_searches_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_popular_searches_text_not_empty CHECK (search_text != '' AND length(search_text) <= 500),
    CONSTRAINT chk_popular_searches_count CHECK (search_count >= 1)
);

-- CRITICAL INDEXES
CREATE UNIQUE INDEX idx_popular_searches_search_text ON popular_searches(search_text);

-- RANKING BY POPULARITY
CREATE INDEX idx_popular_searches_count ON popular_searches(search_count DESC);

-- PRODUCT LOOKUP
CREATE INDEX idx_popular_searches_product_id ON popular_searches(product_id);

-- COMPOSITE: Top searches
CREATE INDEX idx_popular_searches_count_created ON popular_searches(search_count DESC, created_at DESC);

-- ============================================================================
-- TABLE: search_keywords
-- ============================================================================
-- Aggregated keywords with usage statistics and trends
-- Extracted from search_history for analytics
--
-- RESPONSIBILITY:
--   - Store individual keyword usage statistics
--   - Track keyword frequency
--   - Maintain keyword trends over time
--   - Support trending keyword queries
--
-- NOT RESPONSIBLE FOR:
--   - Full search query history (stored in search_history)
--   - User-specific data
--   - Product information
--
-- DESIGN PRINCIPLE:
--   - Keywords are atomic searchable terms
--   - Counts updated incrementally
--   - Trends tracked by timestamp
--   - Used for autocomplete and suggestions
--
-- DUPLICATE PREVENTION:
--   - UNIQUE constraint on keyword
--   - Updates increment count
--   - Used for: IF EXISTS UPDATE ELSE INSERT
--
-- RELATIONSHIPS:
--   - Aggregation of search_history
--   - Many keywords extracted from multiple searches
--
-- USE CASES:
--   - "Auto-complete suggestions"
--   - "Trending keywords"
--   - "Keyword frequency analysis"
--   - "Search pattern analysis"
--   - "AI training data"

CREATE TABLE search_keywords (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- KEYWORD DATA
    keyword TEXT NOT NULL UNIQUE,
    keyword_count INTEGER NOT NULL DEFAULT 1,
    
    -- TREND TRACKING
    last_searched_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_search_keywords_keyword_not_empty CHECK (keyword != '' AND length(keyword) <= 500),
    CONSTRAINT chk_search_keywords_count CHECK (keyword_count >= 1)
);

-- CRITICAL INDEXES
CREATE UNIQUE INDEX idx_search_keywords_keyword ON search_keywords(keyword);

-- TRENDING BY FREQUENCY
CREATE INDEX idx_search_keywords_count ON search_keywords(keyword_count DESC);

-- TRENDING BY TIME
CREATE INDEX idx_search_keywords_last_searched ON search_keywords(last_searched_at DESC);

-- COMPOSITE: Trending keywords (recent + popular)
CREATE INDEX idx_search_keywords_trending ON search_keywords(keyword_count DESC, last_searched_at DESC);

-- ============================================================================
-- VALIDATION & BUSINESS RULES
-- ============================================================================
--
-- SEARCH RECORDING RULES:
--   1. Every search must be logged (no exceptions)
--   2. Empty search strings NOT allowed
--   3. Search text max 500 characters
--   4. Search type must be valid (text/barcode/brand/category/voice/ai)
--   5. Results count optional (may be populated after search)
--   6. User_id is required
--   7. Immutable after creation (audit trail)
--   8. Soft delete only (no hard delete for analytics)
--
-- POPULAR SEARCHES RULES:
--   1. Each search term appears only once (UNIQUE)
--   2. Count never decreases, only increments
--   3. Never deleted (just archived)
--   4. Product link is optional (may not find matching product)
--   5. Updated on every matching search
--   6. Ordered by search_count DESC for popularity
--
-- KEYWORDS RULES:
--   1. Each keyword appears only once (UNIQUE)
--   2. Count increments with every search containing keyword
--   3. Extracted from search_history as aggregation
--   4. Never deleted (analytical record)
--   5. Last_searched_at updates on each occurrence
--   6. Supports trending analysis (recent + popular)
--
-- SEARCH WORKFLOW:
--   1. User enters search query
--   2. Application validates non-empty
--   3. Application inserts into search_history
--      INSERT INTO search_history (user_id, search_text, search_type) VALUES (?, ?, ?)
--   4. Asynchronously update popular_searches:
--      SELECT * FROM popular_searches WHERE search_text = ?
--      IF EXISTS: UPDATE popular_searches SET search_count = search_count + 1, updated_at = CURRENT_TIMESTAMP
--      ELSE: INSERT INTO popular_searches (search_text, search_count) VALUES (?, 1)
--   5. Asynchronously extract and update keywords (if needed for AI):
--      SELECT * FROM search_keywords WHERE keyword = ?
--      IF EXISTS: UPDATE search_keywords SET keyword_count = keyword_count + 1, last_searched_at = CURRENT_TIMESTAMP, updated_at = CURRENT_TIMESTAMP
--      ELSE: INSERT INTO search_keywords (keyword, keyword_count) VALUES (?, 1)
--
-- PRIVACY & SECURITY:
--   1. User can view only their own search_history
--   2. User can delete their search records (soft delete via deleted_at)
--   3. Popular searches are public (aggregate data)
--   4. Keywords are public (aggregate data)
--   5. No personal data in search_keywords
--   6. Audit trail maintained for compliance
--
-- QUERY PATTERNS:
--   1. User's search history:
--      SELECT * FROM search_history 
--      WHERE user_id = ? AND deleted_at IS NULL 
--      ORDER BY created_at DESC
--
--   2. Trending searches:
--      SELECT search_text, search_count FROM popular_searches 
--      ORDER BY search_count DESC 
--      LIMIT 10
--
--   3. Autocomplete suggestions:
--      SELECT search_text FROM popular_searches 
--      WHERE search_text LIKE ?
--      ORDER BY search_count DESC 
--      LIMIT 5
--
--   4. Search type breakdown:
--      SELECT search_type, COUNT(*) as count 
--      FROM search_history 
--      WHERE user_id = ?
--      GROUP BY search_type
--
--   5. Recent searches:
--      SELECT search_text FROM search_history 
--      WHERE user_id = ? AND deleted_at IS NULL 
--      ORDER BY created_at DESC 
--      LIMIT 5
--
--   6. Popular keywords:
--      SELECT keyword, keyword_count FROM search_keywords 
--      ORDER BY keyword_count DESC 
--      LIMIT 20
--
--   7. Trending keywords (recent + popular):
--      SELECT keyword, keyword_count FROM search_keywords 
--      ORDER BY keyword_count DESC, last_searched_at DESC 
--      LIMIT 10
--
--   8. Search analytics by date:
--      SELECT DATE(created_at) as search_date, COUNT(*) as search_count 
--      FROM search_history 
--      WHERE user_id = ? 
--      GROUP BY DATE(created_at) 
--      ORDER BY search_date DESC
--
-- PERFORMANCE CONSIDERATIONS:
--   1. search_text index CRITICAL for autocomplete (substring matching)
--   2. search_count DESC index for ranking/sorting
--   3. User_id + created_at composite for user's recent searches
--   4. Keyword_count DESC + last_searched_at for trending analysis
--   5. Partitioning by user_id for 1B+ search records
--   6. Archive old search_history to separate table (>6 months)
--   7. Popular_searches and search_keywords are small (thousands, not billions)
--
-- FUTURE EXPANSION:
--   1. AI Search - semantic similarity, embeddings
--   2. Voice Search - phonetic transcription storage
--   3. Image Search - image hash storage
--   4. OCR Search - extracted text from images
--   5. Natural Language Search - intent extraction
--   6. Recommendation Engine - "users who searched X also bought Y"
--   7. Trending Products - map searches to products
--   8. Search Analytics Dashboard - visualizations
--   9. Auto-correct/Spell Check - search text normalization
--   10. Personalized Suggestions - user preference-based

-- ============================================================================
-- TRIGGERS: Auto-update timestamps
-- ============================================================================

CREATE TRIGGER trig_popular_searches_on_update
AFTER UPDATE ON popular_searches
FOR EACH ROW
BEGIN
    UPDATE popular_searches SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_search_keywords_on_update
AFTER UPDATE ON search_keywords
FOR EACH ROW
BEGIN
    UPDATE search_keywords SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

COMMIT;

-- End of Migration 010
