# units

## 1. اسم الجدول
units

## 2. الغرض من الجدول
تخزين وحدات القياس المستخدمة في المنتجات.

## 3. الوصف الكامل
يمثل هذا الجدول الوحدات القياسية مثل قطعة، كجم، لتر، عبوة.

## 4. مكان استخدامه داخل النظام
يُستخدم لعرض الكميات والوحدات عند مقارنة الأسعار أو عرض المنتجات.

## 5. العلاقات
### Parent Tables
- none

### Child Tables
- products

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي للوحدة |
| name | text | no | none | yes | yes | اسم الوحدة |
| symbol | text | yes | none | no | no | الرمز المختصر |
| is_active | boolean | no | true | no | yes | هل الوحدة نشطة |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |

## 7. Business Rules
- يجب أن يكون اسم الوحدة فريدًا.
- لا يُسمح بوحدتين بنفس الاسم.

## 8. Validation Rules
- name يجب ألا يكون فارغًا.

## 9. Performance Notes
- فهرس على name كافٍ.

## 10. Future Expansion
- دعم وحدات مرجعية متعددة.
- دعم التحويل بين الوحدات.
