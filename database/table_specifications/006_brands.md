# Table Specification: Brands

---

## 1. Table Name

**brands**

---

## 2. Purpose

**Why this table exists:**
- تخزين ماركات المنتجات
- تنظيم المنتجات حسب الماركة
- تسهيل البحث والفلترة حسب الماركة

**Responsibility:**
- حفظ معلومات الماركة الأساسية
- توفير روابط صديقة للـ URL (slug)
- دعم عرض ماركات محددة أو إخفاؤها

---

## 3. Description

جدول brands يحتوي على قائمة الماركات المتاحة في النظام.

كل ماركة قد يكون لها عدة منتجات.

الماركات توفر طريقة أخرى لتنظيم المنتجات بالإضافة إلى الفئات.

**مثال:**
- ماركات الألبان: Activia, Danone, Shubbak
- ماركات الزيوت: Bertolli, Carapelli, Olive
- ماركات الشوكولاتة: Kinder, Ferrero, Lindt

---

## 4. Columns

| Column Name | Data Type | Nullable | Default | Description |
|---|---|---|---|---|
| id | INTEGER | NO | AUTO_INCREMENT | المعرّف الفريد للماركة |
| name | TEXT | NO | NULL | اسم الماركة |
| slug | TEXT | NO | NULL | الرابط الصديق (danone) |
| description | TEXT | YES | NULL | وصف الماركة |
| website_url | TEXT | YES | NULL | موقع الماركة |
| logo_url | TEXT | YES | NULL | صورة الشعار |
| is_active | BOOLEAN | NO | true | هل الماركة مفعّلة |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP | تاريخ الإنشاء |
| updated_at | TIMESTAMP | YES | NULL | تاريخ آخر تعديل |
| deleted_at | TIMESTAMP | YES | NULL | تاريخ الحذف الناعم |

---

## 5. Data Type Explanation

| Column | Type | Reason |
|---|---|---|
| id | INTEGER | معرّف فريد |
| name | TEXT | اسم الماركة |
| slug | TEXT | رابط صديق (danone, nestle) |
| description | TEXT | وصف قد يكون طويل |
| website_url | TEXT | رابط موقع الماركة |
| logo_url | TEXT | رابط صورة الشعار |
| is_active | BOOLEAN | حالة بسيطة |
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

**لا توجد Foreign Keys قادمة إلى هذا الجدول**

الجداول التي تشير إليه:
- `products` → brands(id) [ON DELETE SET NULL]

---

## 8. Nullable

| Column | Nullable | Reason |
|---|---|---|
| id | NO | المفتاح الأساسي إلزامي |
| name | NO | اسم الماركة إلزامي |
| slug | NO | الرابط إلزامي وفريد |
| description | YES | الوصف اختياري |
| website_url | YES | الموقع اختياري |
| logo_url | YES | الشعار اختياري |
| is_active | NO | يجب تحديد الحالة |
| created_at | NO | يُعيّن تلقائياً |
| updated_at | YES | يُعيّن عند التعديل |
| deleted_at | YES | NULL حتى الحذف |

---

## 9. Default Values

| Column | Default | Reason |
|---|---|---|
| id | AUTO_INCREMENT | قيمة فريدة |
| name | (none) | يجب إدخاله |
| slug | (none) | يجب إدخاله |
| description | NULL | اختياري |
| website_url | NULL | اختياري |
| logo_url | NULL | اختياري |
| is_active | true | الماركات مفعّلة بشكل افتراضي |
| created_at | CURRENT_TIMESTAMP | الوقت الحالي |
| updated_at | NULL | يُعيّن عند أول تعديل |
| deleted_at | NULL | لم يتم الحذف |

---

## 10. Unique Constraints

**UNIQUE CONSTRAINT 1: name**
```
uq_brands_name UNIQUE (name)
```
- اسم الماركة يجب أن يكون فريداً

**UNIQUE CONSTRAINT 2: slug**
```
uq_brands_slug UNIQUE (slug)
```
- الرابط يجب أن يكون فريداً
- يُستخدم في الروابط (SEO)

---

## 11. Check Constraints

```
chk_brands_name_not_empty: name != ''

chk_brands_slug_not_empty: slug != ''

chk_brands_website_url_valid: website_url IS NULL OR website_url LIKE 'http%'
```

---

## 12. Indexes

| Index Name | Columns | Type | Purpose |
|---|---|---|---|
| idx_brands_name | name | Regular | البحث برقم الماركة |
| idx_brands_slug | slug | UNIQUE | البحث السريع برابط الماركة |
| idx_brands_is_active | is_active | Regular | تصفية الماركات المفعّلة |

**معدل الاستخدام:**
- Index on `slug`: متكرر في الاستعلامات
- Index on `name`: بحث برقم الماركة
- Index on `is_active`: فلترة الماركات النشطة

---

## 13. Relationships

**Incoming Relationships:**

1. **products** (One-to-Many)
   - One brand → Many products
   - المنتجات من الماركة

**Diagram:**
```
brands
  └── products (كل منتج من ماركة)
```

---

## 14. Business Rules

1. **الماركات الفريدة:**
   - كل ماركة لها اسم فريد
   - كل ماركة لها رابط فريد

2. **الحذف:**
   - لا يمكن حذف ماركة بها منتجات
   - استخدام الحذف الناعم (`deleted_at = timestamp`)
   - أو فقط تعطيل الماركة (`is_active = false`)

3. **الروابط:**
   - كل ماركة لها رابط فريد وصديق (slug)
   - الروابط لا تتغير (ثابتة للـ SEO)
   - صيغة: `lowercase-with-hyphens`

4. **النشاط:**
   - الماركات غير النشطة قد تُخفى من الواجهة
   - لكن المنتجات فيها قد تبقى مرئية (حسب الإعدادات)

---

## 15. Validation Rules

قبل إدراج/تحديث بيانات في جدول brands:

1. **التحقق من الاسم:**
   - يجب أن يكون نصاً غير فارغ
   - يجب أن يكون فريداً
   - الطول: 2-100 حرف
   - بدون أحرف غريبة

2. **التحقق من الرابط (slug):**
   - يجب أن يكون نصاً غير فارغ
   - صيغة: `[a-z0-9-]+`
   - بدون مسافات أو أحرف خاصة
   - يجب أن يكون فريداً
   - الطول: 2-100 حرف

3. **التحقق من الموقع:**
   - اختياري
   - إذا مُدخل: يجب أن يكون رابط صحيح (URL)
   - يجب أن يبدأ بـ http:// أو https://

4. **التحقق من الشعار:**
   - اختياري
   - إذا مُدخل: يجب أن يكون رابط صحيح (URL)

---

## 16. Security Notes

1. **بيانات حساسة؟** لا
   - جدول brands لا يحتوي على بيانات حساسة
   - معلومات علنية

2. **من يمكنه الوصول؟**
   - قراءة: جميع المستخدمين
   - تعديل/إنشاء/حذف: admin فقط

3. **التدقيق:**
   - تغييرات الماركات يجب تسجيلها (للـ SEO)

---

## 17. Performance Notes

1. **حجم الجدول:**
   - جدول صغير جداً (50-500 ماركة متوقعة)
   - بطء النمو جداً

2. **الفهرسة:**
   - Index على `slug` و `name` مهمة للبحث

3. **التخزين المؤقت (Caching):**
   - **STRONGLY RECOMMENDED**
   - تحميل جميع الماركات عند بدء التطبيق
   - إعادة تحميل عند تعديل أي ماركة
   - حجم التخزين المؤقت: KB 5-50

4. **الاستعلامات الموصى بها:**
   ```
   SELECT * FROM brands WHERE is_active = true
   SELECT * FROM brands WHERE slug = ?
   ```

---

## 18. Future Expansion

1. **إضافة حقول:**
   - `country_of_origin` - دولة المنشأ
   - `year_founded` - سنة التأسيس
   - `contact_email` - بريد التواصل

2. **الصور:**
   - `cover_image_url` - صورة غلاف
   - `featured_image_url` - صورة مميزة

3. **الإحصائيات:**
   - `product_count` - عدد المنتجات
   - `popularity_score` - نقاط الشهرة

4. **الترتيب:**
   - `display_order` - ترتيب العرض
   - `featured` - ماركة مميزة

---

**اكتمل: Brands ✅**

يرجى المراجعة قبل الانتقال إلى الجدول التالي.
