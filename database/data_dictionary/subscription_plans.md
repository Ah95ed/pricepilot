# subscription_plans

## 1. اسم الجدول
subscription_plans

## 2. الغرض من الجدول
تخزين خطط الاشتراكات المتاحة في النظام.

## 3. الوصف الكامل
يمثل هذا الجدول الخطة التجارية التي يمكن للمستخدم الاشتراك بها مثل خطة أساسية أو مميزة.

## 4. مكان استخدامه داخل النظام
يُستخدم في عرض الخطط وتوجيه المستخدم لاختيار الاشتراك المناسب.

## 5. العلاقات
### Parent Tables
- none

### Child Tables
- subscriptions

### Many To Many
- none

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي |
| name | text | no | none | yes | yes | اسم الخطة |
| price | decimal | no | 0 | no | yes | سعر الخطة |
| duration_days | integer | no | 30 | no | yes | مدة الخطة بالأيام |
| is_active | boolean | no | true | no | yes | هل الخطة متاحة |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |

## 7. Business Rules
- يجب أن تكون الخطة ذات اسم فريد.
- لا يمكن أن تكون مدة الخطة صفرًا أو سالبة.

## 8. Validation Rules
- name يجب ألا يكون فارغًا.
- price يجب أن يكون أكبر من أو يساوي صفر.

## 9. Performance Notes
- فهرس على name و is_active مناسب.

## 10. Future Expansion
- دعم الخصومات على الخطة.
- دعم خطط متعددة المستويات.
