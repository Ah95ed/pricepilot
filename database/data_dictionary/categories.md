# categories

## 1. اسم الجدول
categories

## 2. الغرض من الجدول
تنظيم المنتجات داخل فئات واضحة.

## 3. الوصف الكامل
يمثل هذا الجدول التصنيف الرئيسي للمنتجات مثل الخضار، اللحوم، المشروبات، والعناية الشخصية.

## 4. مكان استخدامه داخل النظام
يُستخدم في تنظيم الكتالوج والفلترة والبحث.

## 5. العلاقات
### Parent Tables
- categories (for subcategories if used)

### Child Tables
- products

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي للفئة |
| name | text | no | none | no | yes | اسم الفئة |
| slug | text | no | none | yes | yes | الاسم المختصر للفئة |
| parent_id | integer | yes | none | no | yes | معرف الفئة الأب عند وجود تصنيف فرعي |
| is_active | boolean | no | true | no | yes | هل الفئة نشطة |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |
| deleted_at | timestamp | yes | none | no | no | تاريخ الحذف الناعم |

## 7. Business Rules
- يجب أن يكون اسم الفئة فريدًا داخل المستوى نفسه.
- إذا كانت الفئة فرعية، يجب أن تشير إلى فئة أب موجودة.

## 8. Validation Rules
- name و slug يجب ألا يكونا فارغين.
- parent_id يجب أن يشير إلى فئة صحيحة عند وجوده.

## 9. Performance Notes
- فهرس على name، slug، parent_id مناسب.

## 10. Future Expansion
- دعم هرم تصنيفي عميق.
- دعم صور ووصف موسع لكل فئة.
