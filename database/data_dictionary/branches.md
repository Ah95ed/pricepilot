# branches

## 1. اسم الجدول
branches

## 2. الغرض من الجدول
تخزين الفروع المملوكة لغير المتاجر أو السلاسل.

## 3. الوصف الكامل
يمثل هذا الجدول كل فرع فعلي أو عملي في الشبكة التجارية، ويعتمد على متجر رئيسي.

## 4. مكان استخدامه داخل النظام
يُستخدم في تحديد موقع الأسعار والتوافر والطلبات حسب الفرع.

## 5. العلاقات
### Parent Tables
- supermarkets

### Child Tables
- market_products
- orders
- offers

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي للفرع |
| supermarket_id | integer | no | none | no | yes | المعرف المرجعي للمتجر |
| name | text | no | none | no | yes | اسم الفرع |
| address | text | yes | none | no | no | عنوان الفرع |
| city | text | yes | none | no | no | المدينة |
| latitude | real | yes | none | no | no | خط العرض |
| longitude | real | yes | none | no | no | خط الطول |
| is_active | boolean | no | true | no | yes | هل الفرع نشط |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |
| deleted_at | timestamp | yes | none | no | no | تاريخ الحذف الناعم |

## 7. Business Rules
- يجب أن يكون كل فرع مرتبطًا بمتجر رئيسي.
- لا يُسمح بإنشاء فرع بدون عنوان أو موقع على الأقل.

## 8. Validation Rules
- supermarket_id يجب أن يشير إلى متجر موجود.
- المدينة والاسم يجب ألا يكونا فارغين.

## 9. Performance Notes
- فهرس على supermarket_id و city و is_active ضروري.

## 10. Future Expansion
- دعم ساعات العمل.
- دعم إدارة المخزون التفصيلية.
