# reviews

## 1. اسم الجدول
reviews

## 2. الغرض من الجدول
تخزين تقييمات المستخدمين للمنتجات أو المتاجر.

## 3. الوصف الكامل
يحتوي هذا الجدول على التقييمات والتعليقات التي يتركها المستخدمون على كيان معين.

## 4. مكان استخدامه داخل النظام
يُستخدم لعرض التقييمات، وتحليل رضا المستخدم، وتحسين تجربة الشراء.

## 5. العلاقات
### Parent Tables
- users
- products
- supermarkets

### Child Tables
- none

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| user_id | integer | no | none | no | yes | المستخدم الذي ترك التقييم |
| entity_type | text | no | none | no | yes | نوع الكيان المقيم: product أو supermarket |
| entity_id | integer | no | none | no | yes | معرف الكيان المقيم |
| rating | integer | no | 0 | no | yes | التقييم من 1 إلى 5 |
| comment | text | yes | none | no | no | التعليق |
| is_active | boolean | no | true | no | yes | هل التقييم نشط |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |

## 7. Business Rules
- يجب أن يكون التقييم ضمن نطاق 1 إلى 5.
- لا يُسمح للمستخدم بإضافة أكثر من تقييم لنفس الكيان في نفس السياق.

## 8. Validation Rules
- rating يجب أن تكون قيمة صحيحة بين 1 و 5.
- entity_type و entity_id يجب أن يشيرا إلى كيان صالح.

## 9. Performance Notes
- فهرس على entity_type و entity_id و rating مهم.

## 10. Future Expansion
- دعم الردود على التقييمات.
- دعم الصور في التقييم.
