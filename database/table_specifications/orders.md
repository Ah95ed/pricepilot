Table Name: orders

Purpose:
Store completed purchase orders.

Description:
Represents a completed or in-progress purchase. Contains user info, branch info, status, and total amount. This is the main transactional record for order management.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| user_id | INTEGER | NO | NULL |
| branch_id | INTEGER | NO | NULL |
| order_number | TEXT | NO | NULL |
| status | TEXT | NO | pending |
| total_amount | DECIMAL(10,2) | NO | 0 |
| notes | TEXT | YES | NULL |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | YES | NULL |
| deleted_at | TIMESTAMP | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_orders_user: user_id REFERENCES users(id) ON DELETE RESTRICT
- fk_orders_branch: branch_id REFERENCES branches(id) ON DELETE RESTRICT

---

UNIQUE CONSTRAINTS:
- uq_orders_order_number: UNIQUE (order_number)

---

CHECK CONSTRAINTS:
- chk_orders_order_number_not_empty: order_number != ''
- chk_orders_status_valid: status IN ('pending', 'confirmed', 'processing', 'ready', 'completed', 'cancelled')
- chk_orders_total_amount_non_negative: total_amount >= 0

---

INDEXES:
- idx_orders_user_id: (user_id) - for user's order history
- idx_orders_branch_id: (branch_id) - for branch order queries
- idx_orders_status: (status) - for filtering orders by status
- idx_orders_order_number: (order_number) - for order lookup by number (CRITICAL)
- idx_orders_created_at: (created_at) - for time-range queries
- idx_orders_user_status: (user_id, status) - for user's pending orders

---

RELATIONSHIPS:
PARENT:
- users
- branches

CHILD:
- order_items (one order has many items)
- coupon_usage (one order may use a coupon)

---

BUSINESS RULES:
1. Order number must be globally unique.
2. Order must have at least one item.
3. Total amount is calculated from order_items (denormalized for performance).
4. Status flows: pending → confirmed → processing → ready → completed (or cancelled).
5. Cancellation is only allowed in pending or confirmed states.
6. Completed or cancelled orders are immutable.
7. User and branch cannot be changed after order creation.

---

VALIDATION RULES:
1. User_id must reference an existing user.
2. Branch_id must reference an existing branch.
3. Order_number must not be empty and must be unique.
4. Status must be one of the valid states.
5. Total_amount must be non-negative.
6. Total_amount should be sum of order_items prices.

---

SECURITY RULES:
1. Users can only view their own orders.
2. Order status changes must be audited in audit_logs.
3. Price changes in order_items are immutable.
4. Only branch staff can update order status.
5. Order completion must validate user identity and payment.

---

PERFORMANCE NOTES:
1. Index on order_number is CRITICAL for quick order lookup.
2. Composite index (user_id, status) speeds user's pending orders query.
3. Index on status helps with order fulfillment queries.
4. When orders exceed 10M records, consider partitioning by created_at or branch_id.
5. Total_amount denormalization avoids expensive SUM queries.

---

FUTURE EXPANSION NOTES:
1. Add delivery_address for delivery orders.
2. Add estimated_delivery_time.
3. Add payment_method and payment_status.
4. Add coupon_id if single coupon per order.
5. Add delivery_fee and tax amount (line item breakdown).
6. Add tracking_id for delivery tracking.
7. Add rating and review fields for post-order feedback.
