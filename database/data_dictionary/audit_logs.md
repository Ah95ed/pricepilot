# audit_logs

## 1. اسم الجدول
audit_logs

## 2. الغرض من الجدول
تسجيل العمليات المهمة والحساسة داخل النظام.

## 3. الوصف الكامل
يمثل هذا الجدول سجلًا نظاميًا يحتفظ بالعمليات المهمة مثل التعديل أو الإلغاء أو التحقق أو حذف البيانات الهامة.

## 4. مكان استخدامه داخل النظام
يُستخدم في التدقيق، التحقيق، وتتبع التغييرات الإدارية.

## 5. العلاقات
### Parent Tables
- users

### Child Tables
- none

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| user_id | integer | yes | none | no | yes | المستخدم الذي تسبب في الحدث |
| entity_type | text | no | none | no | yes | نوع الكيان المتأثر |
| entity_id | integer | no | none | no | yes | معرف الكيان المتأثر |
| action | text | no | none | no | yes | نوع الحدث مثل create أو update أو delete |
| metadata | text | yes | none | no | no | بيانات إضافية للحدث |
| created_at | timestamp | no | current_timestamp | no | yes | وقت التسجيل |

## 7. Business Rules
- يجب تسجيل كل عملية حساسة أو إدارية.
- لا يُسمح بحذف سجلات التدقيق بشكل عادي.

## 8. Validation Rules
- action و entity_type يجب ألا يكونا فارغين.
- user_id يجب أن يشير إلى مستخدم موجود عند توفره.

## 9. Performance Notes
- فهرس على entity_type، entity_id، action، created_at مهم.

## 10. Future Expansion
- دعم تخزين السجل خارجياً أو في نظام التحليل.
