Table Name: invoices

Purpose:
Store billing records for subscriptions.

Description:
Represents invoice/billing records for subscription payments. Tracks payment status and amounts.

---

COLUMNS:

| Column Name | Data Type | Nullable | Default Value |
|---|---|---|---|
| id | INTEGER | NO | AUTO INCREMENT |
| subscription_id | INTEGER | NO | NULL |
| user_id | INTEGER | NO | NULL |
| invoice_number | TEXT | NO | NULL |
| amount | DECIMAL(10,2) | NO | 0 |
| payment_status | TEXT | NO | pending |
| issued_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| paid_at | TIMESTAMP | YES | NULL |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | YES | NULL |

---

PRIMARY KEY:
id

---

FOREIGN KEYS:
- fk_invoices_subscription: subscription_id REFERENCES subscriptions(id) ON DELETE RESTRICT
- fk_invoices_user: user_id REFERENCES users(id) ON DELETE RESTRICT

---

UNIQUE CONSTRAINTS:
- uq_invoices_invoice_number: UNIQUE (invoice_number) - unique invoice number

---

CHECK CONSTRAINTS:
- chk_invoices_invoice_number_not_empty: invoice_number != ''
- chk_invoices_amount_non_negative: amount >= 0
- chk_invoices_payment_status_valid: payment_status IN ('pending', 'paid', 'failed', 'cancelled', 'refunded')
- chk_invoices_paid_at_after_issued: paid_at IS NULL OR paid_at >= issued_at

---

INDEXES:
- idx_invoices_subscription_id: (subscription_id) - for subscription's invoices
- idx_invoices_user_id: (user_id) - for user's invoices
- idx_invoices_payment_status: (payment_status) - for payment tracking
- idx_invoices_invoice_number: (invoice_number) - for invoice lookup (CRITICAL)
- idx_invoices_issued_at: (issued_at) - for date-range queries

---

RELATIONSHIPS:
PARENT:
- subscriptions
- users

CHILD:
- None

---

BUSINESS RULES:
1. Invoice number must be globally unique.
2. Invoice tracks subscription payment.
3. Payment status flows: pending → (paid or failed or cancelled or refunded).
4. Invoice must be paid before subscription is active (business logic).
5. Paid invoices should not be modified.

---

VALIDATION RULES:
1. Subscription_id must reference an existing subscription.
2. User_id must reference an existing user and should match subscription's user.
3. Invoice_number must not be empty and should be unique.
4. Amount must be non-negative.
5. Payment_status must be one of valid states.
6. Paid_at must be after issued_at if provided.

---

SECURITY RULES:
1. Invoices are sensitive financial records.
2. Users can only view their own invoices.
3. Invoice modifications must be audited.
4. Only authorized payment systems can update payment_status.

---

PERFORMANCE NOTES:
1. Index on invoice_number is CRITICAL for invoice lookup.
2. Index on payment_status helps identify pending payments.
3. Consider materialized view for payment summary.
4. Invoices grow at subscription frequency; consider archiving old invoices.

---

FUTURE EXPANSION NOTES:
1. Add currency field for multi-currency support.
2. Add tax_amount and breakdown.
3. Add payment_method_used.
4. Add payment_reference_id from payment gateway.
5. Add due_date for payment deadlines.
6. Add reminder_sent_at for payment reminders.
