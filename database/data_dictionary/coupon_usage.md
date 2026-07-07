# coupon_usage

## 1. اسم الجدول
coupon_usage

## 2. الغرض من الجدول
تسجيل استخدام الكوبونات من قبل المستخدمين.

## 3. الوصف الكامل
يمثل هذا الجدول كل مرة يتم فيها استخدام كوبون في طلب أو عملية شراء.

## 4. مكان استخدامه داخل النظام
يُستخدم في تتبع الاستفادة من العروض والخصومات.

## 5. العلاقات
### Parent Tables
- coupons
- users
- orders

### Child Tables
- none

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| coupon_id | integer | no | none | no | yes | الكوبون المستخدم |
| user_id | integer | no | none | no | yes | المستخدم الذي استخدم الكوبون |
| order_id | integer | yes | none | no | yes | الطلب الذي استخدم فيه الكوبون |
| used_at | timestamp | no | current_timestamp | no | yes | وقت الاستخدام |

## 7. Business Rules
- لا يمكن استخدام نفس الكوبون أكثر من الحد المسموح إذا كان محدودًا.
- يجب أن يتطابق الطلب مع المستخدم الذي استخدم الكوبون.

## 8. Validation Rules
- coupon_id و user_id يجب أن يشيرا إلى سجلات موجودة.

## 9. Performance Notes
- فهرس على coupon_id و user_id و used_at مناسب.

## 10. Future Expansion
- دعم استرداد الكوبون أو التراجع عن الاستخدام.
