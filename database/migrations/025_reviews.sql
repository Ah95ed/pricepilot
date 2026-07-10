-- ========================================================
-- Migration 025: Create Reviews Table
-- ========================================================
-- Purpose: User reviews and ratings for products/supermarkets
-- Created: 2026-07-10
-- ========================================================

BEGIN;

CREATE TABLE reviews (
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    user_id INTEGER NOT NULL,
    entity_type TEXT NOT NULL DEFAULT 'product',
    entity_id INTEGER NOT NULL,
    rating INTEGER NOT NULL DEFAULT 5,
    title TEXT,
    comment TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP
);

CREATE TRIGGER fk_reviews_user_check
    BEFORE INSERT ON reviews
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER fk_reviews_user_check_update
    BEFORE UPDATE ON reviews
    BEGIN
        SELECT RAISE(ABORT, 'User does not exist')
        WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = NEW.user_id);
    END;

CREATE TRIGGER chk_reviews_entity_type_valid
    BEFORE INSERT ON reviews
    BEGIN
        SELECT RAISE(ABORT, 'Entity type must be product or supermarket')
        WHERE NEW.entity_type NOT IN ('product', 'supermarket');
    END;

CREATE TRIGGER chk_reviews_entity_type_valid_update
    BEFORE UPDATE ON reviews
    BEGIN
        SELECT RAISE(ABORT, 'Entity type must be product or supermarket')
        WHERE NEW.entity_type NOT IN ('product', 'supermarket');
    END;

CREATE TRIGGER chk_reviews_rating_valid
    BEFORE INSERT ON reviews
    BEGIN
        SELECT RAISE(ABORT, 'Rating must be between 1 and 5')
        WHERE NEW.rating < 1 OR NEW.rating > 5;
    END;

CREATE TRIGGER chk_reviews_rating_valid_update
    BEFORE UPDATE ON reviews
    BEGIN
        SELECT RAISE(ABORT, 'Rating must be between 1 and 5')
        WHERE NEW.rating < 1 OR NEW.rating > 5;
    END;

CREATE TRIGGER chk_reviews_entity_id_positive
    BEFORE INSERT ON reviews
    BEGIN
        SELECT RAISE(ABORT, 'Entity ID must be positive')
        WHERE NEW.entity_id <= 0;
    END;

CREATE TRIGGER chk_reviews_entity_id_positive_update
    BEFORE UPDATE ON reviews
    BEGIN
        SELECT RAISE(ABORT, 'Entity ID must be positive')
        WHERE NEW.entity_id <= 0;
    END;

CREATE INDEX idx_reviews_user_id ON reviews(user_id);
CREATE INDEX idx_reviews_entity ON reviews(entity_type, entity_id);
CREATE INDEX idx_reviews_is_active ON reviews(is_active);
CREATE INDEX idx_reviews_created_at ON reviews(created_at);
CREATE INDEX idx_reviews_rating ON reviews(rating);

COMMIT;
