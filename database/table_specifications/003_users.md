# Table Specification: Users

---

## 1. Table Name

**users**

---

## 2. Purpose

**Why this table exists:**
- تخزين بيانات المستخدمين الأساسية
- إدارة التسجيل والدخول
- مركز إدارة الحسابات والهويات

**Responsibility:**
- حفظ معلومات المستخدم الفريدة (البريد الإلكتروني، الهاتف)
- تخزين كلمات المرور بشكل آمن (مجزأة)
- تتبع حالة المستخدم (نشط، معطّل، محقق من البريد)
- ربط المستخدم بالأدوار والأذونات

---

## 3. Description

جدول users هو الركيزة الأساسية لنظام إدارة الحسابات.

يحتوي على جميع بيانات المستخدم الأساسية والحساسة.

كل مستخدم له معرّف فريد (id) وبريد إلكتروني فريد.

المستخدمون يُربطون بالأدوار عبر جدول user_roles.

**الحياة الافتراضية للمستخدم:**
```
1. التسجيل → الإنشاء (is_active=true, is_verified=false)
2. التحقق من البريد → (is_verified=true)
3. النشاط → عمليات البحث والشراء
4. التعطيل (اختياري) → (is_active=false)
5. الحذف الناعم (soft delete) → (deleted_at=timestamp)
```

---

## 4. Columns

| Column Name | Data Type | Nullable | Default | Description |
|---|---|---|---|---|
| id | INTEGER | NO | AUTO_INCREMENT | المعرّف الفريد للمستخدم |
| email | TEXT | NO | NULL | البريد الإلكتروني (فريد) |
| phone | TEXT | YES | NULL | رقم الهاتف (اختياري) |
| first_name | TEXT | YES | NULL | الاسم الأول |
| last_name | TEXT | YES | NULL | الاسم الأخير |
| password_hash | TEXT | NO | NULL | كلمة المرور المجزأة (bcrypt) |
| is_active | BOOLEAN | NO | true | هل الحساب مفعّل |
| is_verified | BOOLEAN | NO | false | هل تم التحقق من البريد |
| verification_token | TEXT | YES | NULL | توكن التحقق من البريد |
| last_login_at | TIMESTAMP | YES | NULL | آخر وقت دخول |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP | تاريخ التسجيل |
| updated_at | TIMESTAMP | YES | NULL | تاريخ آخر تحديث |
| deleted_at | TIMESTAMP | YES | NULL | تاريخ الحذف الناعم (soft delete) |

---

## 5. Data Type Explanation

| Column | Type | Reason |
|---|---|---|
| id | INTEGER | معرّف فريد بسيط |
| email | TEXT | بريد إلكتروني (نص) |
| phone | TEXT | رقم هاتف (نص مع أحرف خاصة) |
| first_name, last_name | TEXT | الأسماء |
| password_hash | TEXT | تجزئة bcrypt (طويلة: 60 حرف) |
| is_active, is_verified | BOOLEAN | حالات بسيطة |
| verification_token | TEXT | توكن عشوائي |
| last_login_at, dates | TIMESTAMP | تسجيل الأوقات |
| deleted_at | TIMESTAMP | تاريخ الحذف الناعم |

---

## 6. Primary Key

**PRIMARY KEY: id**

- المفتاح الأساسي هو `id`
- AUTO_INCREMENT لضمان القيمة الفريدة
- يُستخدم للربط مع جميع الجداول الأخرى

---

## 7. Foreign Keys

**لا توجد Foreign Keys قادمة إلى هذا الجدول**

(جدول users يُشار إليه من جداول أخرى، لا يشير إلى جداول أخرى)

الجداول التي تشير إليه:
- `user_roles` → users(id) [ON DELETE RESTRICT]
- `user_sessions` → users(id) [ON DELETE CASCADE]
- `carts` → users(id) [ON DELETE RESTRICT]
- `orders` → users(id) [ON DELETE RESTRICT]
- `subscriptions` → users(id) [ON DELETE RESTRICT]
- `favorites` → users(id) [ON DELETE CASCADE]
- وغيرها...

---

## 8. Nullable

| Column | Nullable | Reason |
|---|---|---|
| id | NO | المفتاح الأساسي إلزامي |
| email | NO | البريد الإلكتروني إلزامي وفريد |
| phone | YES | اختياري (قد لا يرغب المستخدم في إعطاء الهاتف) |
| first_name | YES | اختياري (قد لا يملأ البيانات الكاملة) |
| last_name | YES | اختياري |
| password_hash | NO | إلزامي (كل مستخدم له كلمة مرور) |
| is_active | NO | يجب تحديد الحالة |
| is_verified | NO | يجب تحديد الحالة |
| verification_token | YES | يُعيّن عند التسجيل فقط |
| last_login_at | YES | NULL حتى يقوم بأول دخول |
| created_at | NO | يُعيّن تلقائياً |
| updated_at | YES | يُعيّن عند أول تعديل |
| deleted_at | YES | NULL إلا عند الحذف الناعم |

---

## 9. Default Values

| Column | Default | Reason |
|---|---|---|
| id | AUTO_INCREMENT | قيمة فريدة |
| email | (none) | يجب إدخاله |
| phone | NULL | اختياري |
| first_name, last_name | NULL | اختيارية |
| password_hash | (none) | يجب إدخاله |
| is_active | true | المستخدمون الجدد مفعّلون |
| is_verified | false | البريد غير مؤكد في البداية |
| verification_token | NULL | يُعيّن عند الحاجة |
| last_login_at | NULL | لا يوجد دخول بعد |
| created_at | CURRENT_TIMESTAMP | الوقت الحالي |
| updated_at | NULL | يُعيّن عند أول تعديل |
| deleted_at | NULL | لم يتم الحذف |

---

## 10. Unique Constraints

**UNIQUE CONSTRAINT 1: email**
```
uq_users_email UNIQUE (email)
```
- البريد الإلكتروني يجب أن يكون فريداً
- لا يمكن إنشاء حسابين بنفس البريد

**UNIQUE CONSTRAINT 2: phone** (اختياري)
```
uq_users_phone UNIQUE (phone)
```
- الهاتف يجب أن يكون فريداً (إذا أُدخل)
- يمكن أن يكون NULL

---

## 11. Check Constraints

```
chk_users_email_not_empty: email != ''

chk_users_email_valid: email LIKE '%@%.%'

chk_users_password_hash_not_empty: password_hash != ''

chk_users_names_not_empty: (first_name != '' OR last_name != '') OR (first_name IS NULL AND last_name IS NULL)
```

---

## 12. Indexes

| Index Name | Columns | Type | Purpose |
|---|---|---|---|
| idx_users_email | email | UNIQUE | البحث السريع للدخول والتحقق |
| idx_users_phone | phone | Regular | البحث برقم الهاتف |
| idx_users_is_active | is_active | Regular | تصفية المستخدمين النشطين |
| idx_users_is_verified | is_verified | Regular | تصفية المستخدمين المتحققين |
| idx_users_created_at | created_at | Regular | استعلامات التاريخ |
| idx_users_deleted_at | deleted_at | Regular | استبعاد المستخدمين المحذوفين |

**معدل الاستخدام:**
- Index on `email`: بحث متكرر جداً (مع كل دخول)
- Index on `is_active`: تصفية المستخدمين النشطين
- Index on `deleted_at`: استبعاد المستخدمين المحذوفين من الاستعلامات

---

## 13. Relationships

**Outgoing Relationships (جداول تُنشأ عن هذا الجدول):**

1. **user_roles** (One-to-Many)
   - One user → Many roles
   - المستخدم قد يحتوي على دور واحد أو أكثر

2. **user_sessions** (One-to-Many)
   - One user → Many sessions
   - كل جلسة دخول منفصلة

3. **carts** (One-to-Many)
   - One user → Many carts (حالية، مهجورة، محولة)

4. **orders** (One-to-Many)
   - One user → Many orders

5. **subscriptions** (One-to-Many)
   - One user → Many subscriptions

6. **favorites** (One-to-Many)
   - One user → Many favorites

7. **activity_logs** (One-to-Many)
   - One user → Many activity records

**Diagram:**
```
users
  ├── user_roles
  ├── user_sessions
  ├── carts
  ├── orders
  ├── subscriptions
  ├── favorites
  ├── activity_logs
  └── ...
```

---

## 14. Business Rules

1. **البريد الإلكتروني:**
   - يجب أن يكون فريداً (لا بريدين متطابقين)
   - يجب أن يكون صيغة بريد صحيحة
   - بعد التسجيل، لا يمكن تغييره بسهولة (يحتاج تحقق مجدد)

2. **كلمة المرور:**
   - يجب تخزينها مجزأة (bcrypt) فقط
   - لا يُخزن النص الخام أبداً
   - لا يمكن استرجاع النص الخام (تصفير فقط)

3. **التحقق من البريد:**
   - المستخدمون الجدد: `is_verified = false`
   - يتلقون رسالة تحقق مع `verification_token`
   - بعد التحقق: `is_verified = true` و `verification_token = NULL`

4. **الحساب النشط:**
   - المستخدمون الجدد: `is_active = true`
   - يمكن تعطيل الحساب: `is_active = false`
   - الحسابات المعطّلة لا تستطيع الدخول

5. **الحذف الناعم (Soft Delete):**
   - لا يتم حذف سجلات المستخدمين أبداً
   - بدلاً من ذلك: `deleted_at = CURRENT_TIMESTAMP`
   - المستخدمون المحذوفون لا يظهرون في الاستعلامات العادية

6. **تتبع الدخول:**
   - كل دخول ناجح: تحديث `last_login_at`
   - يُستخدم لكشف الحسابات غير النشطة

---

## 15. Validation Rules

قبل إدراج/تحديث بيانات في جدول users:

1. **التحقق من البريد:**
   - يجب أن يكون نصاً غير فارغ
   - يجب أن يكون صيغة بريد صحيحة
   - يجب أن يكون فريداً (UNIQUE)
   - تحويل إلى حروف صغيرة (normalize)

2. **التحقق من الهاتف:**
   - اختياري
   - إذا مُدخل: يجب أن يكون أرقام فقط (مع +-)
   - يجب أن يكون فريداً

3. **التحقق من الأسماء:**
   - اختياري
   - الطول: 1-100 حرف
   - لا تحتوي على أحرف غريبة

4. **التحقق من كلمة المرور:**
   - يجب أن تكون مجزأة (bcrypt)
   - الطول: دائماً 60 حرف (bcrypt)

---

## 16. Security Notes

1. **بيانات حساسة؟** نعم، جداً
   - جدول users يحتوي على **بيانات شخصية حساسة**
   - بريد إلكتروني، هاتف، كلمة مرور

2. **حماية كلمات المرور:**
   - يجب استخدام bcrypt دائماً
   - لا تُخزن النصوص الخام أبداً
   - لا يمكن استرجاع النص الخام
   - فقط التحقق (match) و التصفير (reset)

3. **من يمكنه الوصول؟**
   - قراءة: المستخدم نفسه + admin
   - تعديل: المستخدم نفسه (بيانات محدودة) + admin
   - حذف (soft delete): admin فقط

4. **GDPR & Privacy:**
   - يجب الحصول على الموافقة على تخزين البيانات
   - يجب توفير خيار حذف الحساب (GDPR - Right to be forgotten)
   - حذف البيانات بعد فترة معينة من عدم النشاط

5. **التدقيق:**
   - كل تغيير مهم في users يجب تسجيله
   - تغيير البريد، الهاتف، كلمة المرور
   - محاولات الدخول الفاشلة
   - الحذف الناعم

6. **حماية البريد:**
   - البريد الإلكتروني يُستخدم لاسترجاع الحساب
   - يجب التحقق من البريد قبل إعادة تعيين كلمة المرور

---

## 17. Performance Notes

1. **حجم الجدول:**
   - **جدول كبير جداً** (ملايين السجلات متوقعة)
   - كل مستخدم = سجل واحد
   - نمو الجدول مستمر

2. **الفهرسة:**
   - Index على `email`: **CRITICAL** (كل دخول يبحث عن البريد)
   - Index على `is_active`: مهم للاستعلامات التصفيتية
   - Index على `deleted_at`: مهم لاستبعاد المستخدمين المحذوفين

3. **التخزين المؤقت (Caching):**
   - بيانات المستخدم الحالي يجب تخزينها في التطبيق
   - بعد الدخول مباشرة
   - إعادة تحميل عند تعديل البيانات

4. **الاستعلامات الموصى بها:**
   ```
   SELECT * FROM users WHERE email = ? AND deleted_at IS NULL
   SELECT * FROM users WHERE is_active = true AND deleted_at IS NULL
   ```

5. **تجنب:**
   - لا تُحمّل بيانات user غير ضرورية مع كل استعلام
   - لا تُخزّن كلمات المرور في التطبيق
   - لا تُطبع البيانات الحساسة في الـ logs

---

## 18. Future Expansion

1. **إضافة حقول:**
   - `avatar_url` - صورة المستخدم
   - `preferred_language` - اللغة المفضلة
   - `timezone` - المنطقة الزمنية
   - `two_factor_enabled` - المصادقة الثنائية
   - `metadata` - بيانات إضافية (JSON)

2. **الملف الشخصي:**
   - `bio` - نبذة عن المستخدم
   - `address` - العنوان الأساسي
   - `country` - الدولة
   - `date_of_birth` - تاريخ الميلاد

3. **التفضيلات:**
   - `receive_notifications` - استقبال التنبيهات
   - `newsletter_subscribed` - الاشتراك في النشرة
   - `preferred_currency` - العملة المفضلة

4. **الأمان المتقدم:**
   - `password_changed_at` - آخر تغيير لكلمة المرور
   - `locked_until` - قفل الحساب بعد محاولات فاشلة
   - `backup_codes` - أكواد المصادقة البديلة

5. **الأنشطة:**
   - `profile_completed_at` - متى أكمل الملف الشخصي
   - `preferences_updated_at` - تحديث التفضيلات

---

**اكتمل: Users ✅**

يرجى المراجعة قبل الانتقال إلى الجدول التالي.
