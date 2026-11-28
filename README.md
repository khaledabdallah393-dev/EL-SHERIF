# الشريف - موقع صيانة الأجهزة المنزلية (نسخة أولية متصلة بـ Supabase)

المشروع عبارة عن موقع HTML/CSS/JS ثابت. بعد إعداد Supabase يستطيع استقبال طلبات صيانة حقيقية، ولوحة إدارة محمية بتسجيل الدخول، ومتابعة الطلب باستخدام رقم الطلب ورقم الهاتف.


## الملفات
- `index.html`: واجهة العملاء + نموذج طلب + تتبع الطلب.
- `admin.html`: لوحة الإدارة، تسجيل دخول، بحث، فلترة، وتحديث حالة الطلب والفني والملاحظات.
- `config.js`: ضع إعدادات Supabase ورقم واتساب/الهاتف هنا.
- `database.sql`: إنشاء جدول الطلبات، صلاحيات RLS، ودالة تتبع آمنة.


## 1) أنشئ مشروع Supabase
1. افتح https://supabase.com وسجّل الدخول/أنشئ مشروعًا.
2. من المشروع، افتح **SQL Editor** ثم **New query**.
3. انسخ محتويات `database.sql` كاملة، ثم اضغط Run.
4. من **Project Settings → API** انسخ `Project URL` و `anon` أو `publishable key`.

## 2) إعداد config.js
افتح `config.js` واستبدل القيم:
```js
window.AL_SHAREEF_CONFIG = {
  SUPABASE_URL: "https://YOUR-PROJECT.supabase.co",
  SUPABASE_ANON_KEY: "YOUR-SUPABASE-ANON-KEY",
  WHATSAPP_NUMBER: "201xxxxxxxxx", // رقم واتساب بصيغة دولية دون +
  PHONE_NUMBER: "01xxxxxxxxx"
};
```
**مهم:** لا تضع `service_role` key في `config.js` أو أي ملف يتم نشره. استخدم anon/publishable key فقط.

## 3) أنشئ حساب الإدارة
1. Supabase → Authentication → Users → Add user.
2. أنشئ بريدًا وكلمة مرور لحساب المسؤول بنفسك.
3. من Authentication عطّل التسجيل العام (Signups).
4. من Authentication → Users انسخ UUID الخاص بحساب المدير.
5. في SQL Editor نفّذ هذا الاستعلام بعد استبدال UUID بالقيمة الحقيقية: `insert into public.admin_users (user_id) values ('PASTE-USER-UUID-HERE');`
6. كرر فقط للحسابات التي تريد منحها صلاحية إدارة الطلبات. الحسابات المسجلة دون إضافة إلى `admin_users` لا تستطيع قراءة أو تعديل الطلبات.

## 4) تجربة الموقع محليًا
- افتح `index.html` مباشرة بعد ضبط `config.js`، أو استخدم VS Code مع إضافة Live Server.
- افتح `admin.html` لتسجيل الدخول إلى لوحة الإدارة.
- إرسال الطلبات وتتبعها يحتاج أن يكون Supabase مضبوطًا وأن نفّذت SQL.

## 5) النشر على GitHub و Vercel
1. ارفع هذه الملفات إلى Repository في GitHub.
2. في Vercel اختر Add New → Project، ثم Import Repository.
3. المشروع Static HTML: لا تحتاج Build Command. اجعل Output Directory هو جذر المشروع (./).
4. بعد النشر، أضف الدومين من Project → Settings → Domains واتبع إعداد DNS الذي يعرضه Vercel.
5. راجع الموقع بعد ربط الدومين، خصوصًا إرسال طلب وتتبعه وتسجيل الدخول للإدارة.

## حالات الطلب
- `new` طلب جديد
- `contacted` تم التواصل
- `inspection` جاري الفحص
- `in_progress` جاري الصيانة
- `completed` تم الانتهاء
- `cancelled` ملغي
- `archived` مؤرشف

## ملاحظات وحدود النسخة الحالية
- لوحة الإدارة لا ترسل بريدًا أو إشعارًا تلقائيًا؛ الطلبات تظهر في لوحة الإدارة. يمكن إضافة إشعار بريد/واتساب لاحقًا عبر خدمة آمنة.
- تتبع الطلب يستخدم رقم الطلب ورقم الهاتف ويرجع بيانات محدودة فقط.
- الواجهة تستخدم مكتبة Supabase JS من CDN وخط Google Fonts؛ يتطلب الاتصال بالإنترنت.
- هذه نسخة بداية قابلة للتطوير. قبل التشغيل التجاري، اختبر إعدادات RLS وتأكد من عدم وجود مستخدم Auth غير مصرح به؛ كل مستخدم مسجل حاليًا يملك صلاحية إدارة الطلبات.
