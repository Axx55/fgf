# خطة تطوير نظام مسارات - مراحل الأهداف ✅

> **آخر تحديث:** 2026-06-11 — جميع المراحل من 1 إلى 7 تم تطبيقها بنجاح على Supabase

---

## ✅ تم الإنجاز — جميع المراحل مكتملة

### المرحلة 0: تهيئة البيئة والإتصال ✅
- [x] 0.1 الاتصال بـ Supabase عبر MCP ✅
- [x] 0.2 مراجعة هيكلة المشروع الحالي
- [x] 0.3 إنشاء وإجراء 7 ملفات migration

### المرحلة 1: نظام المدير (Admin) ✅
- [x] جدول `admins` (phone_number PK, password_hash مشفرة)
- [x] دوال: `create_admin`, `update_admin`, `get_admin_by_phone`, `verify_admin_login`
- [x] حساب افتراضي: `0500000000` / `admin123`

### المرحلة 2: أنواع العملاء والعملاء ✅
- [x] جدول `client_types` (ولي أمر، طالب/ة، موظف/ة)
- [x] جدول `clients` (phone_number PK, client_type_id FK, بدون Supabase Auth)
- [x] دوال: `register_client`, `update_client`, `get_client_by_phone`, `verify_client_login`
- [x] اختبار: إنشاء 3 عملاء + تعديل + تسجيل دخول

### المرحلة 3: المناطق والأحياء والمدارس ✅
- [x] جدول `cities` + CRUD دوال
- [x] جدول `districts` + CRUD دوال
- [x] جدول `schools` + CRUD دوال
- [x] اختبار إدخال مدن

### المرحلة 4: جدول تقديم الطلبات ✅
- [x] جدول `requests` (جميع الحقول الأساسية مع subscription_type إجباري)
- [x] دوال: `submit_request`, `approve_request`, `reject_request`, `get_requests_by_status`, `get_client_requests`
- [x] اختبار إنشاء طلب + موافقة

### المرحلة 5: نظام السداد (Payment System) ✅
- [x] جدول `banks` مع `image_url`
- [x] جدول `payment_transactions` (unpaid → under_review → approved/rejected)
- [x] دوال الدفع: `submit_payment`, `approve_payment`, `reject_payment`, `get_client_payments`, `get_pending_reviews`
- [x] دالة الموافقة تنشئ اشتراك + حساب تاريخ التفعيل والانتهاء
- [x] جدول `subscriptions` مع دالة `get_subscription_remaining`
- [x] اختبار إنشاء بنك

### المرحلة 6: الباصات والسائقين ✅
- [x] جدول `buses` (plate_number, model, capacity)
- [x] جدول `drivers` (phone_number PK, password_hash)
- [x] دوال: `create_driver`, `verify_driver_login`, `update_driver`, `create_bus`, `get_buses`

### المرحلة 7: المسارات (Routes) ✅
- [x] جدول `routes` + `route_subscriptions` (ربط المسارات بالاشتراكات)
- [x] دوال: `create_route`, `add_subscription_to_route`, `get_route_details`, `get_driver_routes`
- [x] `get_route_details` تجلب معلومات المشتركين بدون مبلغ الاشتراك

### المرحلة 8: اختبار متكامل ✅
- [x] 8.1 تسجيل دخول المدير
- [x] 8.2 إنشاء عملاء + تعديل
- [x] 8.3 تقديم طلب
- [x] 8.4 الموافقة على الطلب + تحديد المبلغ
- [x] 8.5 إنشاء بنك
- [x] 8.6 جميع السيناريوهات اجتازت الاختبار

---

## الجداول المنشأة (14 جدول)

| # | الجدول | الغرض |
|---|--------|-------|
| 1 | `admins` | مديري النظام |
| 2 | `client_types` | أنواع العملاء (ولي أمر، طالب، موظف) |
| 3 | `clients` | العملاء (رقم الهاتف PK) |
| 4 | `cities` | المدن |
| 5 | `districts` | الأحياء (مرتبطة بالمدن) |
| 6 | `schools` | المدارس |
| 7 | `requests` | طلبات الاشتراك |
| 8 | `banks` | البنوك (مع رابط الصورة) |
| 9 | `payment_transactions` | معاملات الدفع |
| 10 | `subscriptions` | الاشتراكات (مع تاريخ التفعيل والانتهاء) |
| 11 | `buses` | الباصات |
| 12 | `drivers` | السائقين (رقم الهاتف PK) |
| 13 | `routes` | المسارات |
| 14 | `route_subscriptions` | ربط المسارات بالاشتراكات |

---

## حسابات الاختبار

| النوع | رقم الهاتف | كلمة السر |
|-------|-----------|-----------|
| مدير النظام | 0500000000 | admin123 |
| ولي أمر | 0512345678 | pass123 |
| طالبة | 0523456789 | pass123 |
| موظف | 0534567890 | pass123 |

---

## ملاحظات فنية
- 🔐 تشفير كلمة السر: `pgcrypto` + `crypt()` / `gen_salt('bf')`
- 📱 المفتاح الأساسي: رقم الهاتف (بدون UUID)
- 🖼 الصور: Supabase Storage (تخزين الرابط فقط)
- ⚡️ الموافقة على الدفع → تنشئ اشتراك + حساب تلقائي لتاريخ الانتهاء
- ❌ بدون Supabase Auth — توثيق مخصص بالكامل
