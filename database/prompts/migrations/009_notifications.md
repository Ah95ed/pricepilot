Migration Name: 009_notifications

Module: Notifications

Tables to Generate:
- notification_templates
- notifications
- user_notifications

Business Rules:
- Notification delivery state must be trackable.
- Read/unread state must be query-efficient.

Expected Output:
- One complete migration SQL file for notification tables.
