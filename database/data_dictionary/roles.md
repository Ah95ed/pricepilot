# roles

## 1. اسم الجدول
roles

## 2. الغرض من الجدول
تخزين أدوار النظام المختلفة.

## 3. الوصف الكامل
يمثل هذا الجدول الأدوار الوظيفية داخل النظام مثل customer و admin و supermarket_owner.

## 4. مكان استخدامه داخل النظام
يُستخدم في إدارة الصلاحيات وتحديد ما يمكن للمستخدم فعله داخل النظام.

## 5. العلاقات
### Parent Tables
- none

### Child Tables
- user_roles

### Many To Many
- roles ↔ permissions through role_permissions
- roles ↔ users through user_roles

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي للدور |
| name | text | no | none | yes | yes | اسم الدور |
| description | text | yes | none | no | no | وصف الدور |
| is_active | boolean | no | true | no | yes | هل الدور نشط |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |

## 7. Business Rules
- يجب أن يكون اسم الدور فريدًا.
- لا يُسمح بإنشاء دور مكرر.

## 8. Validation Rules
- اسم الدور يجب ألا يكون فارغًا.
- يجب أن يكون اسم الدور من نوع واضح ومفهوم.

## 9. Performance Notes
- فهرس على name و is_active كافٍ.

## 10. Future Expansion
- دعم صلاحيات ديناميكية أكثر.
- دعم ترخيص قائم على السمة أو على الوحدة.
