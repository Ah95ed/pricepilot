# products

## 1. اسم الجدول
products

## 2. الغرض من الجدول
تخزين الكتالوج المركزي للمنتجات.

## 3. الوصف الكامل
هذا الجدول يمثل المنتج الأساسي في النظام، ويحتوي على البيانات العامة مثل الباركود، الاسم، العلامة التجارية، التصنيف، والوحدة.

## 4. مكان استخدامه داخل النظام
يُستخدم في البحث، المقارنة، التوصية، وإدارة الأسعار عبر المتاجر والفروع.

## 5. العلاقات
### Parent Tables
- categories
- brands
- units

### Child Tables
- market_products
- favorites
- cart_items
- order_items
- reviews

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي للمنتج |
| barcode | text | no | none | yes | yes | الباركود الفريد |
| name | text | no | none | no | yes | اسم المنتج |
| brand_id | integer | yes | none | no | yes | معرف العلامة التجارية |
| category_id | integer | yes | none | no | yes | معرف الفئة |
| unit_id | integer | yes | none | no | yes | معرف الوحدة |
| description | text | yes | none | no | no | وصف المنتج |
| image_url | text | yes | none | no | no | رابط الصورة |
| is_active | boolean | no | true | no | yes | هل المنتج نشط |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |
| deleted_at | timestamp | yes | none | no | no | تاريخ الحذف الناعم |

## 7. Business Rules
- لا يُسمح بتكرار الباركود.
- المنتج يجب أن يكون مرتبطًا بفئة أو علامة أو كليهما حسب البيانات.
- المنتج لا يُحذف فعليًا إلا باستخدام الحذف الناعم.

## 8. Validation Rules
- barcode و name يجب ألا يكونا فارغين.
- barcode يجب أن يكون فريدًا عالميًا داخل النظام.

## 9. Performance Notes
- فهرس على barcode و name و category_id و brand_id مهم جدًا.

## 10. Future Expansion
- دعم السمات المتغيرة مثل اللون والحجم.
- دعم بيانات التغليف والوصف الفني.
