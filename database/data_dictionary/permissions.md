# permissions

## 1. اسم الجدول
permissions

## 2. الغرض من الجدول
تخزين الصلاحيات المنفصلة داخل النظام.

## 3. الوصف الكامل
يمثل هذا الجدول كل صلاحية مستقلة يمكن منحها لدور معين، مثل إنشاء_منتج أو إدارة_سوبرماركت.

## 4. مكان استخدامه داخل النظام
يُستخدم في التحكم في الوصول داخل النظام وتطبيق سياسات التفويض.

## 5. العلاقات
### Parent Tables
- none

### Child Tables
- role_permissions

### Many To Many
- permissions ↔ roles through role_permissions

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي للصلاحية |
| key | text | no | none | yes | yes | المفتاح الفريد للصلاحية |
| description | text | yes | none | no | no | وصف الصلاحية |
| is_active | boolean | no | true | no | yes | هل الصلاحية نشطة |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |

## 7. Business Rules
- يجب أن يكون key فريدًا.
- لا يُسمح بنسخ الصلاحية نفسها تحت مفتاح مختلف.

## 8. Validation Rules
- key يجب أن يكون بصيغة ثابتة ومفهومة.
- الوصف اختياري لكنه يُفضّل أن يكون واضحًا.

## 9. Performance Notes
- فهرس على key مناسب جدًا.

## 10. Future Expansion
- دعم صلاحيات على مستوى الكيانات أو العمليات الفردية.
