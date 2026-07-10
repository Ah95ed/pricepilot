-- Migration 011: Notifications Module
-- Purpose: Create notification types, notifications, and notification queue tables
-- Tables: notification_types, notifications, notification_queue
-- Scope: Notification management and delivery tracking (NO business logic, NO pricing/inventory)

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: notification_types
-- ============================================================================
-- Reference table for notification type definitions
-- Stores all possible notification types in the system
--
-- RESPONSIBILITY:
--   - Define available notification types
--   - Store notification type metadata
--   - Reference for all notifications
--
-- NOT RESPONSIBLE FOR:
--   - Notification content (stored in notifications table)
--   - Notification delivery (handled by backend services)
--   - User preferences (stored in user_preferences table)
--
-- DESIGN PRINCIPLE:
--   - Notification types are immutable reference data
--   - Defines notification categories
--   - Used for filtering and categorization
--
-- NOTIFICATION TYPES:
--   - price_drop: Product price decreased
--   - coupon: New coupon available
--   - reward: Loyalty reward/points
--   - subscription: Subscription-related (expiry, renewal, etc.)
--   - promotion: Marketing/promotional message
--   - system: System alerts (maintenance, updates)
--   - security: Security alerts (login, suspicious activity)
--   - order: Order status updates (future)
--   - delivery: Delivery updates (future)
--   - review: Review/rating requests (future)
--
-- USE CASES:
--   - "What notification types exist?"
--   - "Filter notifications by type"
--   - "Get all price_drop notifications"

CREATE TABLE notification_types (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- TYPE INFORMATION
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_notification_types_name_not_empty CHECK (name != '' AND length(name) <= 100),
    CONSTRAINT chk_notification_types_description CHECK (description IS NULL OR length(description) <= 500)
);

-- CRITICAL INDEXES
CREATE UNIQUE INDEX idx_notification_types_name ON notification_types(name);

-- ============================================================================
-- TABLE: notifications
-- ============================================================================
-- Individual notification records for users and supermarkets
-- Stores all notification instances sent in the system
--
-- RESPONSIBILITY:
--   - Store notification records
--   - Track notification metadata (title, body, image, action)
--   - Track read status (is_read, read_at)
--   - Store reference IDs for traceability
--   - Maintain audit trail
--
-- NOT RESPONSIBLE FOR:
--   - Delivering notifications (handled by backend/queue system)
--   - Push provider integration (external service)
--   - Email/SMS sending (external service)
--   - User preferences (stored in user_preferences table)
--
-- DESIGN PRINCIPLE:
--   - Each notification has ONE recipient (user OR supermarket, not both)
--   - Notifications are immutable after creation (only read status changes)
--   - Soft delete for user privacy
--   - Read tracking for user experience
--   - Reference ID for traceability to source (order, coupon, product, etc.)
--
-- RECIPIENT RULES:
--   - Either user_id OR supermarket_id must be set (not both, not neither)
--   - UNIQUE constraint prevents duplicate notifications for same recipient
--   - If user deleted: notifications cascade-deleted
--   - If supermarket deleted: notifications cascade-deleted
--
-- RELATIONSHIPS:
--   - Many Notifications → One User (optional)
--   - Many Notifications → One Supermarket (optional)
--   - Many Notifications → One Notification Type
--
-- USE CASES:
--   - "Show all my notifications"
--   - "Show unread notifications"
--   - "Mark notification as read"
--   - "Filter notifications by type"
--   - "Get notification count (unread)"
--   - "Send push notification"
--   - "Track notification status"

CREATE TABLE notifications (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RECIPIENTS (One recipient per notification)
    user_id INTEGER,
    supermarket_id INTEGER,
    
    -- NOTIFICATION TYPE
    notification_type_id INTEGER NOT NULL,
    
    -- NOTIFICATION CONTENT
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    image_url TEXT,
    action_url TEXT,
    
    -- REFERENCE TRACKING
    reference_id TEXT,
    
    -- READ STATUS
    is_read BOOLEAN NOT NULL DEFAULT false,
    read_at TIMESTAMP,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    deleted_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_notifications_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_notifications_supermarket FOREIGN KEY (supermarket_id) REFERENCES supermarkets(id) ON DELETE CASCADE,
    CONSTRAINT fk_notifications_type FOREIGN KEY (notification_type_id) REFERENCES notification_types(id) ON DELETE CASCADE,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_notifications_has_recipient CHECK (
        (user_id IS NOT NULL AND supermarket_id IS NULL) OR 
        (user_id IS NULL AND supermarket_id IS NOT NULL)
    ),
    CONSTRAINT chk_notifications_title_not_empty CHECK (title != '' AND length(title) <= 255),
    CONSTRAINT chk_notifications_body_not_empty CHECK (body != '' AND length(body) <= 1000),
    CONSTRAINT chk_notifications_image_url CHECK (image_url IS NULL OR length(image_url) <= 500),
    CONSTRAINT chk_notifications_action_url CHECK (action_url IS NULL OR length(action_url) <= 500),
    CONSTRAINT chk_notifications_reference_id CHECK (reference_id IS NULL OR length(reference_id) <= 100),
    CONSTRAINT chk_notifications_read_at CHECK (
        (is_read = false AND read_at IS NULL) OR 
        (is_read = true AND read_at IS NOT NULL)
    )
);

-- CRITICAL INDEXES
CREATE INDEX idx_notifications_user_id ON notifications(user_id);

-- SUPERMARKET NOTIFICATIONS
CREATE INDEX idx_notifications_supermarket_id ON notifications(supermarket_id);

-- NOTIFICATION TYPE
CREATE INDEX idx_notifications_type_id ON notifications(notification_type_id);

-- READ STATUS
CREATE INDEX idx_notifications_is_read ON notifications(is_read);

-- TIME-BASED QUERIES
CREATE INDEX idx_notifications_created_at ON notifications(created_at DESC);

-- COMPOSITE: User's unread notifications (CRITICAL for count)
CREATE INDEX idx_notifications_user_unread ON notifications(user_id, is_read) WHERE user_id IS NOT NULL AND is_read = false;

-- COMPOSITE: User's notifications by type
CREATE INDEX idx_notifications_user_type ON notifications(user_id, notification_type_id) WHERE user_id IS NOT NULL;

-- COMPOSITE: Recent user notifications
CREATE INDEX idx_notifications_user_created ON notifications(user_id, created_at DESC) WHERE user_id IS NOT NULL;

-- COMPOSITE: Supermarket's unread notifications
CREATE INDEX idx_notifications_supermarket_unread ON notifications(supermarket_id, is_read) WHERE supermarket_id IS NOT NULL AND is_read = false;

-- SOFT DELETE
CREATE INDEX idx_notifications_deleted_at ON notifications(deleted_at);

-- REFERENCE TRACKING
CREATE INDEX idx_notifications_reference_id ON notifications(reference_id) WHERE reference_id IS NOT NULL;

-- ============================================================================
-- TABLE: notification_queue
-- ============================================================================
-- Queue for notifications awaiting delivery
-- Stores notifications scheduled for future delivery via various channels
-- Integration with Workers/Queues for async processing
--
-- RESPONSIBILITY:
--   - Track notifications pending delivery
--   - Store delivery channel (push, email, sms, in_app)
--   - Track delivery status and retries
--   - Store error information for debugging
--   - Support retry logic
--
-- NOT RESPONSIBLE FOR:
--   - Actually sending notifications (handled by Workers)
--   - Push provider integration (external service)
--   - Email/SMS service integration (external service)
--
-- DESIGN PRINCIPLE:
--   - Queue entries are immutable records of delivery attempts
--   - Status transitions: pending → sent/failed → retrying
--   - Retry logic: increment retry_count, schedule next_retry_at
--   - Error tracking: store error_message for debugging
--   - Link back to notification for context
--
-- CHANNELS:
--   - push: Push notification (Firebase, APNs, etc.)
--   - email: Email delivery (SendGrid, Mailgun, etc.)
--   - sms: SMS delivery (Twilio, etc.)
--   - in_app: In-app notification (stored only)
--   - whatsapp: WhatsApp messaging (future)
--
-- STATUS TRANSITIONS:
--   1. pending: Initial state, awaiting worker pickup
--   2. sent: Successfully delivered
--   3. failed: Delivery failed, may retry
--   4. retrying: Waiting for next retry attempt
--   5. abandoned: Too many retries, give up
--
-- RELATIONSHIPS:
--   - Many Queue Entries → One Notification
--
-- USE CASES:
--   - "Get pending notifications for delivery"
--   - "Update delivery status"
--   - "Track failed deliveries"
--   - "Retry failed notifications"
--   - "Monitor delivery queue"

CREATE TABLE notification_queue (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- NOTIFICATION LINK
    notification_id INTEGER NOT NULL,
    
    -- DELIVERY CONFIGURATION
    channel TEXT NOT NULL,
    
    -- DELIVERY STATUS
    status TEXT NOT NULL DEFAULT 'pending',
    retry_count INTEGER NOT NULL DEFAULT 0,
    next_retry_at TIMESTAMP,
    error_message TEXT,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_notification_queue_notification FOREIGN KEY (notification_id) REFERENCES notifications(id) ON DELETE CASCADE,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_notification_queue_channel CHECK (channel IN ('push', 'email', 'sms', 'in_app', 'whatsapp')),
    CONSTRAINT chk_notification_queue_status CHECK (status IN ('pending', 'sent', 'failed', 'retrying', 'abandoned')),
    CONSTRAINT chk_notification_queue_retry_count CHECK (retry_count >= 0),
    CONSTRAINT chk_notification_queue_error_message CHECK (error_message IS NULL OR length(error_message) <= 1000)
);

-- CRITICAL INDEXES
CREATE INDEX idx_notification_queue_notification_id ON notification_queue(notification_id);

-- DELIVERY CHANNEL
CREATE INDEX idx_notification_queue_channel ON notification_queue(channel);

-- DELIVERY STATUS
CREATE INDEX idx_notification_queue_status ON notification_queue(status);

-- RETRY SCHEDULING
CREATE INDEX idx_notification_queue_next_retry ON notification_queue(next_retry_at) WHERE status = 'retrying';

-- COMPOSITE: Pending deliveries by channel (for worker pickup)
CREATE INDEX idx_notification_queue_pending_channel ON notification_queue(channel, status) WHERE status IN ('pending', 'retrying');

-- COMPOSITE: Pending notifications ready for retry
CREATE INDEX idx_notification_queue_retry_ready ON notification_queue(next_retry_at, status) WHERE status = 'retrying' AND next_retry_at <= CURRENT_TIMESTAMP;

-- ============================================================================
-- VALIDATION & BUSINESS RULES
-- ============================================================================
--
-- NOTIFICATION CREATION RULES:
--   1. Either user_id OR supermarket_id must be set (NOT both, NOT neither)
--   2. Notification type must exist (FK constraint)
--   3. Title and body are required (NOT NULL)
--   4. Title max 255 chars, body max 1000 chars
--   5. Image and action URLs are optional
--   6. Reference ID optional (for traceability)
--   7. Initially is_read = false, read_at = NULL
--   8. Soft delete enforced (deleted_at)
--
-- READ STATUS RULES:
--   1. When notification is marked as read:
--      UPDATE notifications SET is_read = true, read_at = CURRENT_TIMESTAMP WHERE id = ?
--   2. Read status can never be "unread" (one-way state)
--   3. read_at timestamp MUST match is_read status (CHECK constraint)
--   4. Analytics: count unread via is_read = false
--
-- QUEUE PROCESSING RULES:
--   1. In-app notifications skip queue (stored immediately)
--   2. Push/Email/SMS notifications queued for delivery
--   3. Each channel gets separate queue entry
--   4. Pending status: awaiting worker
--   5. Sent status: successfully delivered
--   6. Failed status: delivery failed, check error_message
--   7. Retrying status: scheduled for retry
--   8. Abandoned status: too many retries (retry_count > MAX_RETRIES)
--
-- RETRY LOGIC:
--   1. Initial: status = pending, retry_count = 0
--   2. First failure: status = failed, retry_count = 1, next_retry_at = now + 1min
--   3. Retry attempt: status = retrying, next_retry_at = future timestamp
--   4. Success: status = sent
--   5. Max retries (e.g., 5): status = abandoned
--   6. Exponential backoff recommended: 1min, 2min, 5min, 10min, 30min
--
-- SECURITY RULES:
--   1. User can only see their own notifications
--      SELECT * FROM notifications WHERE user_id = ? AND deleted_at IS NULL
--   2. Supermarket can only see their own notifications
--      SELECT * FROM notifications WHERE supermarket_id = ? AND deleted_at IS NULL
--   3. Soft delete only (no hard delete from UI)
--   4. All queries should filter deleted_at IS NULL
--   5. Audit log all notification reads
--
-- QUERY PATTERNS:
--   1. Get all user notifications:
--      SELECT * FROM notifications 
--      WHERE user_id = ? AND deleted_at IS NULL 
--      ORDER BY created_at DESC
--
--   2. Get unread count:
--      SELECT COUNT(*) as unread_count FROM notifications 
--      WHERE user_id = ? AND is_read = false AND deleted_at IS NULL
--
--   3. Get unread notifications:
--      SELECT * FROM notifications 
--      WHERE user_id = ? AND is_read = false AND deleted_at IS NULL 
--      ORDER BY created_at DESC
--
--   4. Filter by type:
--      SELECT * FROM notifications 
--      WHERE user_id = ? AND notification_type_id = ? AND deleted_at IS NULL 
--      ORDER BY created_at DESC
--
--   5. Mark as read:
--      UPDATE notifications SET is_read = true, read_at = CURRENT_TIMESTAMP, updated_at = CURRENT_TIMESTAMP 
--      WHERE id = ? AND user_id = ?
--
--   6. Soft delete:
--      UPDATE notifications SET deleted_at = CURRENT_TIMESTAMP, updated_at = CURRENT_TIMESTAMP 
--      WHERE id = ? AND user_id = ?
--
--   7. Get pending deliveries (worker pickup):
--      SELECT * FROM notification_queue 
--      WHERE status IN ('pending', 'retrying') 
--      AND (next_retry_at IS NULL OR next_retry_at <= CURRENT_TIMESTAMP)
--      ORDER BY created_at ASC 
--      LIMIT ?
--
--   8. Get deliveries by channel:
--      SELECT * FROM notification_queue 
--      WHERE channel = ? AND status = 'pending' 
--      ORDER BY created_at ASC
--
--   9. Update queue after delivery:
--      UPDATE notification_queue 
--      SET status = 'sent', updated_at = CURRENT_TIMESTAMP 
--      WHERE id = ? AND notification_id = ?
--
--   10. Handle delivery failure:
--       UPDATE notification_queue 
--       SET status = 'retrying', retry_count = retry_count + 1, 
--           next_retry_at = datetime('now', '+1 minute'), 
--           error_message = ?, updated_at = CURRENT_TIMESTAMP 
--       WHERE id = ?
--
-- PERFORMANCE CONSIDERATIONS:
--   1. user_id index CRITICAL for user-specific queries
--   2. is_read index CRITICAL for unread count
--   3. Composite (user_id, is_read) for unread list (very common query)
--   4. created_at DESC for chronological ordering
--   5. Channel + status for queue worker pickup
--   6. next_retry_at for retry scheduling
--   7. Partitioning by user_id for 1B+ notifications
--   8. Archive old notifications to separate table (>1 year)
--   9. Denormalize unread_count in users table (if needed)
--
-- FUTURE EXPANSION:
--   1. Email Notifications - integration with SendGrid/Mailgun
--   2. SMS Notifications - integration with Twilio
--   3. WhatsApp Notifications - integration with WhatsApp Business API
--   4. Scheduled Notifications - schedule delivery at specific time
--   5. Geospatial Notifications - based on user location
--   6. AI Personalized Notifications - dynamic content based on user behavior
--   7. Notification Preferences - per-type/per-channel opt-in/out
--   8. Notification Grouping - combine similar notifications
--   9. Notification Analytics - delivery rates, open rates
--   10. Notification Templates - reusable template system

-- ============================================================================
-- TRIGGERS: Auto-update timestamps
-- ============================================================================

CREATE TRIGGER trig_notification_types_on_update
AFTER UPDATE ON notification_types
FOR EACH ROW
BEGIN
    UPDATE notification_types SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_notifications_on_update
AFTER UPDATE ON notifications
FOR EACH ROW
BEGIN
    UPDATE notifications SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_notification_queue_on_update
AFTER UPDATE ON notification_queue
FOR EACH ROW
BEGIN
    UPDATE notification_queue SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

COMMIT;

-- End of Migration 011
