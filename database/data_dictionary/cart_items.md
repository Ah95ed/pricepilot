# cart_items

## 1. اسم الجدول
cart_items

## 2. الغرض من الجدول
تخزين عناصر السلة الفردية.

## 3. الوصف الكامل
يمثل هذا الجدول كل منتج تمت إضافته إلى سلة التسوق مع الكمية والسعر المقابل.

## 4. مكان استخدامه داخل النظام
يُستخدم في تعديل السلة قبل إتمام الطلب.

## 5. العلاقات
### Parent Tables
- carts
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
| cart_id | integer | no | none | no | yes | السلة التي تنتمي إليها العنصر |
| product_id | integer | no | none | no | yes | المنتج |
| market_product_id | integer | yes | none | no | yes | السعر المحدد داخل الفرع |
| quantity | integer | no | 1 | no | yes | الكمية |
| price | decimal | no | none | no | yes | السعر عند الإضافة |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |

## 7. Business Rules
- الكمية يجب أن تكون أكبر من صفر.
- لا يُسمح بإضافة نفس المنتج أكثر من مرة لنفس السلة بدون دمجه.

## 8. Validation Rules
- cart_id و product_id يجب أن يشيرا إلى سجلات موجودة.
- quantity يجب أن تكون قيمة صحيحة.

## 9. Performance Notes
- فهرس على cart_id و product_id مهم جدًا.

## 10. Future Expansion
- دعم خصومات أو عروض على عنصر السلة.
