# Table Specification: Categories

---

## 1. Table Name

**categories**

---

## 2. Purpose

**Why this table exists:**
- تنظيم المنتجات في فئات هرمية
- تسهيل التصفح والبحث للمستخدمين
- بناء بنية تحتية لتصنيف المنتجات

**Responsibility:**
- تخزين أسماء الفئات
- إنشاء علاقات هرمية بين الفئات
- توفير روابط صديقة للـ URL (slug)
- دعم الفئات الفرعية

---

## 3. Description

جدول categories ينظم المنتجات في بنية هرمية.

يدعم الفئات الفرعية (nested categories) حتى عمق محدد.

كل فئة قد تحتوي على فئات فرعية (self-referencing).

**مثال البنية الهرمية:**
```
الفئات الرئيسية:
  ├── الخضروات والفواكه
  │   ├── الخضروات الطازة
  │   │   ├── الخضروات الورقية
  │   │   ├── الجذرية
  │   ├── الفواكه
  │
  ├── الألبان
  │   ├── الحليب
  │   ├── الجبن
  │
  └── اللحوم
      ├── لحم البقر
      ├── لحم الدجاج
```

كل الأسهم تُمثل علاقة `parent_id` في نفس الجدول.

---

## 4. Columns

| Column Name | Data Type | Nullable | Default | Description |
|---|---|---|---|---|
| id | INTEGER | NO | AUTO_INCREMENT | المعرّف الفريد للفئة |
| parent_id | INTEGER | YES | NULL | معرّف الفئة الأب (للفئات الفرعية) |
| name | TEXT | NO | NULL | اسم الفئة |
| slug | TEXT | NO | NULL | الرابط الصديق (vegetables-fresh) |
| description | TEXT | YES | NULL | وصف الفئة |
| image_url | TEXT | YES | NULL | صورة الفئة (للعرض) |
| is_active | BOOLEAN | NO | true | هل الفئة مفعّلة |
| display_order | INTEGER | YES | 0 | ترتيب العرض |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP | تاريخ الإنشاء |
| updated_at | TIMESTAMP | YES | NULL | تاريخ آخر تعديل |
| deleted_at | TIMESTAMP | YES | NULL | تاريخ الحذف الناعم |

---

## 5. Data Type Explanation

| Column | Type | Reason |
|---|---|---|
| id | INTEGER | معرّف فريد |
| parent_id | INTEGER | إشارة إلى نفس الجدول (self-referencing) |
| name | TEXT | اسم الفئة |
| slug | TEXT | رابط صديق وفريد (vegetables-fresh) |
| description | TEXT | وصف قد يكون طويل |
| image_url | TEXT | رابط الصورة |
| is_active | BOOLEAN | حالة بسيطة |
| display_order | INTEGER | ترتيب الظهور |
| dates | TIMESTAMP | تتبع الأوقات |
| deleted_at | TIMESTAMP | الحذف الناعم |

---

## 6. Primary Key

**PRIMARY KEY: id**

- المفتاح الأساسي هو `id`
- AUTO_INCREMENT
- يُستخدم للربط مع جدول products

---

## 7. Foreign Keys

**FOREIGN KEY: parent_id**

```
fk_categories_parent: parent_id REFERENCES categories(id) ON DELETE RESTRICT
```

- `parent_id` يشير إلى `categories(id)` (نفس الجدول)
- ON DELETE RESTRICT: لا يمكن حذف فئة إذا كانت لديها فئات فرعية
- NULL عندما تكون الفئة رئيسية (بدون أب)

---

## 8. Nullable

| Column | Nullable | Reason |
|---|---|---|
| id | NO | المفتاح الأساسي إلزامي |
| parent_id | YES | NULL للفئات الرئيسية |
| name | NO | اسم الفئة إلزامي |
| slug | NO | الرابط إلزامي وفريد |
| description | YES | الوصف اختياري |
| image_url | YES | الصورة اختيارية |
| is_active | NO | يجب تحديد الحالة |
| display_order | YES | الترتيب اختياري (استخدام id كبديل) |
| created_at | NO | يُعيّن تلقائياً |
| updated_at | YES | يُعيّن عند التعديل |
| deleted_at | YES | NULL حتى الحذف |

---

## 9. Default Values

| Column | Default | Reason |
|---|---|---|
| id | AUTO_INCREMENT | قيمة فريدة |
| parent_id | NULL | فئة رئيسية بشكل افتراضي |
| name | (none) | يجب إدخاله |
| slug | (none) | يجب إدخاله |
| description | NULL | اختياري |
| image_url | NULL | اختياري |
| is_active | true | الفئات مفعّلة بشكل افتراضي |
| display_order | 0 | ترتيب افتراضي |
| created_at | CURRENT_TIMESTAMP | الوقت الحالي |
| updated_at | NULL | يُعيّن عند أول تعديل |
| deleted_at | NULL | لم يتم الحذف |

---

## 10. Unique Constraints

**UNIQUE CONSTRAINT 1: slug**
```
uq_categories_slug UNIQUE (slug)
```
- الرابط يجب أن يكون فريداً عالمياً
- يُستخدم في الروابط (SEO)
- مثال: "vegetables", "fresh-vegetables"

---

## 11. Check Constraints

```
chk_categories_name_not_empty: name != ''

chk_categories_slug_not_empty: slug != ''

chk_categories_no_self_parent: parent_id != id

chk_categories_display_order_non_negative: display_order >= 0
```

---

## 12. Indexes

| Index Name | Columns | Type | Purpose |
|---|---|---|---|
| idx_categories_slug | slug | UNIQUE | البحث السريع برابط الفئة |
| idx_categories_parent_id | parent_id | Regular | الاستعلام عن الفئات الفرعية |
| idx_categories_is_active | is_active | Regular | تصفية الفئات المفعّلة |
| idx_categories_name | name | Regular | البحث برقم الفئة |

**معدل الاستخدام:**
- Index on `slug`: متكرر جداً في الاستعلامات
- Index on `parent_id`: استعلامات الفئات الفرعية
- Index on `is_active`: فلترة الفئات النشطة

---

## 13. Relationships

**Incoming Relationships:**

1. **categories** (نفس الجدول - Self-Reference)
   - One category (parent) → Many categories (children)
   - الفئات الفرعية

2. **products** (One-to-Many)
   - One category → Many products
   - المنتجات في الفئة

**Outgoing Relationships:**

1. **categories** (نفس الجدول - Self-Reference)
   - Many categories (children) → One category (parent)

**Diagram:**
```
categories
  ├── categories (parent) [self-reference]
  └── products (كل منتج في فئة)
```

---

## 14. Business Rules

1. **الهرمية:**
   - الفئات الرئيسية: `parent_id = NULL`
   - الفئات الفرعية: `parent_id != NULL`
   - عمق الهرمية: الحد الأقصى 5 مستويات (توصية)

2. **منع الدورات:**
   - لا يمكن أن تشير الفئة إلى نفسها
   - لا يمكن إنشاء دورة (A→B→C→A)
   - يجب التحقق من الهرمية قبل كل تحديث

3. **الحذف:**
   - لا يمكن حذف فئة بها فئات فرعية
   - لا يمكن حذف فئة بها منتجات
   - استخدام الحذف الناعم (`deleted_at = timestamp`)

4. **الروابط:**
   - كل فئة لها رابط فريد وصديق (slug)
   - الروابط لا تتغير (ثابتة للـ SEO)
   - صيغة: `lowercase-with-hyphens`

5. **النشاط:**
   - الفئات غير النشطة لا تظهر للمستخدمين
   - لكن المنتجات فيها قد تبقى مرئية (حسب الإعدادات)

---

## 15. Validation Rules

قبل إدراج/تحديث بيانات في جدول categories:

1. **التحقق من الاسم:**
   - يجب أن يكون نصاً غير فارغ
   - الطول: 2-100 حرف
   - بدون أحرف غريبة

2. **التحقق من الرابط (slug):**
   - يجب أن يكون نصاً غير فارغ
   - صيغة: `[a-z0-9-]+`
   - بدون مسافات أو أحرف خاصة
   - يجب أن يكون فريداً
   - الطول: 3-100 حرف

3. **التحقق من الفئة الأب:**
   - اختياري
   - إذا مُدخل: يجب أن يشير إلى فئة موجودة
   - يجب أن لا يكون نفس الفئة
   - يجب أن لا ينشئ دورة

4. **التحقق من الصورة:**
   - اختيارية
   - يجب أن تكون رابط صحيح (URL)

---

## 16. Security Notes

1. **بيانات حساسة؟** لا
   - جدول categories لا يحتوي على بيانات حساسة
   - معلومات علنية

2. **من يمكنه الوصول؟**
   - قراءة: جميع المستخدمين
   - تعديل/إنشاء/حذف: admin فقط

3. **التدقيق:**
   - تغييرات الفئات يجب تسجيلها (للـ SEO)
   - من قام بالتغيير والوقت والقيم

---

## 17. Performance Notes

1. **حجم الجدول:**
   - جدول صغير نسبياً (100-1000 فئة متوقعة)
   - بطء النمو

2. **الفهرسة:**
   - Index على `slug`: **CRITICAL** (استعلامات متكررة)
   - Index على `parent_id`: مهم للاستعلامات الهرمية

3. **التخزين المؤقت (Caching):**
   - **STRONGLY RECOMMENDED**
   - تحميل جميع الفئات عند بدء التطبيق
   - إعادة تحميل عند تعديل أي فئة
   - حجم التخزين المؤقت: KB 50-200

4. **الاستعلامات الموصى بها:**
   ```
   SELECT * FROM categories WHERE parent_id IS NULL
   SELECT * FROM categories WHERE parent_id = ?
   SELECT * FROM categories WHERE slug = ?
   ```

5. **تحذير:**
   - لا تُحمّل الهرمية العميقة بشكل متكرر
   - استخدم الفهارس على `parent_id`

---

## 18. Future Expansion

1. **إضافة حقول:**
   - `seo_title` - عنوان SEO
   - `seo_description` - وصف SEO
   - `meta_keywords` - كلمات مفتاحية

2. **الصور:**
   - `banner_image_url` - صورة الفئة
   - `thumbnail_image_url` - صورة مصغرة
   - `icon_url` - أيقونة الفئة

3. **الإحصائيات:**
   - `product_count` - عدد المنتجات (denormalized)
   - `average_price` - متوسط السعر (denormalized)

4. **الميزات:**
   - `featured` - فئة مميزة (على الصفحة الرئيسية)
   - `commission_rate` - نسبة العمولة
   - `popularity_score` - نقاط الشهرة

5. **التحقق:**
   - `requires_age_verification` - هل تحتاج تحقق من العمر
   - `restricted_to_regions` - مناطق مسموحة

---

**اكتمل: Categories ✅**

يرجى المراجعة قبل الانتقال إلى الجدول التالي.
