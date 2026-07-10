# Table Specification: Units

---

## 1. Table Name

**units**

---

## 2. Purpose

**Why this table exists:**
- تخزين وحدات القياس المختلفة
- توحيد طريقة قياس المنتجات
- دعم تحويلات الوحدات

**Responsibility:**
- حفظ أسماء وحدات القياس
- تخزين الرموز القياسية للوحدات
- توفير قائمة موحدة للتطبيق والمتجر

---

## 3. Description

جدول units يحتوي على وحدات القياس المستخدمة لقياس المنتجات.

كل منتج له وحدة قياس (مثل كيلوغرام أو لتر).

الوحدات موحدة ومشتركة بين جميع المنتجات.

**أمثلة الوحدات:**
- الوزن: كيلوغرام (kg), غرام (g)
- الحجم: لتر (L), ملي لتر (ml)
- العدد: حبة (piece), علبة (box), رزمة (pack)

---

## 4. Columns

| Column Name | Data Type | Nullable | Default | Description |
|---|---|---|---|---|
| id | INTEGER | NO | AUTO_INCREMENT | المعرّف الفريد للوحدة |
| name | TEXT | NO | NULL | اسم الوحدة كاملاً (kilogram) |
| symbol | TEXT | NO | NULL | الرمز المختصر (kg) |
| category | TEXT | YES | NULL | تصنيف الوحدة (weight, volume, count) |
| description | TEXT | YES | NULL | وصف الوحدة |
| is_active | BOOLEAN | NO | true | هل الوحدة مفعّلة |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP | تاريخ الإنشاء |
| updated_at | TIMESTAMP | YES | NULL | تاريخ آخر تعديل |

---

## 5. Data Type Explanation

| Column | Type | Reason |
|---|---|---|
| id | INTEGER | معرّف فريد |
| name | TEXT | اسم الوحدة |
| symbol | TEXT | الرمز المختصر |
| category | TEXT | تصنيف (weight, volume, count) |
| description | TEXT | وصف الوحدة |
| is_active | BOOLEAN | حالة بسيطة |
| dates | TIMESTAMP | تتبع الأوقات |

---

## 6. Primary Key

**PRIMARY KEY: id**

- المفتاح الأساسي هو `id`
- AUTO_INCREMENT
- يُستخدم للربط مع جدول products

---

## 7. Foreign Keys

**لا توجد Foreign Keys قادمة إلى هذا الجدول**

الجداول التي تشير إليه:
- `products` → units(id) [ON DELETE RESTRICT]

---

## 8. Nullable

| Column | Nullable | Reason |
|---|---|---|
| id | NO | المفتاح الأساسي إلزامي |
| name | NO | اسم الوحدة إلزامي |
| symbol | NO | الرمز إلزامي |
| category | YES | التصنيف اختياري (لكن موصى به) |
| description | YES | الوصف اختياري |
| is_active | NO | يجب تحديد الحالة |
| created_at | NO | يُعيّن تلقائياً |
| updated_at | YES | يُعيّن عند التعديل |

---

## 9. Default Values

| Column | Default | Reason |
|---|---|---|
| id | AUTO_INCREMENT | قيمة فريدة |
| name | (none) | يجب إدخاله |
| symbol | (none) | يجب إدخاله |
| category | NULL | اختياري |
| description | NULL | اختياري |
| is_active | true | الوحدات مفعّلة بشكل افتراضي |
| created_at | CURRENT_TIMESTAMP | الوقت الحالي |
| updated_at | NULL | يُعيّن عند أول تعديل |

---

## 10. Unique Constraints

**UNIQUE CONSTRAINT 1: name**
```
uq_units_name UNIQUE (name)
```
- اسم الوحدة يجب أن يكون فريداً

**UNIQUE CONSTRAINT 2: symbol**
```
uq_units_symbol UNIQUE (symbol)
```
- الرمز يجب أن يكون فريداً
- مثال: kg, L, piece

---

## 11. Check Constraints

```
chk_units_name_not_empty: name != ''

chk_units_symbol_not_empty: symbol != ''
```

---

## 12. Indexes

| Index Name | Columns | Type | Purpose |
|---|---|---|---|
| idx_units_name | name | UNIQUE | البحث برقم الوحدة |
| idx_units_symbol | symbol | UNIQUE | البحث برمز الوحدة |
| idx_units_category | category | Regular | تجميع الوحدات حسب التصنيف |
| idx_units_is_active | is_active | Regular | تصفية الوحدات المفعّلة |

**معدل الاستخدام:**
- Index on `symbol`: متكرر في عرض المنتجات
- Index on `category`: استعلامات التجميع

---

## 13. Relationships

**Incoming Relationships:**

1. **products** (One-to-Many)
   - One unit → Many products
   - المنتجات بهذه الوحدة

**Diagram:**
```
units
  └── products (كل منتج برقم وحدة)
```

---

## 14. Business Rules

1. **الوحدات الموحدة:**
   - يجب استخدام وحدات موحدة فقط
   - لا يمكن إضافة وحدات عشوائية

2. **الوحدات الافتراضية:**
   - يجب أن تكون هناك مجموعة افتراضية من الوحدات
   - مثال: kg, g, L, ml, piece, box, pack

3. **عدم الحذف:**
   - لا يمكن حذف وحدة بها منتجات
   - استخدام التعطيل (`is_active = false`) بدلاً من الحذف

4. **النشاط:**
   - الوحدات غير النشطة لا تظهر للمستخدمين
   - لكن المنتجات بها تبقى موجودة

---

## 15. Validation Rules

قبل إدراج/تحديث بيانات في جدول units:

1. **التحقق من الاسم:**
   - يجب أن يكون نصاً غير فارغ
   - يجب أن يكون فريداً
   - الطول: 2-50 حرف
   - بدون أحرف غريبة

2. **التحقق من الرمز:**
   - يجب أن يكون نصاً غير فارغ
   - يجب أن يكون فريداً
   - الطول: 1-10 أحرف
   - أحرف مسموحة: a-z, 0-9

3. **التحقق من التصنيف:**
   - اختياري
   - إذا مُدخل: قيم محددة مسبقاً
   - مثال: weight, volume, count, length, area

---

## 16. Security Notes

1. **بيانات حساسة؟** لا
   - جدول units لا يحتوي على بيانات حساسة
   - معلومات علنية

2. **من يمكنه الوصول؟**
   - قراءة: جميع المستخدمين
   - تعديل/إنشاء/حذف: admin فقط

---

## 17. Performance Notes

1. **حجم الجدول:**
   - جدول صغير جداً (10-50 وحدة متوقعة)
   - بطء النمو جداً جداً

2. **الفهرسة:**
   - Index على `symbol` و `name` مهمة

3. **التخزين المؤقت (Caching):**
   - **STRONGLY RECOMMENDED** - تخزين مؤقت قوي جداً
   - تحميل جميع الوحدات عند بدء التطبيق
   - إعادة تحميل عند تعديل أي وحدة
   - حجم التخزين المؤقت: KB 1-2 فقط

4. **الاستعلامات الموصى بها:**
   ```
   SELECT * FROM units WHERE is_active = true
   SELECT * FROM units WHERE symbol = ?
   ```

5. **ملاحظة أداء:**
   - هذا الجدول **يجب أن يكون في الذاكرة** دائماً
   - لا تبحث عنه في قاعدة البيانات مع كل طلب

---

## 18. Future Expansion

1. **إضافة حقول:**
   - `conversion_factor` - معامل التحويل
   - `base_unit_id` - الوحدة الأساسية

2. **التحويلات:**
   - جدول `unit_conversions` منفصل
   - مثال: 1 kg = 1000 g
   - مثال: 1 L = 1000 ml

3. **الترتيب:**
   - `display_order` - ترتيب العرض
   - `priority` - أولوية الاستخدام

4. **الميزات:**
   - `decimal_places` - عدد المنازل العشرية
   - `requires_fractional` - هل تدعم الكسور

---

**اكتمل: Units ✅**

يرجى المراجعة قبل الانتقال إلى الجدول التالي.
