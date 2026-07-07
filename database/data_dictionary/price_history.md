# price_history

## 1. اسم الجدول
price_history

## 2. الغرض من الجدول
تسجيل تغييرات الأسعار عبر الزمن.

## 3. الوصف الكامل
هذا الجدول يحتفظ بسجل كامل لكل تعديل تم إجراؤه على سعر منتج داخل فرع أو متجر معين.

## 4. مكان استخدامه داخل النظام
يُستخدم في تتبع التغيرات، تحليل الأسعار، وإظهار تاريخ التعديل.

## 5. العلاقات
### Parent Tables
- market_products

### Child Tables
- none

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| market_product_id | integer | no | none | no | yes | المعرف المرجعي لصفحة السعر الحالية |
| old_price | decimal | yes | none | no | no | السعر السابق |
| new_price | decimal | no | none | no | yes | السعر الجديد |
| changed_at | timestamp | no | current_timestamp | no | yes | وقت التغيير |
| changed_by | integer | yes | none | no | no | المستخدم الذي أجرى التغيير |
| reason | text | yes | none | no | no | سبب التعديل |

## 7. Business Rules
- يجب تسجيل كل تحديث سعر جديد في السجل.
- لا يُسمح بحذف سجل التغييرات بشكل عادي.

## 8. Validation Rules
- new_price يجب أن يكون أكبر من صفر.
- market_product_id يجب أن يشير إلى سجل موجود.

## 9. Performance Notes
- فهرس على market_product_id و changed_at مهم جدًا.

## 10. Future Expansion
- دعم سبب التعديل والنوع المؤسسي.
- دعم مزامنة مع الأنظمة الخارجية.
