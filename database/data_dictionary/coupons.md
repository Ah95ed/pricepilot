# coupons

## 1. اسم الجدول
coupons

## 2. الغرض من الجدول
تخزين الكوبونات والعروض القابلة للاستخدام.

## 3. الوصف الكامل
يمثل هذا الجدول الكوبونات التي يمكن تقديمها للمستخدمين أو العملاء خلال الحملات الترويجية.

## 4. مكان استخدامه داخل النظام
يُستخدم في تطبيق الخصومات وتفعيل العروض على الطلبات.

## 5. العلاقات
### Parent Tables
- none

### Child Tables
- coupon_usage

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| code | text | no | none | yes | yes | رمز الكوبون |
| description | text | yes | none | no | no | وصف الكوبون |
| discount_value | decimal | no | 0 | no | yes | قيمة الخصم |
| discount_type | text | no | fixed | no | yes | نوع الخصم: fixed أو percentage |
| start_date | timestamp | no | none | no | yes | تاريخ البداية |
| end_date | timestamp | yes | none | no | yes | تاريخ الانتهاء |
| usage_limit | integer | yes | none | no | yes | حد الاستخدام |
| used_count | integer | no | 0 | no | yes | عدد الاستخدامات |
| is_active | boolean | no | true | no | yes | هل الكوبون نشط |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |

## 7. Business Rules
- لا يُسمح باستخدام كوبون منتهي الصلاحية.
- إذا تجاوز الاستخدام الحد، يصبح الكوبون غير متاح.

## 8. Validation Rules
- code يجب أن يكون فريدًا.
- discount_value يجب أن يكون أكبر من أو يساوي صفر.

## 9. Performance Notes
- فهرس على code و is_active و end_date مهم.

## 10. Future Expansion
- دعم كوبونات مخصصة للمستخدمين.
- دعم كوبونات على فئات أو منتجات محددة.
