# brands

## 1. اسم الجدول
brands

## 2. الغرض من الجدول
تخزين العلامات التجارية للمنتجات.

## 3. الوصف الكامل
يمثل هذا الجدول العلامات التجارية مثل Nestlé أو Coca-Cola أو Local Brand.

## 4. مكان استخدامه داخل النظام
يُستخدم في تصنيف المنتجات وتسهيل البحث والفلترة.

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
| id | integer | no | auto increment | yes | yes | المعرف الأساسي للعلامة |
| name | text | no | none | yes | yes | اسم العلامة التجارية |
| slug | text | no | none | yes | yes | الاسم المختصر |
| website_url | text | yes | none | no | no | رابط الموقع |
| is_active | boolean | no | true | no | yes | هل العلامة نشطة |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |
| deleted_at | timestamp | yes | none | no | no | تاريخ الحذف الناعم |

## 7. Business Rules
- يجب أن يكون اسم العلامة فريدًا.
- لا يُسمح بإنشاء علامة تجارية مكررة.

## 8. Validation Rules
- name و slug يجب ألا يكونا فارغين.

## 9. Performance Notes
- فهرس على name و slug كافٍ.

## 10. Future Expansion
- دعم شعار أو صورة للعلامة.
- دعم تصنيف العلامات حسب النوع.
