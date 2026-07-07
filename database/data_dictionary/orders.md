# orders

## 1. اسم الجدول
orders

## 2. الغرض من الجدول
تخزين الطلبات النهائية التي أكملها المستخدم.

## 3. الوصف الكامل
يمثل هذا الجدول كل طلب تم إنشاؤه من السلة، بما في ذلك الحالة، الفرع، والمبلغ الإجمالي.

## 4. مكان استخدامه داخل النظام
يُستخدم في تتبع الطلبات ومعالجتها وإدارتها من قبل المستخدم أو الإدارة.

## 5. العلاقات
### Parent Tables
- users
- branches

### Child Tables
- order_items

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| user_id | integer | no | none | no | yes | المستخدم الذي أنشأ الطلب |
| branch_id | integer | no | none | no | yes | الفرع الذي تم الطلب منه |
| order_number | text | no | none | yes | yes | رقم الطلب |
| status | text | no | pending | no | yes | حالة الطلب |
| total_amount | decimal | no | 0 | no | yes | إجمالي المبلغ |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |
| deleted_at | timestamp | yes | none | no | no | تاريخ الحذف الناعم |

## 7. Business Rules
- يجب أن يكون لكل طلب رقم فريد.
- لا يمكن إنشاء طلب بدون عناصر.

## 8. Validation Rules
- user_id و branch_id يجب أن يشيرا إلى سجلات موجودة.
- total_amount يجب أن يكون أكبر من أو يساوي صفر.

## 9. Performance Notes
- فهرس على user_id، branch_id، status، created_at مهم.

## 10. Future Expansion
- دعم طرق دفع متعددة.
- دعم تتبع الشحنة.
