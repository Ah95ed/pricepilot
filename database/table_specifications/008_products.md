# Table Specification: Products

---

## 1. Table Name

**products**

---

## 2. Purpose

**Why this table exists:**
- تخزين المنتجات الأساسية في النظام
- نقطة التجميع المركزية لمعلومات المنتج
- بناء كتالوج موحد للمنتجات

**Responsibility:**
- حفظ معلومات المنتج الأساسية (اسم، وصف، باركود)
- ربط المنتج بالفئة والماركة والوحدة
- تخزين صور المنتج
- تتبع حالة المنتج (مفعّل، محذوف)

---

## 3. Description

جدول products هو **الكتالوج المركزي** للمنتجات في النظام.

كل منتج يُنشأ مرة واحدة فقط ولا يُحذف أبداً (soft delete فقط).

يحتوي على المعلومات الأساسية للمنتج التي لا تتغير كثيراً.

المعلومات المتغيرة (الأسعار، المخزون) تُخزن في جدول `market_products`.

**الفلسفة:**
```
"Product is created once, priced many times"

products (الكتالوج الأساسي - لا يتغير)
  ↓
market_products (التسعير حسب الفرع - يتغير)
  ↓
price_history (سجل الأسعار - لا يُحذف)
```

---

## 4. Columns

| Column Name | Data Type | Nullable | Default | Description |
|---|---|---|---|---|
| id | INTEGER | NO | AUTO_INCREMENT | المعرّف الفريد للمنتج |
| barcode | TEXT | NO | NULL | الباركود (فريد عالمياً) |
| sku | TEXT | YES | NULL | رمز المخزن (اختياري) |
| name | TEXT | NO | NULL | اسم المنتج |
| description | TEXT | YES | NULL | وصف تفصيلي |
| brand_id | INTEGER | YES | NULL | معرّف الماركة |
| category_id | INTEGER | YES | NULL | معرّف الفئة |
| unit_id | INTEGER | YES | NULL | معرّف وحدة القياس |
| base_price | DECIMAL(10,2) | YES | NULL | السعر الأساسي (للمرجع فقط) |
| image_url | TEXT | YES | NULL | رابط صورة المنتج |
| is_active | BOOLEAN | NO | true | هل المنتج مفعّل |
| created_at | TIMESTAMP | NO | CURRENT_TIMESTAMP | تاريخ الإنشاء |
| updated_at | TIMESTAMP | YES | NULL | تاريخ آخر تعديل |
| deleted_at | TIMESTAMP | YES | NULL | تاريخ الحذف الناعم |

---

## 5. Data Type Explanation

| Column | Type | Reason |
|---|---|---|
| id | INTEGER | معرّف فريد |
| barcode | TEXT | باركود فريد عالمياً |
| sku | TEXT | رمز المخزن (اختياري) |
| name | TEXT | اسم المنتج |
| description | TEXT | وصف طويل قد يكون 1000+ حرف |
| brand_id | INTEGER | إشارة إلى جدول brands |
| category_id | INTEGER | إشارة إلى جدول categories |
| unit_id | INTEGER | إشارة إلى جدول units |
| base_price | DECIMAL(10,2) | السعر الأساسي (للمرجع) |
| image_url | TEXT | رابط الصورة |
| is_active | BOOLEAN | حالة بسيطة |
| dates | TIMESTAMP | تتبع الأوقات |
| deleted_at | TIMESTAMP | الحذف الناعم |

---

## 6. Primary Key

**PRIMARY KEY: id**

- المفتاح الأساسي هو `id`
- AUTO_INCREMENT
- يُستخدم للربط مع جميع الجداول الأخرى

---

## 7. Foreign Keys

**FOREIGN KEY 1: brand_id**
```
fk_products_brand: brand_id REFERENCES brands(id) ON DELETE SET NULL
```

**FOREIGN KEY 2: category_id**
```
fk_products_category: category_id REFERENCES categories(id) ON DELETE SET NULL
```

**FOREIGN KEY 3: unit_id**
```
fk_products_unit: unit_id REFERENCES units(id) ON DELETE SET NULL
```

---

## 8. Nullable

| Column | Nullable | Reason |
|---|---|---|
| id | NO | المفتاح الأساسي إلزامي |
| barcode | NO | الباركود إلزامي وفريد |
| sku | YES | رمز المخزن اختياري |
| name | NO | اسم المنتج إلزامي |
| description | YES | الوصف اختياري |
| brand_id | YES | الماركة اختيارية |
| category_id | YES | الفئة اختيارية |
| unit_id | YES | الوحدة اختيارية |
| base_price | YES | السعر الأساسي للمرجع فقط |
| image_url | YES | الصورة اختيارية |
| is_active | NO | يجب تحديد الحالة |
| created_at | NO | يُعيّن تلقائياً |
| updated_at | YES | يُعيّن عند التعديل |
| deleted_at | YES | NULL حتى الحذف |

---

## 9. Default Values

| Column | Default | Reason |
|---|---|---|
| id | AUTO_INCREMENT | قيمة فريدة |
| barcode | (none) | يجب إدخاله |
| sku | NULL | اختياري |
| name | (none) | يجب إدخاله |
| description | NULL | اختياري |
| brand_id | NULL | اختيارية |
| category_id | NULL | اختيارية |
| unit_id | NULL | اختيارية |
| base_price | NULL | للمرجع فقط |
| image_url | NULL | اختيارية |
| is_active | true | مفعّل بشكل افتراضي |
| created_at | CURRENT_TIMESTAMP | الوقت الحالي |
| updated_at | NULL | يُعيّن عند أول تعديل |
| deleted_at | NULL | لم يتم الحذف |

---

## 10. Unique Constraints

**UNIQUE CONSTRAINT 1: barcode**
```
uq_products_barcode UNIQUE (barcode)
```

- **الباركود يجب أن يكون فريداً عالمياً**
- **الباركود لا يتغير أبداً** (يستخدم كمعرّف دائم)
- مثال: 4006381333931 (Lindt Chocolate)

**UNIQUE CONSTRAINT 2: sku** (اختيارية)
```
uq_products_sku UNIQUE (sku)
```

---

## 11. Check Constraints

```
chk_products_name_not_empty: name != ''

chk_products_barcode_not_empty: barcode != ''

chk_products_base_price_positive: base_price IS NULL OR base_price > 0
```

---

## 12. Indexes

| Index Name | Columns | Type | Purpose |
|---|---|---|---|
| idx_products_barcode | barcode | UNIQUE | **CRITICAL** - البحث السريع عن المنتج |
| idx_products_name | name | Regular | البحث برقم المنتج |
| idx_products_brand_id | brand_id | Regular | المنتجات من ماركة معينة |
| idx_products_category_id | category_id | Regular | المنتجات من فئة معينة |
| idx_products_is_active | is_active | Regular | تصفية المنتجات المفعّلة |
| idx_products_created_at | created_at | Regular | استعلامات التاريخ |

**معدل الاستخدام:**
- Index on `barcode`: **CRITICAL** (بحث متكرر جداً)
- Index on `category_id` و `brand_id`: تصفيات شائعة
- Index on `is_active`: فلترة المنتجات النشطة

---

## 13. Relationships

**Outgoing Relationships:**

1. **brands** (Many-to-One)
   - Many products → One brand

2. **categories** (Many-to-One)
   - Many products → One category

3. **units** (Many-to-One)
   - Many products → One unit

**Incoming Relationships:**

1. **market_products** (One-to-Many) **CRITICAL**
   - One product → Many market_products
   - كل سعر في كل فرع

2. **cart_items** (One-to-Many)
   - One product → Many cart items

3. **order_items** (One-to-Many)
   - One product → Many order items

4. **favorites** (One-to-Many)
   - One product → Many favorites

5. **reviews** (One-to-Many)
   - One product → Many reviews

**Diagram:**
```
brands, categories, units
         ↓
      products
         ↓
      market_products (السعر حسب الفرع)
      carts, orders, favorites, reviews
```

---

## 14. Business Rules

1. **الباركود:**
   - **الباركود يجب أن يكون فريداً عالمياً**
   - الباركود لا يتغير أبداً (ثابت دائماً)
   - يُستخدم كمعرّف دائم للمنتج
   - إذا غيّرنا الباركود، يُعتبر منتج جديد

2. **إنشاء المنتج:**
   - المنتج يُنشأ مرة واحدة فقط
   - لا يُحذف أبداً (فقط soft delete)
   - يمكن تعطيل المنتج بدلاً من حذفه

3. **الفئة والماركة:**
   - اختيارية (قد لا يعرفها المتجر في البداية)
   - يمكن تحديثها لاحقاً
   - إذا حُذفت الفئة/الماركة: `SET NULL` (المنتج يبقى)

4. **الأسعار:**
   - السعر الأساسي `base_price` للمرجع فقط
   - **الأسعار الفعلية موجودة في `market_products`**
   - كل فرع له سعره الخاص

5. **النشاط:**
   - المنتجات غير النشطة قد لا تظهر في البحث
   - لكن قد توجد في الطلبات القديمة

---

## 15. Validation Rules

قبل إدراج/تحديث بيانات في جدول products:

1. **التحقق من الباركود:**
   - يجب أن يكون نصاً غير فارغ
   - يجب أن يكون فريداً (UNIQUE)
   - الطول: 8-20 حرف
   - أرقام فقط أو مع أحرف خاصة
   - مثال: 4006381333931

2. **التحقق من الاسم:**
   - يجب أن يكون نصاً غير فارغ
   - الطول: 2-200 حرف
   - لا أحرف غريبة متطرفة

3. **التحقق من الوصف:**
   - اختياري
   - الطول: 0-2000 حرف

4. **التحقق من المراجع:**
   - brand_id: إذا مُدخل، يجب أن يشير إلى ماركة موجودة
   - category_id: إذا مُدخل، يجب أن يشير إلى فئة موجودة
   - unit_id: إذا مُدخل، يجب أن يشير إلى وحدة موجودة

5. **التحقق من الصورة:**
   - اختيارية
   - إذا مُدخلة: يجب أن تكون رابط صحيح (URL)

---

## 16. Security Notes

1. **بيانات حساسة؟** لا
   - جدول products لا يحتوي على بيانات حساسة
   - معلومات علنية

2. **من يمكنه الوصول؟**
   - قراءة: جميع المستخدمين
   - تعديل/إنشاء: admin و supermarket_owner
   - حذف (soft delete): admin فقط

3. **التدقيق:**
   - تغييرات المنتجات يجب تسجيلها (خاصة الباركود)
   - من قام بالتغيير والوقت والقيم

---

## 17. Performance Notes

1. **حجم الجدول:**
   - **جدول كبير جداً** (مئات الآلاف إلى ملايين المنتجات)
   - نمو سريع

2. **الفهرسة:**
   - Index على `barcode`: **CRITICAL** (كل بحث)
   - Index على `category_id` و `brand_id`: مهمة جداً
   - Index على `is_active`: مهمة للتصفية

3. **التخزين المؤقت (Caching):**
   - بيانات المنتج الفردي يجب تخزينها مؤقتاً
   - بعد جلب المنتج الأول
   - مدة الانتظار: ساعة أو أكثر
   - حتى التعديل التالي

4. **الاستعلامات الموصى بها:**
   ```
   SELECT * FROM products WHERE barcode = ? AND deleted_at IS NULL
   SELECT * FROM products WHERE category_id = ? AND is_active = true
   ```

5. **تجنب:**
   - لا تجلب بيانات منتج غير ضرورية مع كل استعلام
   - استخدم التخزين المؤقت للمنتجات المتكررة

6. **الأداء عند الملايين:**
   - عندما تتجاوز 1 مليون منتج:
     - استخدم partitioning حسب `category_id`
     - أو استخدم denormalization للأسعار الشائعة

---

## 18. Future Expansion

1. **إضافة حقول:**
   - `weight` - وزن المنتج
   - `dimensions` - الأبعاد
   - `expiration_date` - تاريخ الصلاحية
   - `country_of_origin` - دولة المنشأ

2. **معلومات غذائية:**
   - `calories` - السعرات الحرارية
   - `protein` - البروتينات
   - `fat` - الدهون
   - `allergens` - المواد المثيرة للحساسية

3. **التصنيفات:**
   - `eco_friendly` - صديق للبيئة
   - `organic` - عضوي
   - `vegan` - نباتي

4. **الصور:**
   - `thumbnail_url` - صورة مصغرة
   - `multiple_images` - صور متعددة

5. **المتغيرات:**
   - جدول `product_variants` منفصل
   - مثال: نفس المنتج بألوان مختلفة
   - مثال: نفس المنتج بأحجام مختلفة

---

**اكتمل: Products ✅**

**يرجى المراجعة الشاملة للـ 7 جداول الأولى قبل الانتقال إلى المزيد.**

---

## ملخص الـ 7 جداول المكتملة:

| # | Table | Purpose | Status |
|---|---|---|---|
| 1 | roles | الأدوار النظام | ✅ COMPLETE |
| 2 | permissions | الأذونات الدقيقة | ✅ COMPLETE |
| 3 | users | بيانات المستخدمين | ✅ COMPLETE |
| 5 | categories | تنظيم الفئات الهرمية | ✅ COMPLETE |
| 6 | brands | الماركات | ✅ COMPLETE |
| 7 | units | وحدات القياس | ✅ COMPLETE |
| 8 | products | الكتالوج المركزي | ✅ COMPLETE |

---

**ملاحظات الكيوضا على هذه المجموعة:**
- جميع الـ 7 جداول تبنى على بعضها
- جدول products يعتمد على categories, brands, units
- جميع الجداول تتبع نفس النمط الـ 18 نقطة
- جميع الجداول في وضع جاهز للـ SQL implementation

يرجى الانتقال للجداول التالية بعد المراجعة:
- 004_user_sessions
- 009_supermarkets
- 012_branches
- 013_market_products
- وغيرها...
