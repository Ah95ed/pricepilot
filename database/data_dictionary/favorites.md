# favorites

## 1. اسم الجدول
favorites

## 2. الغرض من الجدول
تخزين المنتجات التي يضيفها المستخدم إلى المفضلة.

## 3. الوصف الكامل
يحتوي هذا الجدول على روابط بين المستخدم والمنتجات التي اختارها كمفضلة.

## 4. مكان استخدامه داخل النظام
يُستخدم في عرض قائمة المنتجات المفضلة للمستخدم.

## 5. العلاقات
### Parent Tables
- users
- products

### Child Tables
- none

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| user_id | integer | no | none | no | yes | المستخدم الذي أضاف المنتج |
| product_id | integer | no | none | no | yes | المنتج المضاف إلى المفضلة |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإضافة |

## 7. Business Rules
- لا يُسمح بإضافة نفس المنتج إلى المفضلة أكثر من مرة لنفس المستخدم.

## 8. Validation Rules
- user_id و product_id يجب أن يشيرا إلى سجلات موجودة.

## 9. Performance Notes
- فهرس على user_id و product_id مناسب.

## 10. Future Expansion
- دعم تنظيم المفضلة في مجموعات أو قوائم.
