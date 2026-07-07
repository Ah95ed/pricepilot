# users

## 1. اسم الجدول
users

## 2. الغرض من الجدول
تخزين بيانات المستخدمين داخل النظام.

## 3. الوصف الكامل
يحتوي هذا الجدول على بيانات الحسابات الشخصية للمستخدمين، بما في ذلك الهوية الأساسية، الحالة، والبيانات التي تستخدم للتواصل والتوثيق.

## 4. مكان استخدامه داخل النظام
يُستخدم في تسجيل الدخول، إدارة الحسابات، التحقق من الهوية، والارتباط بالطلبات والطلبات المفضلة.

## 5. العلاقات
### Parent Tables
- none

### Child Tables
- orders
- favorites
- carts
- reviews
- subscriptions
- coupon_usage

### Many To Many
- users ↔ roles through user_roles

## 6. الأعمدة

| الاسم | نوع البيانات | Nullable | Default | Unique | Indexed | الوصف |
|---|---|---|---|---|---|---|
| id | integer | no | auto increment | yes | yes | المعرف الأساسي للمستخدم |
| email | text | no | none | yes | yes | البريد الإلكتروني |
| name | text | yes | none | no | no | الاسم الكامل |
| password_hash | text | no | none | no | no | كلمة المرور المشفرة |
| phone | text | yes | none | no | no | رقم الهاتف |
| is_active | boolean | no | true | no | yes | حالة تفعيل الحساب |
| is_verified | boolean | no | false | no | no | هل تم تأكيد الحساب |
| created_at | timestamp | no | current_timestamp | no | yes | تاريخ الإنشاء |
| updated_at | timestamp | yes | none | no | no | تاريخ آخر تعديل |
| deleted_at | timestamp | yes | none | no | no | تاريخ الحذف الناعم |

## 7. Business Rules
- يجب أن يكون البريد الإلكتروني فريدًا.
- لا يُسمح بحسابين بنفس البريد الإلكتروني.
- لا يتم حذف المستخدم فعليًا إلا عند استخدام الحذف الناعم.

## 8. Validation Rules
- البريد الإلكتروني يجب أن يكون بصيغة صحيحة.
- كلمة المرور يجب أن تكون مشفرة قبل الحفظ.
- الاسم يجب ألا يكون فارغًا عند التسجيل.

## 9. Performance Notes
- يحتاج فهرس على email و is_active.
- قد تحتاج إلى تقسيم السجل عند زيادة حجم المستخدمين.

## 10. Future Expansion
- دعم ملفات تعريف متعددة.
- دعم المصادقة الثنائية.
- دعم أدوار وتفويض أكثر تفصيلاً.
