# order_items

## 1. اسم الجدول
order_items

## 2. الغرض من الجدول
تخزين العناصر داخل كل طلب.

## 3. الوصف الكامل
يمثل هذا الجدول كل منتج داخل الطلب مع الكمية والسعر عند الشراء.

## 4. مكان استخدامه داخل النظام
يُستخدم في عرض تفاصيل الطلبات وإدارة الفواتير.

## 5. العلاقات
### Parent Tables
- orders
- products
- market_products

### Child Tables
- none

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| order_id | integer | no | none | no | yes | الطلب المرتبط |
| product_id | integer | no | none | no | yes | المنتج |
| market_product_id | integer | yes | none | no | yes | السعر داخل الفرع |
| quantity | integer | no | 1 | no | yes | الكمية |
| price | decimal | no | none | no | yes | السعر عند الشراء |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |

## 7. Business Rules
- الكمية يجب أن تكون أكبر من صفر.
- لا يمكن تعديل سعر عنصر الطلب بعد إكمال الطلب إلا في حالة استرداد أو تعديل.

## 8. Validation Rules
- order_id و product_id يجب أن يشيرا إلى سجلات موجودة.

## 9. Performance Notes
- فهرس على order_id و product_id مناسب.

## 10. Future Expansion
- دعم الخصومات على كل عنصر.
