# market_products

## 1. اسم الجدول
market_products

## 2. الغرض من الجدول
ربط المنتج بالمتجر أو الفرع وتخزين معلومات التوافر والسعر.

## 3. الوصف الكامل
يمثل هذا الجدول النسخة الخاصة بالمنتج داخل فرع أو متجر محدد، ويحتوي على معلومات السعر، الكمية، والحالة التجارية.

## 4. مكان استخدامه داخل النظام
يُستخدم في المقارنة بين المتاجر، عرض الأسعار، وتحديث التوافر.

## 5. العلاقات
### Parent Tables
- products
- branches

### Child Tables
- price_history
- cart_items
- order_items

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| product_id | integer | no | none | no | yes | المنتج الأساسي |
| branch_id | integer | no | none | no | yes | الفرع الذي يظهر فيه المنتج |
| price | decimal | no | none | no | yes | السعر الحالي |
| stock_quantity | integer | yes | 0 | no | yes | الكمية المتوفرة |
| is_available | boolean | no | true | no | yes | هل المنتج متاح |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |
| deleted_at | timestamp | yes | none | no | no | تاريخ الحذف الناعم |

## 7. Business Rules
- لا يجوز تكرار نفس المنتج في نفس الفرع أكثر من مرة.
- السعر يجب أن يكون موجبًا.
- إذا كانت الكمية صفرًا، فقد يبقى المنتج مسجلاً لكنه غير متاح.

## 8. Validation Rules
- product_id و branch_id يجب أن يشيرا إلى سجلات موجودة.
- price يجب أن يكون أكبر من صفر.

## 9. Performance Notes
- فهرس على product_id و branch_id و price مهم جدًا للبحث والمقارنة.

## 10. Future Expansion
- دعم العروض الخاصة بالمنتج داخل الفرع.
- دعم أسعار السلة أو أسعار التجزئة متعددة.
