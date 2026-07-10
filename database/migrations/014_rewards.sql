-- Migration 014: Rewards & Loyalty Module
-- Purpose: Create loyalty rewards system with points, levels, and achievements
-- Tables: reward_rules, reward_levels, user_rewards, reward_transactions, achievement_definitions, user_achievements
-- Scope: User reward points, level progression, achievement tracking, immutable transaction history

BEGIN TRANSACTION;

-- ============================================================================
-- TABLE: reward_rules
-- ============================================================================
-- Define all reward earning rules
-- Configurable rules for when/how users earn points
--
-- RESPONSIBILITY:
--   - Store reward rule definitions
--   - Define point earning triggers
--   - Manage rule activation/deactivation
--
-- NOT RESPONSIBLE FOR:
--   - Applying rules (backend responsibility)
--   - User point balance (stored in user_rewards)
--   - Transaction history (stored in reward_transactions)
--
-- DESIGN PRINCIPLE:
--   - Rules are configurable without schema changes
--   - Multiple rules per action type (future flexibility)
--   - Enable/disable rules without data loss
--
-- RULE TYPES:
--   - search: Points for search actions
--   - favorite: Points for saving favorites
--   - coupon_used: Points for coupon redemption
--   - daily_visit: Points for daily login
--   - purchase: Points for transaction
--   - referral: Points for referrals
--
-- USE CASES:
--   - "Get all active rules"
--   - "Calculate points for action"
--   - "List rules by type"

CREATE TABLE reward_rules (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RULE DEFINITION
    rule_type TEXT NOT NULL,
    description TEXT,
    action_name TEXT NOT NULL,
    
    -- RULE CONFIGURATION
    trigger_condition TEXT,
    trigger_value INTEGER,
    points_awarded INTEGER NOT NULL,
    
    -- ACTIVATION
    is_active BOOLEAN NOT NULL DEFAULT true,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_reward_rules_type CHECK (rule_type IN ('search', 'favorite', 'coupon_used', 'daily_visit', 'purchase', 'referral', 'achievement')),
    CONSTRAINT chk_reward_rules_action_name CHECK (action_name != '' AND length(action_name) <= 100),
    CONSTRAINT chk_reward_rules_points CHECK (points_awarded > 0),
    CONSTRAINT chk_reward_rules_trigger_value CHECK (trigger_value IS NULL OR trigger_value > 0)
);

-- LOOKUP
CREATE INDEX idx_reward_rules_rule_type ON reward_rules(rule_type);

-- STATUS
CREATE INDEX idx_reward_rules_is_active ON reward_rules(is_active);

-- COMPOSITE: Active rules by type
CREATE INDEX idx_reward_rules_active_type ON reward_rules(is_active, rule_type) WHERE is_active = true;

-- ============================================================================
-- TABLE: reward_levels
-- ============================================================================
-- Define loyalty levels and point thresholds
-- Bronze → Silver → Gold → Platinum → Diamond
--
-- RESPONSIBILITY:
--   - Define level names and thresholds
--   - Store benefits per level
--   - Define progression requirements
--
-- NOT RESPONSIBLE FOR:
--   - User level assignment (calculated from user_rewards points)
--   - Level history (stored in reward_transactions audit)
--
-- DESIGN PRINCIPLE:
--   - Levels are immutable reference data
--   - Point thresholds define progression
--   - Each level has unique benefits
--
-- LEVEL EXAMPLES:
--   - Bronze: 0-499 points
--   - Silver: 500-1499 points
--   - Gold: 1500-4999 points
--   - Platinum: 5000-9999 points
--   - Diamond: 10000+ points
--
-- USE CASES:
--   - "Get user's level"
--   - "List all levels"
--   - "Get level benefits"

CREATE TABLE reward_levels (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- LEVEL DEFINITION
    level_name TEXT NOT NULL UNIQUE,
    level_order INTEGER NOT NULL UNIQUE,
    
    -- THRESHOLDS
    minimum_points INTEGER NOT NULL,
    maximum_points INTEGER,
    
    -- BENEFITS
    description TEXT,
    bonus_multiplier DECIMAL(3, 2) DEFAULT 1.00,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_reward_levels_name CHECK (level_name != '' AND length(level_name) <= 50),
    CONSTRAINT chk_reward_levels_order CHECK (level_order > 0),
    CONSTRAINT chk_reward_levels_minimum_points CHECK (minimum_points >= 0),
    CONSTRAINT chk_reward_levels_maximum_points CHECK (maximum_points IS NULL OR maximum_points > minimum_points),
    CONSTRAINT chk_reward_levels_multiplier CHECK (bonus_multiplier > 0)
);

-- LOOKUP
CREATE UNIQUE INDEX idx_reward_levels_name ON reward_levels(level_name);
CREATE INDEX idx_reward_levels_minimum_points ON reward_levels(minimum_points);

-- ============================================================================
-- TABLE: user_rewards
-- ============================================================================
-- User reward balance (1:1 with users)
// Single record per user with current points and level
--
-- RESPONSIBILITY:
--   - Store user's current points balance
--   - Track current level
--   - Store career totals
--   - Track level progression
--
-- NOT RESPONSIBLE FOR:
--   - Transaction history (stored in reward_transactions)
--   - Level calculation (derived from current_points)
--   - Points modification (done via transactions)
--
-- DESIGN PRINCIPLE:
--   - Balance is DERIVED from reward_transactions
--   - Current level calculated from current_points
--   - No direct point modification allowed
--   - All changes immutable in transactions
--
-- POINT UPDATES:
--   - Always via reward_transactions
--   - Backend updates user_rewards after transaction creation
--   - No manual edits
--
-- USE CASES:
--   - "Get user's current balance"
--   - "Get user's level"
--   - "Get user's career stats"
--   - "Fast balance lookup for display"

CREATE TABLE user_rewards (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIP
    user_id INTEGER NOT NULL UNIQUE,
    
    -- CURRENT BALANCE
    current_points INTEGER NOT NULL DEFAULT 0,
    
    -- CURRENT LEVEL
    current_level_id INTEGER NOT NULL,
    
    -- CAREER STATS
    total_earned INTEGER NOT NULL DEFAULT 0,
    total_redeemed INTEGER NOT NULL DEFAULT 0,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_user_rewards_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_rewards_level FOREIGN KEY (current_level_id) REFERENCES reward_levels(id) ON DELETE RESTRICT,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_user_rewards_current_points CHECK (current_points >= 0),
    CONSTRAINT chk_user_rewards_total_earned CHECK (total_earned >= 0),
    CONSTRAINT chk_user_rewards_total_redeemed CHECK (total_redeemed >= 0)
);

-- CRITICAL INDEXES
CREATE UNIQUE INDEX idx_user_rewards_user_id ON user_rewards(user_id);

-- LEVEL LOOKUP
CREATE INDEX idx_user_rewards_current_level_id ON user_rewards(current_level_id);

-- BALANCE QUERIES
CREATE INDEX idx_user_rewards_current_points ON user_rewards(current_points DESC);

-- COMPOSITE: Level and balance (for leaderboard/analytics)
CREATE INDEX idx_user_rewards_level_points ON user_rewards(current_level_id, current_points DESC);

-- ============================================================================
-- TABLE: reward_transactions
-- ============================================================================
-- Immutable log of all reward operations
// Records every point addition and subtraction
--
-- RESPONSIBILITY:
--   - Log every reward operation
--   - Track transaction status
--   - Store reason for operation
--   - Maintain complete audit trail
--
-- NOT RESPONSIBLE FOR:
--   - Current balance (calculated from transactions)
--   - Applying rewards (backend responsibility)
--
-- DESIGN PRINCIPLE:
--   - Immutable record (never updated)
--   - Complete history of all operations
--   - Foundation for analytics
--   - Audit-safe
--
-- TRANSACTION TYPES:
--   - earn: Points earned
--   - redeem: Points redeemed for rewards
--   - bonus: Bonus points awarded
--   - adjustment: Admin adjustment (logged)
--   - achievement: Achievement bonus
--
-- STATUS:
--   - pending: Awaiting confirmation
--   - completed: Successfully applied
--   - failed: Operation failed
--   - reversed: Transaction reversed
//
// USE CASES:
//   - "Get user's transaction history"
//   - "Calculate earned points"
//   - "Get redemption history"
//   - "Audit trail for dispute"

CREATE TABLE reward_transactions (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIPS
    user_id INTEGER NOT NULL,
    reward_rule_id INTEGER,
    
    -- TRANSACTION DETAILS
    transaction_type TEXT NOT NULL,
    amount INTEGER NOT NULL,
    status TEXT NOT NULL DEFAULT 'completed',
    
    -- CONTEXT
    description TEXT,
    reference_id TEXT,
    related_entity_type TEXT,
    related_entity_id INTEGER,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_reward_transactions_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_reward_transactions_rule FOREIGN KEY (reward_rule_id) REFERENCES reward_rules(id) ON DELETE SET NULL,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_reward_transactions_amount CHECK (amount > 0),
    CONSTRAINT chk_reward_transactions_type CHECK (transaction_type IN ('earn', 'redeem', 'bonus', 'adjustment', 'achievement')),
    CONSTRAINT chk_reward_transactions_status CHECK (status IN ('pending', 'completed', 'failed', 'reversed')),
    CONSTRAINT chk_reward_transactions_reference_id CHECK (reference_id IS NULL OR length(reference_id) <= 100)
);

-- CRITICAL INDEXES
CREATE INDEX idx_reward_transactions_user_id ON reward_transactions(user_id);

-- LOOKUP
CREATE INDEX idx_reward_transactions_type ON reward_transactions(transaction_type);

-- STATUS
CREATE INDEX idx_reward_transactions_status ON reward_transactions(status);

-- TIME-BASED
CREATE INDEX idx_reward_transactions_created_at ON reward_transactions(created_at DESC);

-- REFERENCE
CREATE INDEX idx_reward_transactions_reference_id ON reward_transactions(reference_id) WHERE reference_id IS NOT NULL;

-- COMPOSITE: User's transaction history (newest first)
CREATE INDEX idx_reward_transactions_user_created ON reward_transactions(user_id, created_at DESC);

-- COMPOSITE: Earn transactions for earning analytics
CREATE INDEX idx_reward_transactions_user_earn ON reward_transactions(user_id, transaction_type) WHERE transaction_type IN ('earn', 'bonus', 'achievement');

-- ============================================================================
-- TABLE: achievement_definitions
-- ============================================================================
-- Define achievement types available in the system
// Achievements that users can unlock
--
-- RESPONSIBILITY:
--   - Store achievement definitions
--   - Define achievement criteria
--   - Store bonus points
--   - Manage achievement visibility
--
-- NOT RESPONSIBLE FOR:
--   - User achievements (stored in user_achievements)
//   - Checking if earned (backend responsibility)
--
-- DESIGN PRINCIPLE:
--   - Achievements are reusable templates
--   - Can be updated without affecting earned achievements
--   - Bonus points configurable
--
-- ACHIEVEMENT TYPES:
--   - milestone: Numeric milestones (100 searches)
--   - action: Specific action (first search)
--   - level: Level reached (Bronze, Silver, etc.)
--   - event: Event-based (Ramadan offer, etc.)
--   - time: Time-based (week active, etc.)
//
// EXAMPLES:
//   - First Search
//   - 100 Searches
//   - 100 Favorites
//   - 50 Coupons Used
//   - Reached Silver Level
//   - Week Active
--
// USE CASES:
//   - "List all achievements"
//   - "Get achievement details"
//   - "Check achievement bonus points"

CREATE TABLE achievement_definitions (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- ACHIEVEMENT DEFINITION
    achievement_code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    description TEXT,
    icon_url TEXT,
    
    -- ACHIEVEMENT TYPE
    achievement_type TEXT NOT NULL,
    
    -- CRITERIA
    criteria_type TEXT,
    criteria_value INTEGER,
    
    -- BONUS
    bonus_points INTEGER NOT NULL DEFAULT 0,
    
    -- STATUS
    is_active BOOLEAN NOT NULL DEFAULT true,
    is_public BOOLEAN NOT NULL DEFAULT true,
    
    -- AUDIT TRAIL
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    
    -- CHECK CONSTRAINTS
    CONSTRAINT chk_achievement_code CHECK (achievement_code != '' AND length(achievement_code) <= 100),
    CONSTRAINT chk_achievement_name CHECK (name != '' AND length(name) <= 200),
    CONSTRAINT chk_achievement_type CHECK (achievement_type IN ('milestone', 'action', 'level', 'event', 'time')),
    CONSTRAINT chk_achievement_criteria_value CHECK (criteria_value IS NULL OR criteria_value > 0),
    CONSTRAINT chk_achievement_bonus_points CHECK (bonus_points >= 0)
);

-- LOOKUP
CREATE UNIQUE INDEX idx_achievement_code ON achievement_definitions(achievement_code);

-- STATUS
CREATE INDEX idx_achievement_is_active ON achievement_definitions(is_active);

-- DISCOVERY
CREATE INDEX idx_achievement_is_public ON achievement_definitions(is_public);

-- TYPE LOOKUP
CREATE INDEX idx_achievement_type ON achievement_definitions(achievement_type);

-- COMPOSITE: Active public achievements
CREATE INDEX idx_achievement_active_public ON achievement_definitions(is_active, is_public) WHERE is_active = true AND is_public = true;

-- ============================================================================
-- TABLE: user_achievements
-- ============================================================================
-- Track which achievements user has earned
// Many-to-many: users can have many achievements
--
-- RESPONSIBILITY:
--   - Link users to earned achievements
--   - Track when earned
--   - Store achievement data at time earned
--   - Prevent duplicate achievements
--
-- NOT RESPONSIBLE FOR:
--   - Achievement definitions (stored in achievement_definitions)
--   - Checking achievement criteria (backend responsibility)
//
// DESIGN PRINCIPLE:
//   - Each user earns each achievement only once
//   - Immutable record (achievement earned on date X)
//   - Can store snapshot data if achievement changes later
--
// USE CASES:
//   - "List user's achievements"
//   - "Check if user has achievement"
//   - "Get achievements earned this month"

CREATE TABLE user_achievements (
    id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    
    -- RELATIONSHIPS
    user_id INTEGER NOT NULL,
    achievement_id INTEGER NOT NULL,
    
    -- EARNED DATA
    earned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- FOREIGN KEY CONSTRAINTS
    CONSTRAINT fk_user_achievements_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_achievements_achievement FOREIGN KEY (achievement_id) REFERENCES achievement_definitions(id) ON DELETE CASCADE,
    
    -- UNIQUE: User can only earn each achievement once
    CONSTRAINT uq_user_achievements UNIQUE (user_id, achievement_id)
);

-- LOOKUP
CREATE INDEX idx_user_achievements_user_id ON user_achievements(user_id);
CREATE INDEX idx_user_achievements_achievement_id ON user_achievements(achievement_id);

-- TIME-BASED
CREATE INDEX idx_user_achievements_earned_at ON user_achievements(earned_at DESC);

-- COMPOSITE: User's achievements
CREATE INDEX idx_user_achievements_user_earned ON user_achievements(user_id, earned_at DESC);

-- ============================================================================
-- VALIDATION & BUSINESS RULES
-- ============================================================================
--
-- REWARD RULES:
--   1. Each user has exactly 1 user_rewards record (UNIQUE user_id)
--   2. Points cannot be modified directly (backend enforces)
--   3. All point changes via reward_transactions only
//   4. No negative point balance (CHECK: current_points >= 0)
//   5. Negative transactions tracked as "redeem" type (amount still > 0)
--   6. Status tracks completion (pending/completed/failed/reversed)
//
// LEVELS:
//   1. Levels defined in reward_levels
//   2. Current level derived from current_points
//   3. Backend calculates appropriate level
--   4. Progression is automatic (no level update needed)
--   5. Bonus multiplier applies to level-specific rewards
//
// ACHIEVEMENTS:
//   1. Each user earns each achievement max once (UNIQUE constraint)
//   2. Achievements can grant bonus points (via reward_transactions)
//   3. Achievement criteria checked by backend
//   4. Can be private (development/testing)
//   5. Public achievements shown to user
//
// TRANSACTION TYPES:
//   - earn: Regular point earning (search, favorite, etc.)
//   - redeem: Points redeemed for rewards (negative impact)
//   - bonus: Bonus points awarded (admin, promotions)
//   - adjustment: Admin adjustment (audit required)
//   - achievement: Points from achievement unlock
//
// AUDIT & SECURITY:
//   1. No manual point editing allowed
//   2. All operations logged in reward_transactions
//   3. Complete transaction history immutable
//   4. All adjustments tracked and auditable
//   5. Reference IDs enable traceability
//
// QUERY PATTERNS:
//   1. Get user reward balance:
//      SELECT current_points, current_level_id FROM user_rewards WHERE user_id = ?
//
//   2. Get user's level details:
//      SELECT rl.* FROM reward_levels rl
//      WHERE rl.minimum_points <= (SELECT current_points FROM user_rewards WHERE user_id = ?)
//      ORDER BY rl.minimum_points DESC LIMIT 1
//
//   3. Get user's achievements:
//      SELECT ad.* FROM achievement_definitions ad
//      JOIN user_achievements ua ON ad.id = ua.achievement_id
//      WHERE ua.user_id = ? ORDER BY ua.earned_at DESC
//
//   4. Get transaction history:
//      SELECT * FROM reward_transactions
//      WHERE user_id = ? ORDER BY created_at DESC LIMIT 50
//
//   5. Calculate total earned:
//      SELECT SUM(amount) FROM reward_transactions
//      WHERE user_id = ? AND transaction_type IN ('earn', 'bonus', 'achievement')
//      AND status = 'completed'
//
//   6. Calculate total redeemed:
//      SELECT SUM(amount) FROM reward_transactions
//      WHERE user_id = ? AND transaction_type = 'redeem'
//      AND status = 'completed'
--
// PERFORMANCE:
//   1. User ID lookups CRITICAL (UNIQUE indexes)
//   2. Level lookup optimized (points range)
//   3. Achievement check fast (UNIQUE constraint)
//   4. Transaction history paged (DESC index for newest first)
--   5. Career stats: SUM(amount) WHERE type IN (...) - efficient aggregate
//
// FUTURE EXPANSION:
//   1. Daily Missions: mission_id, user_missions, mission_progress tables
//   2. Weekly Challenges: time-scoped missions
//   3. Monthly Challenges: extended challenge system
//   4. Referral Rewards: referrer/referee tracking
//   5. Season Pass: seasonal achievement tiers
//   6. Premium Rewards: tier-based or special items
//   7. Gift Exchange: allow point gifting to other users
//   8. Leaderboard Integration: top users by points/level
//   9. Milestone Badges: collectible badges
//   10. Event Rewards: special event-based achievements

-- ============================================================================
-- TRIGGERS: Auto-update timestamps
-- ============================================================================

CREATE TRIGGER trig_reward_rules_on_update
AFTER UPDATE ON reward_rules
FOR EACH ROW
BEGIN
    UPDATE reward_rules SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_reward_levels_on_update
AFTER UPDATE ON reward_levels
FOR EACH ROW
BEGIN
    UPDATE reward_levels SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_user_rewards_on_update
AFTER UPDATE ON user_rewards
FOR EACH ROW
BEGIN
    UPDATE user_rewards SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

CREATE TRIGGER trig_achievement_definitions_on_update
AFTER UPDATE ON achievement_definitions
FOR EACH ROW
BEGIN
    UPDATE achievement_definitions SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;

COMMIT;

-- End of Migration 014
