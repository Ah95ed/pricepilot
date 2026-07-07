# invoices

## 1. اسم الجدول
invoices

## 2. الغرض من الجدول
تخزين الفواتير الخاصة بالاشتراكات أو المدفوعات.

## 3. الوصف الكامل
يمثل هذا الجدول الفاتورة التي تصدر لكل اشتراك أو عملية دفع مع تفاصيل الحالة والمبلغ.

## 4. مكان استخدامه داخل النظام
يُستخدم في تتبع المدفوعات والتذكير بالفوترة.

## 5. العلاقات
### Parent Tables
- subscriptions
- users

### Child Tables
- none

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| subscription_id | integer | no | none | no | yes | الاشتراك المرتبط |
| user_id | integer | no | none | no | yes | المستخدم المستفيد |
| invoice_number | text | no | none | yes | yes | رقم الفاتورة |
| amount | decimal | no | 0 | no | yes | قيمة الفاتورة |
| payment_status | text | no | pending | no | yes | حالة الدفع |
| issued_at | timestamp | no | current_timestamp | no | yes | تاريخ الإصدار |
| paid_at | timestamp | yes | none | no | yes | تاريخ الدفع |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |

## 7. Business Rules
- يجب أن يكون لكل فاتورة رقم فريد.
- لا يُسمح بإصدار فاتورة بدون اشتراك مرتبط.

## 8. Validation Rules
- subscription_id و user_id يجب أن يشيرا إلى سجلات موجودة.
- amount يجب أن يكون أكبر من أو يساوي صفر.

## 9. Performance Notes
- فهرس على subscription_id، user_id، payment_status مناسب.

## 10. Future Expansion
- دعم الفواتير المتكررة والدفعات الجزئية.
