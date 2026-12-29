# مخطط قاعدة بيانات منظومة المتابعة — «قاصد»

> التاريخ: 2026-12-28 · يعتمد على الفحص الفعلي للمهاجرتين 000001/000002 + الكود. لا تعديل قسري للجداول القائمة — التغيير الوحيد للبنية عبر `20261228000007`.

## 1) الجداول المعنية

### 1.1 `users` (PostgreSQL — `20261219000001`)
```
id text PK · username text UNIQUE (nullable — حسابات قديمة) · name · email · avatar · profile_image
user_type text CHECK IN ('poet','reader') · bio · country · poetic_schools text (JSON array)
followers_count int CHECK >= 0 · following_count int CHECK >= 0 · poems_count int CHECK >= 0
is_active bool · is_deleted bool · created_at bigint(ms) · updated_at bigint
```
- **سجل التوثيق (verification)**: لا يوجد عمود verification في أي مخطط — البرومبت افترض «شارة توثيق» بلا مصدر؛ **لم تُخترع** أي قيمة. (فجوة موثقة تحتاج قرار منتج: `is_verified boolean`.)
- `username` صار مُنقولًا عبر كل الطبقات في هذه الجولة (الموديل/المحاكيات) رغم أنه كان موجودًا بالجداول.

### 1.2 `follows` — العمود الفقري للمتابعة
**PostgreSQL:**
```sql
id text PK
follower_id text NOT NULL  -- بلا FK متعمد: الطرفان قد لا يكونان محليين وقت المزامنة
following_id text NOT NULL
created_at bigint NOT NULL   -- epoch ms UTC
sync_status text NOT NULL DEFAULT 'pending' CHECK IN (...)
UNIQUE (follower_id, following_id)            -- موجود مسبقًا
INDEX (follower_id) · INDEX (following_id)    -- موجود مسبقًا
```
**Drift (محلي)**: `Follows` — نفس المعنى: PK `id` نصي + `uniqueKeys {followerId, followingId}` + فهرسا `idx_follows_follower/following`.

**التغيير الجديد (20261228000007)** — خطوة المهاجرة (idempotent + بوابة عملية):
```sql
begin;
delete from public.follows where follower_id = following_id;          -- صفوف ذاتية شاذة فقط
alter table public.follows
  add constraint follows_no_self_follow check (follower_id <> following_id);
create unique index if not exists notifications_follow_pair_unique
  on public.notifications (sender_id, recipient_id)
  where notification_type = 'follow';
create or replace function public.handle_follow_notification() ...
create trigger follows_notify_insert
  after insert on public.follows
  for each row execute function public.handle_follow_notification();
commit;
```
- **لا حذف بيانات مستخدمين**: الحذف الوحيد المصرح به هو صفوف المتابعة الذاتية المستحيلة دلاليًا.
- **التراجع**: مدوّن أعلى المهاجرة (drop trigger + function + index + constraint) — لا يمس صفوف المتابعة المشروعة.

### 1.3 `notifications` (موجودة — يستغلها البرومبت)
```
id text PK · recipient_id text NOT NULL REFERENCES users(id) ON DELETE CASCADE
sender_id text (بلا FK — قد يُنشأ خلف رفض الحذف المتبادل) · notification_type
CHECK IN ('like','comment','follow','message','mention','share','system')
reference_id text · title · body · content · is_read bool · created_at bigint
sync_status text CHECK IN (...)
```
- الإشعار خادمي المصدر عبر المحفّز: `reference_id = follower_id` (النقر → ملف المرسل)، `is_read=false`، `body = «<name> تابعك الآن»` (fallback: «مستخدم قاصد»).
- **عدم التكرار**: الفهرس الفريد الجزئي يمنع إشعارَي follow لنفس الثنائية لكل الأزمان (الثانية المتكررة = لا شيء). الإلغاء ثم إعادة المتابعة لا تكرر إشعارًا (سلوك موثّق لاعيب).

## 2) ما لم يُضف ولماذا
- **`follow_requests`**: الحسابات كلها عامة حاليًا؛ الجدول بلا كاتب = ضوضاء. يُنشأ عند اعتماد «الخاص» (RLS منفصلة + حالات قبول/رفض).
- **`blocks` / `reports`**: نفس المنطق — لا شاشة ولا سياسة؛ الإضافة بلا واجهة = بنية ميتة.
- **`aspect`/وسائط المتابعة**: لا شيء.

## 3) محليّ مقابل سحابي
| الجدول | محلي | سحابي | المزامنة |
|---|---|---|---|
| users | ✔ (كامل) | ✔ | refresh/saveProfile + pull-merge في القوائم/الاكتشاف |
| follows | ✔ | ✔ | طابور (رفع create/delete) + pull-merge عند فتح القوائم |
| notifications | ✔ (قراءة + isRead محلي) | ✔ | سحب عند فتح شاشة الإشعارات — لا طابور رفع للإشعارات (server-authored) |

## 4) قواعد الاتساق
1. لا تحديث لعدّادات من العميل مباشرة أبدًا — العميل لا يملك ولا يكتب `followers_count` في الخادم إلا عبر `bump_counter` (definer) بعد إدراج/حذف فعلي.
2. لا صف متابِع ذاته: CHECK خادمي + `ArgumentError` في المستودع + فحص التطبيق.
3. حذف المستخدم: `users.is_deleted` soft-delete (الموجود) — صفوف follows الخاصة به تبقى (لا تتالي متعمد: العرض يعتمد `is_deleted` لا التتالي).
4. تتبّع التغيير على العدادات: كامل (greatest(0) + قائمة بيضاء الأنواع).
