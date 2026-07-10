Table Name: reviews

Purpose:
Store user reviews and ratings for products and supermarkets.

Description:
Allows users to rate and review products or supermarkets. Uses polymorphic entity design (entity_type and entity_id) to support multiple entity types.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| user_id | INTEGER | NO | NULL |
| entity_type | TEXT | NO | product |
| entity_id | INTEGER | NO | NULL |
| rating | INTEGER | NO | 5 |
| title | TEXT | YES | NULL |
| comment | TEXT | YES | NULL |
| is_active | BOOLEAN | NO | true |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_reviews_user: user_id REFERENCES users(id) ON DELETE CASCADE

---

UNIQUE CONSTRAINTS:
None (user can review same product multiple times over time, but business logic may enforce once per user)

---

CHECK CONSTRAINTS:
- chk_reviews_entity_type_valid: entity_type IN ('product', 'supermarket')
- chk_reviews_rating_valid: rating >= 1 AND rating <= 5
- chk_reviews_entity_id_positive: entity_id > 0

---

INDEXES:
- idx_reviews_user_id: (user_id) - for user's review history
- idx_reviews_entity: (entity_type, entity_id) - for entity-specific reviews (CRITICAL)
- idx_reviews_is_active: (is_active) - for active reviews
- idx_reviews_created_at: (created_at) - for recent reviews
- idx_reviews_rating: (rating) - for rating distribution

---

RELATIONSHIPS:
PARENT:
- users

CHILD:
- None

---

BUSINESS RULES:
1. Review rating must be 1-5 stars.
2. Entity can be either 'product' or 'supermarket'.
3. User can submit multiple reviews for same entity over time.
4. Business logic (in application) may enforce one active review per user per entity.
5. Reviews can be deactivated (is_active = false) instead of deleted.
6. Deleting user cascades delete of user's reviews.

---

VALIDATION RULES:
1. User_id must reference an existing user.
2. Rating must be an integer between 1 and 5.
3. Entity_type must be 'product' or 'supermarket'.
4. Entity_id must be positive.
5. If entity_type = 'product', entity_id must reference products.id.
6. If entity_type = 'supermarket', entity_id must reference supermarkets.id.

---

SECURITY RULES:
1. Users can only create reviews for entities they've interacted with (business logic).
2. Users can only edit/delete their own reviews.
3. Moderators can deactivate inappropriate reviews.
4. Reviews should be audited.

---

PERFORMANCE NOTES:
1. Composite index (entity_type, entity_id) is CRITICAL for fetching entity's reviews.
2. Index on created_at helps with "recent reviews" queries.
3. Consider caching average rating per entity in denormalized field.
4. Consider materialized view for rating statistics.

---

FUTURE EXPANSION NOTES:
1. Add verified_purchase flag (only verified purchasers can review).
2. Add upvote_count and downvote_count for review helpfulness.
3. Add response from entity_owner for management responses.
4. Add image_urls for review photos.
5. Add review_moderation_status for automated/manual moderation.
6. Add review_score for AI-based sentiment analysis.
7. Add anonymous flag for optional anonymous reviews.
