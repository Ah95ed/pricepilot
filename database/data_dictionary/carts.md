# carts

## 1. اسم الجدول
carts

## 2. الغرض من الجدول
تخزين سلة التسوق الحالية للمستخدم.

## 3. الوصف الكامل
يمثل هذا الجدول السلة النشطة التي يحملها المستخدم قبل إتمام الطلب.

## 4. مكان استخدامه داخل النظام
يُستخدم في إضافة المنتجات إلى السلة، تعديلها، ومتابعة الطلب قبل الدفع.

## 5. العلاقات
### Parent Tables
- users

### Child Tables
- cart_items

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| user_id | integer | no | none | no | yes | المستخدم صاحب السلة |
| status | text | no | active | no | yes | حالة السلة |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |
| deleted_at | timestamp | yes | none | no | no | تاريخ الحذف الناعم |

## 7. Business Rules
- يجب أن يكون لكل مستخدم سلة نشطة واحدة على الأقل.
- لا ينبغي حفظ السلة بشكل دائم إذا تم إتمام الطلب.

## 8. Validation Rules
- user_id يجب أن يشير إلى مستخدم موجود.
- status يجب أن يكون من قيمة معروفة.

## 9. Performance Notes
- فهرس على user_id و status مناسب.

## 10. Future Expansion
- دعم سلات متعددة أو سلة مؤقتة ومؤرشفة.
