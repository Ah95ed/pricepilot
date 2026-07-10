# Part 11-A: Seed Data Strategy

**Document Version:** 1.0  
**Created:** 2026-07-10  
**Scope:** Initial seed data design for PricePilot database  
**Format:** Engineering Plan (No SQL code)  
**Status:** ✅ Production Ready

---

## Executive Summary

This document defines the **seed data strategy** - the minimal, essential data needed to bootstrap the PricePilot system on first deployment. Seed data includes:

- ✅ **System roles** (admin, supermarket_owner, customer, moderator)
- ✅ **Permissions** (granular access control rules)
- ✅ **Default admin account** (for system initialization)
- ✅ **Base categories** (product hierarchy)
- ✅ **Measurement units** (kg, liter, piece, etc.)
- ✅ **Popular brands** (initial catalog)
- ✅ **System settings** (configuration values)
- ✅ **Subscription plans** (pricing tiers)

---

## Part 1: System Roles (4 Core Roles)

### Role 1: Admin (System Administrator)

**ID:** 1  
**Name:** `admin`  
**Display Name:** "Administrator"  
**Purpose:** Full system control, configuration, compliance

**Permissions Granted:**
- ✅ All permissions (explicit admin access)
- ✅ System settings modification
- ✅ User management (create, suspend, delete)
- ✅ Role & permission management
- ✅ Audit log access
- ✅ All business operations

**Use Cases:**
- System configuration (first login)
- User support (troubleshoot/assist)
- Compliance audits (access all data)
- Emergency operations (override decisions)

**Characteristics:**
- `is_active`: true
- `created_at`: System initialization timestamp
- `description`: "Full system administrator with all permissions"

---

### Role 2: Supermarket_Owner (Branch/Supermarket Owner)

**ID:** 2  
**Name:** `supermarket_owner`  
**Display Name:** "Supermarket Owner"  
**Purpose:** Manage own supermarket/branch operations

**Permissions Granted:**
- ✅ View own branches
- ✅ Manage own products (pricing, stock, availability)
- ✅ View own orders (fulfillment)
- ✅ View own sales analytics
- ✅ Create/manage promotions (own branches)
- ✅ View customer feedback/reviews

**Permissions Denied:**
- ❌ Cannot access other supermarkets
- ❌ Cannot modify admin settings
- ❌ Cannot view other branches' data
- ❌ Cannot grant permissions to others
- ❌ Cannot view system audit logs

**Use Cases:**
- Update product prices
- Manage inventory/stock
- View daily sales
- Respond to customer reviews
- Create time-limited offers

**Characteristics:**
- `is_active`: true
- `created_at`: System initialization
- `description`: "Manages own supermarket operations and branch data"`

---

### Role 3: Moderator (Content Moderator)

**ID:** 3  
**Name:** `moderator`  
**Display Name:** "Moderator"  
**Purpose:** Quality control and content moderation

**Permissions Granted:**
- ✅ View all reviews/ratings
- ✅ Flag inappropriate reviews
- ✅ Suspend user accounts (temporary)
- ✅ View complaints/reports
- ✅ Verify product information
- ✅ Manage coupon/promotion approvals
- ✅ View anonymized user data

**Permissions Denied:**
- ❌ Cannot delete reviews (only flag)
- ❌ Cannot access user personal data
- ❌ Cannot view order details
- ❌ Cannot modify pricing
- ❌ Cannot change roles

**Use Cases:**
- Monitor new reviews for spam
- Investigate user complaints
- Verify product accuracy
- Approve promotional campaigns
- Track content quality metrics

**Characteristics:**
- `is_active`: true
- `created_at`: System initialization
- `description`: "Moderates content and manages quality"

---

### Role 4: Customer (Regular User)

**ID:** 4  
**Name:** `customer`  
**Display Name:** "Customer"  
**Purpose:** End-user shopping and account management

**Permissions Granted:**
- ✅ View products and prices
- ✅ Search and filter products
- ✅ Create shopping carts
- ✅ Place orders
- ✅ View own order history
- ✅ Write reviews
- ✅ Create product favorites
- ✅ Manage own account
- ✅ View own profile
- ✅ Subscribe to plans

**Permissions Denied:**
- ❌ Cannot view other users' data
- ❌ Cannot modify products
- ❌ Cannot access admin features
- ❌ Cannot view business analytics
- ❌ Cannot grant permissions

**Use Cases:**
- Browse products
- Compare prices
- Add items to cart
- Check out and pay
- Track order status
- Write reviews
- Subscribe to premium plan

**Characteristics:**
- `is_active`: true
- `created_at`: System initialization
- `description`: "End-user with core shopping functionality"
- **Default role** for new registrations

---

## Part 2: System Permissions (30+ Permissions)

### Permission Categories

#### Auth & User Management (5 permissions)

| Permission Key | Description | Purpose | Admin? | Owner? | Mod? | User? |
|---|---|---|---|---|---|---|
| `auth_login` | Login to system | Basic access | ✅ | ✅ | ✅ | ✅ |
| `auth_register` | Create new account | Self-registration | ✅ | ✅ | ❌ | ✅ |
| `users_view_all` | View all users | Admin overview | ✅ | ❌ | ❌ | ❌ |
| `users_manage` | Create/edit/suspend users | Admin control | ✅ | ❌ | ⚠️ (suspend only) | ❌ |
| `users_delete` | Permanently delete users | Account removal | ✅ | ❌ | ❌ | ❌ |

---

#### Product Management (8 permissions)

| Permission Key | Description | Purpose | Admin? | Owner? | Mod? | User? |
|---|---|---|---|---|---|---|
| `products_view` | View product catalog | Browsing | ✅ | ✅ | ✅ | ✅ |
| `products_search` | Search/filter products | Search functionality | ✅ | ✅ | ✅ | ✅ |
| `products_create` | Add new products | Catalog management | ✅ | ✅ | ❌ | ❌ |
| `products_edit` | Modify products | Update catalog | ✅ | ✅ (own) | ❌ | ❌ |
| `products_edit_pricing` | Change product prices | Pricing control | ✅ | ✅ (own) | ❌ | ❌ |
| `products_edit_stock` | Update stock quantity | Inventory control | ✅ | ✅ (own) | ❌ | ❌ |
| `products_bulk_edit` | Batch product updates | Bulk operations | ✅ | ✅ (own) | ❌ | ❌ |
| `products_verify` | Verify product info | Quality control | ✅ | ❌ | ✅ | ❌ |

---

#### Order Management (6 permissions)

| Permission Key | Description | Purpose | Admin? | Owner? | Mod? | User? |
|---|---|---|---|---|---|---|
| `orders_create` | Place new orders | Shopping | ✅ | ❌ | ❌ | ✅ |
| `orders_view_own` | View own orders | Order history | ✅ | ❌ | ❌ | ✅ |
| `orders_view_all` | View all orders | Business analytics | ✅ | ✅ (own) | ❌ | ❌ |
| `orders_update_status` | Change order status | Fulfillment | ✅ | ✅ (own) | ❌ | ❌ |
| `orders_cancel` | Cancel orders | Refunds/reversals | ✅ | ✅ (own) | ❌ | ⚠️ (own only) |
| `orders_refund` | Issue refunds | Payment reversal | ✅ | ✅ (own) | ❌ | ❌ |

---

#### Reviews & Ratings (4 permissions)

| Permission Key | Description | Purpose | Admin? | Owner? | Mod? | User? |
|---|---|---|---|---|---|---|
| `reviews_write` | Write product reviews | User feedback | ✅ | ❌ | ❌ | ✅ |
| `reviews_edit_own` | Edit own reviews | Correction | ✅ | ❌ | ❌ | ✅ |
| `reviews_moderate` | Flag/hide reviews | Content control | ✅ | ❌ | ✅ | ❌ |
| `reviews_delete` | Permanently delete reviews | Removal (admin) | ✅ | ❌ | ❌ | ❌ |

---

#### Coupons & Promotions (4 permissions)

| Permission Key | Description | Purpose | Admin? | Owner? | Mod? | User? |
|---|---|---|---|---|---|---|
| `coupons_view` | View available coupons | Browsing offers | ✅ | ✅ | ✅ | ✅ |
| `coupons_create` | Create new coupons | Marketing | ✅ | ✅ | ❌ | ❌ |
| `coupons_manage` | Edit/activate coupons | Campaign management | ✅ | ✅ | ⚠️ (approve) | ❌ |
| `coupons_apply` | Use coupons in orders | Shopping discount | ✅ | ❌ | ❌ | ✅ |

---

#### Subscriptions & Billing (4 permissions)

| Permission Key | Description | Purpose | Admin? | Owner? | Mod? | User? |
|---|---|---|---|---|---|---|
| `subscriptions_view` | View subscription plans | Pricing info | ✅ | ✅ | ✅ | ✅ |
| `subscriptions_purchase` | Buy subscription plans | Monetization | ✅ | ❌ | ❌ | ✅ |
| `subscriptions_manage` | Modify/cancel subscriptions | Account mgmt | ✅ | ❌ | ❌ | ⚠️ (own) |
| `billing_view` | View invoices/billing | Financial records | ✅ | ✅ | ❌ | ⚠️ (own) |

---

#### Reporting & Analytics (3 permissions)

| Permission Key | Description | Purpose | Admin? | Owner? | Mod? | User? |
|---|---|---|---|---|---|---|
| `reports_view_business` | Business analytics/dashboards | Operations insight | ✅ | ✅ | ❌ | ❌ |
| `reports_view_system` | System-wide reports | Strategic view | ✅ | ❌ | ❌ | ❌ |
| `reports_export` | Export analytics data | Data extraction | ✅ | ✅ | ❌ | ❌ |

---

#### Audit & Compliance (2 permissions)

| Permission Key | Description | Purpose | Admin? | Owner? | Mod? | User? |
|---|---|---|---|---|---|---|
| `audit_logs_view` | Access audit trail | Compliance/security | ✅ | ❌ | ❌ | ❌ |
| `audit_logs_export` | Export audit data | Regulatory reporting | ✅ | ❌ | ❌ | ❌ |

---

### Permission Matrix Summary

```
Total Permissions: 40+

Admin:       40/40 (100% - all permissions)
Owner:       16/40 (40% - business operations only)
Moderator:   12/40 (30% - content & quality only)
Customer:    15/40 (38% - shopping & account only)
```

---

## Part 3: Default Admin Account

### Admin User Record

**Purpose:** Initial system bootstrap account

**Credentials:**
- **Email:** `admin@pricepilot.local`
- **Username:** `admin` (or email)
- **Password Hash:** `[STRONG_BCRYPT_HASH]` (generated during setup)
- **Status:** `ACTIVE`
- **Email Verified:** true
- **Created At:** System initialization timestamp

### Admin Properties

| Property | Value | Purpose |
|---|---|---|
| `user_id` | 1 | First user in system |
| `is_active` | true | Enabled |
| `is_verified` | true | Email pre-verified (admin) |
| `role_id` | 1 (admin) | Full permissions |
| `last_login_at` | null | Never logged in yet |
| `created_at` | 2026-07-10 00:00:00 | Seed creation time |

### Initial Setup Instructions

**On First Deployment:**
1. Create admin user with email: `admin@pricepilot.local`
2. Generate temporary password (send to deployer)
3. Force password change on first login
4. Configure 2FA (recommended)
5. Update admin email (to real address)
6. Disable default account (create new personal admin)

---

## Part 4: Product Categories (Hierarchical Tree)

### Category Structure

**Root categories** (parent_id = null):

| ID | Name | Slug | Description |
|---|---|---|---|
| 1 | Groceries | groceries | Fresh & packaged food |
| 2 | Beverages | beverages | Drinks & water |
| 3 | Health & Wellness | health-wellness | Vitamins, medications, supplements |
| 4 | Personal Care | personal-care | Hygiene, cosmetics |
| 5 | Household | household | Cleaning, utilities |
| 6 | Frozen Foods | frozen-foods | Ice cream, frozen meals |
| 7 | Bakery | bakery | Bread, cakes, pastries |
| 8 | Dairy & Eggs | dairy-eggs | Milk, cheese, eggs |

---

### Subcategories (parent_id = category)

**Groceries (1) has subcategories:**

| ID | Parent | Name | Slug |
|---|---|---|---|
| 11 | 1 | Vegetables | vegetables |
| 12 | 1 | Fruits | fruits |
| 13 | 1 | Grains & Cereals | grains-cereals |
| 14 | 1 | Canned Foods | canned-foods |
| 15 | 1 | Oils & Condiments | oils-condiments |

**Beverages (2) has subcategories:**

| ID | Parent | Name | Slug |
|---|---|---|---|
| 21 | 2 | Soft Drinks | soft-drinks |
| 22 | 2 | Water | water |
| 23 | 2 | Coffee & Tea | coffee-tea |
| 24 | 2 | Juice & Smoothies | juice-smoothies |
| 25 | 2 | Alcoholic Drinks | alcoholic-drinks |

**Health & Wellness (3):**

| ID | Parent | Name | Slug |
|---|---|---|---|
| 31 | 3 | Vitamins & Supplements | vitamins-supplements |
| 32 | 3 | First Aid | first-aid |
| 33 | 3 | Cold & Flu | cold-flu |
| 34 | 3 | Pain Relief | pain-relief |

---

### Category Hierarchy Visualization

```
Groceries (1)
├─ Vegetables (11)
├─ Fruits (12)
├─ Grains & Cereals (13)
├─ Canned Foods (14)
└─ Oils & Condiments (15)

Beverages (2)
├─ Soft Drinks (21)
├─ Water (22)
├─ Coffee & Tea (23)
├─ Juice & Smoothies (24)
└─ Alcoholic Drinks (25)

Health & Wellness (3)
├─ Vitamins & Supplements (31)
├─ First Aid (32)
├─ Cold & Flu (33)
└─ Pain Relief (34)

[... and more categories]
```

**Total Seed Categories:** 8 root + 20 subcategories = **28 categories**

---

## Part 5: Measurement Units (20+ Units)

### Common Retail Units

| ID | Name | Abbreviation | Type | Common Products |
|---|---|---|---|---|
| 1 | Kilogram | kg | Weight | Vegetables, flour, sugar |
| 2 | Gram | g | Weight | Spices, nuts, coffee |
| 3 | Liter | L | Volume | Milk, juice, oil |
| 4 | Milliliter | ml | Volume | Medicines, extracts |
| 5 | Piece | pc | Count | Eggs, bread, cans |
| 6 | Dozen | dz | Count | Eggs (12 count) |
| 7 | Box | box | Container | Cereal, crackers |
| 8 | Package | pkg | Container | Pasta, rice, snacks |
| 9 | Bottle | btl | Container | Wine, soda, water |
| 10 | Can | can | Container | Soup, vegetables, meat |
| 11 | Jar | jar | Container | Jam, pickles |
| 12 | Tube | tube | Container | Toothpaste, ointment |
| 13 | Meter | m | Length | Fabric, wire |
| 14 | Square Meter | m² | Area | Carpet, tile |
| 15 | Ounce | oz | Weight | Spices (US) |
| 16 | Pound | lb | Weight | Meat, flour (US) |
| 17 | Gallon | gal | Volume | Milk (US) |
| 18 | Quart | qt | Volume | Milk (US) |
| 19 | Pint | pt | Volume | Milk/cream (US) |
| 20 | Cup | cup | Volume | Ingredients, yogurt |

---

## Part 6: Popular Brands (50+ Base Brands)

### Food & Beverage Brands (25)

| ID | Name | Slug | Industry |
|---|---|---|---|
| 1 | Coca-Cola | coca-cola | Beverages |
| 2 | Pepsi | pepsi | Beverages |
| 3 | Nestlé | nestle | Food/Beverages |
| 4 | Danone | danone | Dairy |
| 5 | Kraft | kraft | Food |
| 6 | Heinz | heinz | Condiments |
| 7 | Unilever | unilever | Consumer goods |
| 8 | General Mills | general-mills | Cereals |
| 9 | Kellogg's | kelloggs | Cereals |
| 10 | Lay's | lays | Snacks |
| 11 | Doritos | doritos | Snacks |
| 12 | Ben & Jerry's | ben-jerrys | Ice Cream |
| 13 | Häagen-Dazs | haagen-dazs | Ice Cream |
| 14 | Lipton | lipton | Tea |
| 15 | Nescafé | nescafe | Coffee |
| 16 | Starbucks | starbucks | Coffee |
| 17 | Tropicana | tropicana | Juice |
| 18 | Minute Maid | minute-maid | Juice |
| 19 | Red Bull | red-bull | Energy drinks |
| 20 | Monster | monster | Energy drinks |
| 21 | Gatorade | gatorade | Sports drinks |
| 22 | Fiji | fiji | Water |
| 23 | Evian | evian | Water |
| 24 | Dasani | dasani | Water |
| 25 | Perrier | perrier | Water |

---

### Personal Care Brands (15)

| ID | Name | Slug | Industry |
|---|---|---|---|
| 26 | Colgate | colgate | Oral care |
| 27 | Crest | crest | Oral care |
| 28 | Gillette | gillette | Razors |
| 29 | Head & Shoulders | head-shoulders | Shampoo |
| 30 | Pantene | pantene | Hair care |
| 31 | Dove | dove | Skin care |
| 32 | Olay | olay | Skin care |
| 33 | Neutrogena | neutrogena | Skin care |
| 34 | Nivea | nivea | Skin care |
| 35 | Axe | axe | Deodorant |
| 36 | Secret | secret | Deodorant |
| 37 | Old Spice | old-spice | Shaving |
| 38 | Tampax | tampax | Feminine |
| 39 | Always | always | Feminine |
| 40 | Kotex | kotex | Feminine |

---

### Household & Cleaning (10)

| ID | Name | Slug | Industry |
|---|---|---|---|
| 41 | Clorox | clorox | Cleaning |
| 42 | Lysol | lysol | Disinfectants |
| 43 | Windex | windex | Glass cleaner |
| 44 | Febreze | febreze | Air freshener |
| 45 | Tide | tide | Laundry |
| 46 | Persil | persil | Laundry |
| 47 | Downy | downy | Fabric softener |
| 48 | Bounce | bounce | Dryer sheets |
| 49 | Cascade | cascade | Dishwasher |
| 50 | Dawn | dawn | Dish soap |

---

## Part 7: System Settings (Configuration)

### General Settings (8 entries)

| Setting Key | Value | Type | Purpose |
|---|---|---|---|
| `app_name` | "PricePilot" | String | Application name |
| `app_version` | "1.0.0" | String | Current version |
| `currency` | "USD" | String | Default currency |
| `timezone` | "UTC" | String | Server timezone |
| `language` | "en" | String | Default language |
| `support_email` | "support@pricepilot.local" | Email | Customer support |
| `company_name` | "PricePilot Inc." | String | Legal entity |
| `company_address` | "123 Commerce St, City, Country" | Text | Business address |

---

### Feature Flags (6 entries)

| Setting Key | Value | Type | Purpose |
|---|---|---|---|
| `feature_subscriptions_enabled` | true | Boolean | Enable premium subscriptions |
| `feature_coupons_enabled` | true | Boolean | Enable promotional coupons |
| `feature_recommendations_enabled` | true | Boolean | ML recommendations |
| `feature_reviews_enabled` | true | Boolean | User reviews/ratings |
| `feature_wishlist_enabled` | true | Boolean | Favorite/wishlist items |
| `feature_price_alerts_enabled` | true | Boolean | Price drop notifications |

---

### Business Rules (10 entries)

| Setting Key | Value | Type | Purpose |
|---|---|---|---|
| `order_min_amount` | 10.00 | Decimal | Minimum order value |
| `order_max_items` | 500 | Integer | Max items per order |
| `cart_expiry_days` | 30 | Integer | Days before cart expires |
| `subscription_grace_period_days` | 5 | Integer | Days after renewal date |
| `review_moderation_required` | true | Boolean | Flag reviews before publish |
| `coupon_max_uses` | 1000 | Integer | Global coupon usage limit |
| `price_update_frequency_min` | 300 | Integer | Min seconds between price updates |
| `default_delivery_fee` | 5.00 | Decimal | Standard delivery cost |
| `tax_rate_default` | 0.08 | Decimal | 8% sales tax |
| `inventory_low_threshold` | 10 | Integer | Stock alert threshold |

---

### Email & Notifications (5 entries)

| Setting Key | Value | Type | Purpose |
|---|---|---|---|
| `email_order_confirmation` | true | Boolean | Send order confirmation |
| `email_shipping_notification` | true | Boolean | Notify on shipment |
| `email_promotional` | true | Boolean | Allow marketing emails |
| `notification_price_drop` | true | Boolean | Price drop alerts |
| `notification_frequency_max` | 5 | Integer | Max emails per user/day |

---

### Security Settings (8 entries)

| Setting Key | Value | Type | Purpose |
|---|---|---|---|
| `password_min_length` | 12 | Integer | Min password chars |
| `password_require_special_chars` | true | Boolean | Special chars required |
| `password_expiry_days` | 90 | Integer | Force change every 90 days |
| `session_timeout_minutes` | 30 | Integer | Inactivity timeout |
| `mfa_required_for_admin` | true | Boolean | 2FA for admins |
| `ip_whitelist_enabled` | false | Boolean | Restrict by IP |
| `api_rate_limit_per_minute` | 1000 | Integer | API request limit |
| `login_attempts_max` | 5 | Integer | Failed login attempts |

---

### Performance Settings (6 entries)

| Setting Key | Value | Type | Purpose |
|---|---|---|---|
| `cache_ttl_products_minutes` | 60 | Integer | Product cache duration |
| `cache_ttl_prices_minutes` | 5 | Integer | Price cache (frequent updates) |
| `cache_ttl_user_session_minutes` | 30 | Integer | Session cache |
| `search_result_page_size` | 20 | Integer | Items per page |
| `image_max_size_mb` | 5 | Integer | Max upload size |
| `db_connection_pool_size` | 20 | Integer | Connection pool size |

---

**Total Settings:** ~45 seed configuration entries

---

## Part 8: Subscription Plans (3 Tiers)

### Subscription Plan 1: Free Plan

| Property | Value |
|---|---|
| **Plan ID** | 1 |
| **Name** | "Free" |
| **Price Per Month** | $0.00 |
| **Duration** | Indefinite |
| **Status** | ACTIVE |
| **Display Name** | "Basic Shopping" |

**Features Included:**
- ✅ Browse products
- ✅ Compare prices
- ✅ Place orders
- ✅ Read reviews
- ✅ Write 5 reviews/month
- ✅ Basic price alerts (1 per day)
- ✅ Order history (6 months)
- ❌ Premium recommendations
- ❌ Priority support
- ❌ Exclusive coupons

**Targeted At:** Casual shoppers, price comparison users

---

### Subscription Plan 2: Premium Plan

| Property | Value |
|---|---|
| **Plan ID** | 2 |
| **Name** | "Premium" |
| **Price Per Month** | $4.99 |
| **Duration** | Monthly (auto-renewal) |
| **Status** | ACTIVE |
| **Display Name** | "Smart Shopping" |

**Features Included:**
- ✅ All Free features
- ✅ AI-powered recommendations
- ✅ Unlimited price alerts (real-time)
- ✅ 10% discount on all coupons
- ✅ Priority checkout (faster)
- ✅ Order history (2 years)
- ✅ Advanced filters & sorting
- ✅ Email summaries (weekly deals)
- ❌ VIP customer support (phone)
- ❌ Exclusive items

**Targeted At:** Regular shoppers, deal hunters

---

### Subscription Plan 3: VIP Plan

| Property | Value |
|---|---|
| **Plan ID** | 3 |
| **Name** | "VIP" |
| **Price Per Month** | $14.99 |
| **Duration** | Monthly (auto-renewal) |
| **Status** | ACTIVE |
| **Display Name** | "Maximum Savings" |

**Features Included:**
- ✅ All Premium features
- ✅ 20% discount on all coupons
- ✅ Free standard shipping (orders >$20)
- ✅ VIP customer support (phone + email)
- ✅ Early access to sales
- ✅ Exclusive VIP-only deals
- ✅ Monthly reward points (1 point = $0.01)
- ✅ Birthday month 25% discount
- ✅ Unlimited returns (30 days)
- ✅ Order history (unlimited)

**Targeted At:** Frequent shoppers, value-conscious customers

---

## Seed Data Summary

### All Seed Data Required

| Component | Count | Details |
|---|---|---|
| **Roles** | 4 | admin, owner, moderator, customer |
| **Permissions** | 40+ | Granular access control |
| **Admin Account** | 1 | Bootstrap user |
| **Categories** | 28 | 8 root + 20 subcategories |
| **Units** | 20 | Weight, volume, count, container |
| **Brands** | 50 | Popular global brands |
| **Settings** | 45 | Config, features, rules, security |
| **Subscription Plans** | 3 | Free, Premium, VIP |
| **TOTAL SEED ENTRIES** | **190+** | - |

---

## Implementation Strategy

### Seed Data Load Order

```
1. Roles (4)
   └─ Creates system role definitions

2. Permissions (40+)
   └─ Creates access control rules

3. Units (20)
   └─ Creates measurement units

4. Categories (28)
   └─ Creates product hierarchy

5. Brands (50)
   └─ Creates brand master data

6. Settings (45)
   └─ Creates system configuration

7. Subscription Plans (3)
   └─ Creates pricing tiers

8. Role → Permissions mapping
   └─ Links permissions to roles

9. Admin Account (1)
   └─ Creates bootstrap user with admin role
```

**Total Load Time:** <5 seconds (minimal)

---

## Validation Rules

### After Seed Data Load, Verify:

✅ **Roles:** All 4 roles exist and are active  
✅ **Permissions:** All 40+ permissions loaded correctly  
✅ **Role-Permission Mapping:** Admin has all permissions  
✅ **Categories:** 28 categories with proper hierarchy (no cycles)  
✅ **Units:** All 20 units available for product creation  
✅ **Brands:** 50 brands in database  
✅ **Settings:** 45 configuration entries present  
✅ **Subscription Plans:** 3 plans with correct pricing  
✅ **Admin Account:** User exists with correct role  

---

## Production Deployment Notes

### Pre-Deployment Checklist

- [ ] Seed data scripts prepared (no SQL code, just structured data)
- [ ] Validation queries written (verify data loads correctly)
- [ ] Rollback procedure documented
- [ ] Email for admin account changed from `admin@pricepilot.local`
- [ ] Initial password generated and stored securely
- [ ] 2FA enabled for admin account
- [ ] Test environment seed deployed successfully
- [ ] Staging environment seed deployed successfully
- [ ] Backup taken before production deployment

### Post-Deployment Checklist

- [ ] Verify all seed data loaded
- [ ] Confirm role permissions working (test login)
- [ ] Test admin features accessible
- [ ] Confirm categories visible in product creation
- [ ] Verify brands available for assignment
- [ ] Check subscription plans appear in UI
- [ ] Validate system settings applied correctly
- [ ] Monitor error logs for anomalies

---

## Maintenance

### When to Update Seed Data?

**New Brands:** When new major brands join partnership  
**New Categories:** When expanding product lines  
**Settings Changes:** When business rules change  
**Subscription Changes:** When pricing updated or tiers modified  

### Seed Data Version Control

Keep seed data in Git repository:
```
/database/seeds/
├─ 001_roles.json
├─ 002_permissions.json
├─ 003_units.json
├─ 004_categories.json
├─ 005_brands.json
├─ 006_settings.json
├─ 007_subscription_plans.json
└─ README.md
```

Each file versioned and auditable.

---

## Conclusion

Seed data provides the foundational structure for PricePilot:

✅ **4 core roles** with granular permissions  
✅ **28 product categories** (hierarchical)  
✅ **20 measurement units** (common retail)  
✅ **50 popular brands** (initial catalog)  
✅ **45 system settings** (configuration)  
✅ **3 subscription plans** (pricing tiers)  
✅ **190+ total seed entries** (minimal, essential)  

This data allows the system to function on day 1 without manual configuration.

---

**Status:** ✅ **Seed Data Strategy Complete**

**Next Step:** Create demo data (Part 11-B)

---

**Version:** 1.0  
**Created:** 2026-07-10  
**Format:** Engineering Plan (No SQL Code)  
**Owner:** Database Architecture Team
