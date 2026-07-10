# Table Specification: Roles

---

## 1. Table Name

**roles**

---

## 2. Purpose

**Why this table exists:**
- نظام إدارة الأدوار (Role-Based Access Control)
- تحديد المستويات المختلفة من الوصول والصلاحيات
- تسهيل إدارة الأذونات للمستخدمين

**Responsibility:**
- تخزين أنواع الأدوار في النظام (customer, admin, supermarket_owner, etc.)
- ربط المستخدمين بالأدوار المختلفة
- توفير قاعدة لنظام الأذونات

---

## 3. Description

جدول الأدوار ينظم هيكل السيطرة على الوصول في النظام.

كل دور يمثل مجموعة من الصلاحيات والمسؤوليات.

يربط جدول `user_roles` بين المستخدمين والأدوار.

يربط جدول `role_permissions` بين الأدوار والأذونات المحددة.

**مثال:**
- دور "customer" = يمكنه البحث عن الأسعار، إنشاء الطلبات، عرض المفضلات
- دور "admin" = إدارة كاملة للنظام
- دور "supermarket_owner" = إدارة فروع السوبر ماركت وتحديث الأسعار

---

## 4. Columns

| Column Name | Data Type | Nullable | Default | Description |
|---|---|---|---|---|
| id | INTEGER | NO | AUTO_INCREMENT | المعرّف الفريد للدور |
| name | TEXT | NO | NULL | اسم الدور (customer, admin, etc.) |
| description | TEXT | YES | NULL | شرح تفصيلي لمسؤوليات الدور |
| is_active | BOOLEAN | NO | true | هل الدور مفعّل أم معطّل |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP | تاريخ إنشاء الدور |
| updated_at | TIMESTAMP | YES | NULL | تاريخ آخر تعديل |

---

## 5. Data Type Explanation

| Column | Type | Reason |
|---|---|---|
| id | INTEGER | معرّف فريد بسيط وسريع |
| name | TEXT | اسم الدور (نص مرن) |
| description | TEXT | وصف تفصيلي قد يكون طويل |
| is_active | BOOLEAN | حالة بسيطة (true/false) |
| created_at | TIMESTAMP | تسجيل الوقت تلقائياً |
| updated_at | TIMESTAMP | تتبع التعديلات |

---

## 6. Primary Key

**PRIMARY KEY: id**

- المفتاح الأساسي هو `id`
- AUTO_INCREMENT لضمان القيمة الفريدة
- يُستخدم للربط مع الجداول الأخرى

---

## 7. Foreign Keys

**لا توجد Foreign Keys في هذا الجدول**

(جدول roles يُشار إليه من جداول أخرى، لا يشير إلى جداول أخرى)

الجداول التي تشير إليه:
- `user_roles` → roles(id)
- `role_permissions` → roles(id)

---

## 8. Nullable

| Column | Nullable | Reason |
|---|---|---|
| id | NO | المفتاح الأساسي يجب أن يكون موجوداً |
| name | NO | اسم الدور إلزامي |
| description | YES | الوصف اختياري |
| is_active | NO | يجب تحديد الحالة |
| created_at | NO | يُعيّن تلقائياً |
| updated_at | YES | يُعيّن عند التعديل فقط |

---

## 9. Default Values

| Column | Default | Reason |
|---|---|---|
| id | AUTO_INCREMENT | قيمة فريدة تلقائية |
| name | (none) | يجب إدخاله من المستخدم |
| description | NULL | اختياري |
| is_active | true | جميع الأدوار مفعّلة بشكل افتراضي عند الإنشاء |
| created_at | CURRENT_TIMESTAMP | الوقت الحالي |
| updated_at | NULL | يُعيّن عند أول تعديل |

---

## 10. Unique Constraints

**UNIQUE CONSTRAINT: name**

```
uq_roles_name UNIQUE (name)
```

- اسم الدور يجب أن يكون فريداً
- لا يمكن إنشاء دورين بنفس الاسم
- يمنع التكرار والالتباس

---

## 11. Check Constraints

```
chk_roles_name_not_empty: name != ''
```

- اسم الدور لا يمكن أن يكون نصاً فارغاً
- يضمن وجود اسم معنى

---

## 12. Indexes

| Index Name | Columns | Type | Purpose |
|---|---|---|---|
| idx_roles_name | name | UNIQUE | البحث السريع عن الدور باسمه |
| idx_roles_is_active | is_active | Regular | تصفية الأدوار المفعّلة |

**معدل الاستخدام:**
- Index on `name`: بحث متكرر عند تسجيل المستخدم
- Index on `is_active`: فلترة الأدوار النشطة

---

## 13. Relationships

**Incoming Relationships (جداول تشير إلى roles):**

1. **user_roles** (One-to-Many)
   - One role → Many users
   - فكرة: دور واحد يمكن أن يُعطى لعدة مستخدمين

2. **role_permissions** (One-to-Many)
   - One role → Many permissions
   - فكرة: دور واحد يمكن أن يحتوي على أذونات متعددة

**Diagram:**
```
roles
  ├── user_roles (fk_user_roles_role)
  └── role_permissions (fk_role_permissions_role)
```

---

## 14. Business Rules

1. **الأدوار المحجوزة (Reserved Roles):**
   - `customer` - المستخدم العادي
   - `admin` - مسؤول النظام
   - `supermarket_owner` - مالك السوبر ماركت
   - `branch_manager` - مدير الفرع
   - لا يمكن حذفها (فقط تعطيلها)

2. **تفعيل/تعطيل الدور:**
   - الدور يمكن تعطيله بدلاً من حذفه
   - `is_active = false` لتعطيل الدور
   - المستخدمون بالدور المعطّل يفقدون الأذونات

3. **عدم الحذف المباشر:**
   - لا يمكن حذف دور إذا كان لديه مستخدمون
   - يجب تعطيل الدور أولاً (`is_active = false`)
   - ثم إزالة المستخدمين منه
   - ثم حذفه (إن لزم الأمر)

4. **تعديل الأدوار:**
   - يمكن تعديل الوصف والحالة
   - تعديل الاسم محفوف بالمخاطر (قد يكسر الأنظمة)

---

## 15. Validation Rules

قبل إدراج/تحديث بيانات في جدول roles:

1. **التحقق من الاسم:**
   - يجب أن يكون النص غير فارغ
   - يجب أن يكون فريداً (UNIQUE)
   - الطول: 3-50 حرف

2. **التحقق من الوصف:**
   - اختياري
   - إذا مُدخل: الطول 0-500 حرف

3. **التحقق من الحالة:**
   - يجب أن تكون BOOLEAN (true/false)
   - لا قيم أخرى مقبولة

---

## 16. Security Notes

1. **بيانات حساسة؟** نعم، جزئياً
   - جدول roles ليس حساساً من حيث البيانات الشخصية
   - لكنه حساس من حيث **التحكم بالوصول**
   - أي تعديل يجب أن يُسجّل في audit_logs

2. **من يمكنه الوصول؟**
   - قراءة: جميع المستخدمين (يحتاجون لمعرفة الأدوار)
   - تعديل/إنشاء/حذف: **admin فقط**

3. **التدقيق:**
   - كل تغيير في roles يجب تسجيله
   - user_id من قام بالتغيير
   - التاريخ والساعة
   - القيمة القديمة والجديدة

4. **الأدوار المحجوزة:**
   - لا يمكن حذف الأدوار الافتراضية (customer, admin)
   - لا يمكن تغيير اسمها

---

## 17. Performance Notes

1. **حجم الجدول:**
   - عدد الصفوف صغير جداً (5-20 سجل فقط)
   - لا توجد مشاكل أداء

2. **الفهرسة:**
   - Index على `name` مهم للبحث السريع
   - Index على `is_active` لتصفية الأدوار

3. **التخزين المؤقت (Caching):**
   - **STRONGLY RECOMMENDED** تخزين مؤقت
   - تحميل الأدوار عند بدء التطبيق
   - إعادة تحميل عند تعديل أي دور
   - الأداء: وقت الاستجابة < 1ms

4. **الاستعلامات:**
   ```
   - SELECT * FROM roles WHERE is_active = true
   - SELECT * FROM roles WHERE name = ?
   ```

---

## 18. Future Expansion

1. **إضافة حقول:**
   - `color_code` - لون للدور (عرض في الـ UI)
   - `priority` - أولوية الدور (عند تضارب الأذونات)
   - `icon` - رمز الدور

2. **إدارة متقدمة:**
   - `parent_role_id` - دور أب (وراثة الأذونات)
   - `visible_to_roles` - أي أدوار يمكنها رؤية هذا الدور

3. **تدقيق:**
   - `created_by` - من أنشأ الدور
   - `updated_by` - من عدّل الدور آخر مرة

4. **ميزات مستقبلية:**
   - نظام الأدوار الديناميكية
   - الأذونات المشروطة (condition-based permissions)
   - أدوار مؤقتة (temporary roles)

---

**اكتمل: Roles ✅**

يرجى المراجعة قبل الانتقال إلى الجدول التالي.
