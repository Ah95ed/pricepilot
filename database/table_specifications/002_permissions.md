# Table Specification: Permissions

---

## 1. Table Name

**permissions**

---

## 2. Purpose

**Why this table exists:**
- تخزين الأذونات الدقيقة (Granular Permissions)
- تحديد ما يمكن لكل دور القيام به
- بناء نظام RBAC قابل للتوسع

**Responsibility:**
- تعريف جميع الأفعال المسموحة في النظام
- ربط الأذونات بالأدوار (عبر جدول role_permissions)
- ضمان سهولة إضافة أذونات جديدة دون تعديل الأدوار

---

## 3. Description

جدول الأذونات يحتوي على جميع الإجراءات المحتملة في النظام.

كل إذن يُعرّف عملية محددة (مثل "create_product" أو "edit_price").

الأذونات لا تُربط مباشرة بالمستخدمين، بل بالأدوار أولاً.

جدول `role_permissions` يربط كل دور بالأذونات المختلفة.

**مثل النموذج:**
```
User → Role (customer) → Permissions (view_products, create_order, view_cart)
```

---

## 4. Columns

| Column Name | Data Type | Nullable | Default | Description |
|---|---|---|---|---|
| id | INTEGER | NO | AUTO_INCREMENT | المعرّف الفريد للإذن |
| key | TEXT | NO | NULL | المفتاح الفريد للإذن (create_product) |
| description | TEXT | YES | NULL | وصف الإذن بالتفصيل |
| category | TEXT | YES | NULL | تصنيف الإذن (products, orders, users, etc.) |
| is_active | BOOLEAN | NO | true | هل الإذن مفعّل أم معطّل |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP | تاريخ إنشاء الإذن |
| updated_at | TIMESTAMP | YES | NULL | تاريخ آخر تعديل |

---

## 5. Data Type Explanation

| Column | Type | Reason |
|---|---|---|
| id | INTEGER | معرّف فريد بسيط |
| key | TEXT | مفتاح فريد للإذن (مثل action_resource) |
| description | TEXT | وصف قد يكون طويل |
| category | TEXT | تصنيف لتنظيم الأذونات (products, orders, users) |
| is_active | BOOLEAN | حالة بسيطة (true/false) |
| created_at | TIMESTAMP | تسجيل الوقت تلقائياً |
| updated_at | TIMESTAMP | تتبع التعديلات |

---

## 6. Primary Key

**PRIMARY KEY: id**

- المفتاح الأساسي هو `id`
- AUTO_INCREMENT لضمان القيمة الفريدة
- يُستخدم للربط مع جدول role_permissions

---

## 7. Foreign Keys

**لا توجد Foreign Keys في هذا الجدول**

(جدول permissions يُشار إليه من جداول أخرى، لا يشير إلى جداول أخرى)

الجداول التي تشير إليه:
- `role_permissions` → permissions(id)

---

## 8. Nullable

| Column | Nullable | Reason |
|---|---|---|
| id | NO | المفتاح الأساسي يجب أن يكون موجوداً |
| key | NO | مفتاح الإذن إلزامي وفريد |
| description | YES | الوصف اختياري |
| category | YES | التصنيف اختياري (لكن موصى به) |
| is_active | NO | يجب تحديد الحالة |
| created_at | NO | يُعيّن تلقائياً |
| updated_at | YES | يُعيّن عند التعديل فقط |

---

## 9. Default Values

| Column | Default | Reason |
|---|---|---|
| id | AUTO_INCREMENT | قيمة فريدة تلقائية |
| key | (none) | يجب إدخاله (مثل create_product) |
| description | NULL | اختياري |
| category | NULL | اختياري لكن موصى به |
| is_active | true | جميع الأذونات مفعّلة بشكل افتراضي |
| created_at | CURRENT_TIMESTAMP | الوقت الحالي |
| updated_at | NULL | يُعيّن عند أول تعديل |

---

## 10. Unique Constraints

**UNIQUE CONSTRAINT: key**

```
uq_permissions_key UNIQUE (key)
```

- مفتاح الإذن يجب أن يكون فريداً
- مثال: `create_product`, `edit_price`, `view_orders`
- لا يمكن إنشاء إذنين بنفس المفتاح

---

## 11. Check Constraints

```
chk_permissions_key_not_empty: key != ''
```

- مفتاح الإذن لا يمكن أن يكون فارغاً
- يجب أن يكون نصاً ذا معنى

---

## 12. Indexes

| Index Name | Columns | Type | Purpose |
|---|---|---|---|
| idx_permissions_key | key | UNIQUE | البحث السريع عن الإذن |
| idx_permissions_category | category | Regular | تجميع الأذونات حسب التصنيف |
| idx_permissions_is_active | is_active | Regular | تصفية الأذونات المفعّلة |

**معدل الاستخدام:**
- Index on `key`: بحث متكرر عند التحقق من الصلاحيات
- Index on `category`: استعلامات التجميع
- Index on `is_active`: فلترة الأذونات النشطة

---

## 13. Relationships

**Incoming Relationships (جداول تشير إلى permissions):**

1. **role_permissions** (One-to-Many)
   - One permission → Many roles
   - فكرة: إذن واحد يمكن أن يُعطى لأدوار متعددة

**Diagram:**
```
permissions
  └── role_permissions (fk_role_permissions_permission)
```

---

## 14. Business Rules

1. **نمط تسمية الأذونات:**
   - صيغة: `action_resource`
   - مثال: `create_product`, `edit_price`, `delete_order`
   - الصيغة: `verb_noun` (فعل_اسم)
   - يجب استخدام snake_case

2. **الأذونات المحجوزة (Reserved Permissions):**
   - لا يمكن حذف الأذونات الافتراضية
   - يمكن فقط تعطيلها (`is_active = false`)

3. **تفعيل/تعطيل الإذن:**
   - الإذن يمكن تعطيله دون حذفه
   - المستخدمون بالدور الذي يحتوي هذا الإذن سيفقدون الوصول

4. **عدم الحذف المباشر:**
   - إذا كان الإذن مرتبطاً بأدوار، يجب:
     - أولاً: إزالة الإذن من جميع الأدوار
     - ثانياً: تعطيل الإذن (`is_active = false`)
     - ثالثاً: حذفه (إن لزم الأمر)

---

## 15. Validation Rules

قبل إدراج/تحديث بيانات في جدول permissions:

1. **التحقق من المفتاح (key):**
   - يجب أن يكون نصاً غير فارغ
   - يجب أن يكون فريداً (UNIQUE)
   - صيغة: `verb_resource` بأحرف صغيرة
   - الطول: 5-50 حرف
   - أحرف مسموحة: a-z, 0-9, underscore

2. **التحقق من الوصف:**
   - اختياري
   - إذا مُدخل: الطول 0-500 حرف

3. **التحقق من التصنيف:**
   - اختياري
   - إذا مُدخل: قيم محددة مسبقاً
   - مثال: products, orders, users, reports, settings

4. **التحقق من الحالة:**
   - يجب أن تكون BOOLEAN (true/false)

---

## 16. Security Notes

1. **بيانات حساسة؟** نعم، جداً
   - جدول permissions هو **أساس نظام التحكم بالوصول**
   - أي خطأ في الأذونات قد يؤدي لخرق أمني

2. **من يمكنه الوصول؟**
   - قراءة: **admin فقط** و backend services
   - تعديل/إنشاء/حذف: **super-admin فقط**

3. **التدقيق:**
   - كل تغيير في permissions يجب تسجيله فوراً
   - من قام بالتغيير
   - التاريخ والساعة
   - القيمة القديمة والجديدة

4. **الأمان:**
   - لا يمكن للمستخدمين العاديين رؤية قائمة الأذونات
   - قائمة الأذونات يجب حماية في قاعدة البيانات
   - لا تُفصح عن أسماء الأذونات في الـ logs العادية

---

## 17. Performance Notes

1. **حجم الجدول:**
   - عدد الصفوف صغير جداً (20-100 سجل فقط)
   - لا توجد مشاكل أداء

2. **الفهرسة:**
   - Index على `key` مهم جداً (بحث متكرر)
   - Index على `category` لتجميع الأذونات

3. **التخزين المؤقت (Caching):**
   - **STRONGLY RECOMMENDED** تخزين مؤقت
   - تحميل الأذونات عند بدء التطبيق
   - إعادة تحميل عند تعديل أي إذن
   - الأداء: وقت الاستجابة < 1ms
   - حجم التخزين المؤقت: KB 2-5

4. **الاستعلامات الموصى بها:**
   ```
   SELECT * FROM permissions WHERE is_active = true
   SELECT * FROM permissions WHERE category = ?
   SELECT * FROM permissions WHERE key = ?
   ```

5. **تجنب:**
   - عدم استعلام permissions من قاعدة البيانات في كل طلب
   - يجب استخدام التخزين المؤقت دائماً

---

## 18. Future Expansion

1. **إضافة حقول:**
   - `resource_type` - نوع المورد (product, order, user)
   - `action_type` - نوع الإجراء (create, read, update, delete)
   - `scope` - نطاق الإذن (own, team, organization, global)

2. **الأذونات المشروطة:**
   - شروط إضافية لتطبيق الإذن
   - مثال: `edit_price` فقط إذا `branch_id = ?`

3. **إدارة متقدمة:**
   - `parent_permission` - إذن أب (وراثة)
   - `required_permissions` - أذونات مطلوبة
   - `conflicting_permissions` - أذونات متعارضة

4. **ميزات مستقبلية:**
   - أذونات مؤقتة (تنتهي بعد وقت معين)
   - أذونات مشروطة بالوقت (فقط خلال ساعات العمل)
   - أذونات حسب الموقع الجغرافي

---

**اكتمل: Permissions ✅**

يرجى المراجعة قبل الانتقال إلى الجدول التالي.
