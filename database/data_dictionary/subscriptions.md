# subscriptions

## 1. اسم الجدول
subscriptions

## 2. الغرض من الجدول
تخزين اشتراكات المستخدمين مع النظام أو مع المتاجر.

## 3. الوصف الكامل
يمثل هذا الجدول كل اشتراك نشط أو منتهي مرتبط بالمستخدم وخطة اشتراك محددة.

## 4. مكان استخدامه داخل النظام
يُستخدم في إدارة الاشتراكات والحدود والتمديدات.

## 5. العلاقات
### Parent Tables
- users
- subscription_plans

### Child Tables
- invoices

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| user_id | integer | no | none | no | yes | المستخدم المشترك |
| subscription_plan_id | integer | no | none | no | yes | الخطة المختارة |
| status | text | no | active | no | yes | حالة الاشتراك |
| start_date | timestamp | no | none | no | yes | تاريخ البداية |
| end_date | timestamp | yes | none | no | yes | تاريخ النهاية |
| is_active | boolean | no | true | no | yes | هل الاشتراك نشط |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |

## 7. Business Rules
- يجب أن تكون خطة الاشتراك موجودة.
- لا يُسمح بوجود اشتراك نشط دون خطة صالحة.

## 8. Validation Rules
- user_id و subscription_plan_id يجب أن يشيرا إلى سجلات موجودة.
- end_date يجب أن يكون لاحقًا أو يساوي start_date عند وجوده.

## 9. Performance Notes
- فهرس على user_id، subscription_plan_id، status مناسب.

## 10. Future Expansion
- دعم التذكير بالتجديد.
- دعم الفوترة المتكررة.
