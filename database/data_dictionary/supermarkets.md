# supermarkets

## 1. اسم الجدول
supermarkets

## 2. الغرض من الجدول
تخزين البيانات الأساسية للمتاجر أو السلاسل التجارية.

## 3. الوصف الكامل
يمثل هذا الجدول المتجر الرئيسي أو السلسلة التي تدير إحدى العلامات التجارية للمتاجر.

## 4. مكان استخدامه داخل النظام
يُستخدم في ربط المتاجر بالفروع، والأسعار، والعروض، والطلبات.

## 5. العلاقات
### Parent Tables
- none

### Child Tables
- branches
- offers

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي للمتجر |
| name | text | no | none | no | yes | اسم المتجر |
| slug | text | no | none | yes | yes | اسم قصير يستخدم في الروابط |
| description | text | yes | none | no | no | وصف المتجر |
| phone | text | yes | none | no | no | رقم الهاتف |
| email | text | yes | none | no | no | البريد الإلكتروني |
| website_url | text | yes | none | no | no | رابط الموقع |
| is_active | boolean | no | true | no | yes | هل المتجر نشط |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |
| deleted_at | timestamp | yes | none | no | no | تاريخ الحذف الناعم |

## 7. Business Rules
- يجب أن يكون slug فريدًا.
- يجب أن يكون المتجر مرتبطًا بفروع أو لا على الأقل يكون جاهزًا لاستقبالها.

## 8. Validation Rules
- name و slug يجب ألا يكونا فارغين.
- slug يجب أن يكون بصيغة صحيحة وغير متكررة.

## 9. Performance Notes
- فهرس على name و slug و is_active مناسب.

## 10. Future Expansion
- دعم فروع متعددة مع مناطق مختلفة.
- دعم معلومات تواصل وإدارة مخصصة.
