# supabase — تعليمات التطبيق والترتيب

> هذه الملفات **صيغت عبر مراجعات متعددة لكن لم تُطبَّق على خادم حقيقي من بيئة التدقيق** (لا CLI ولا بيانات اتصال هنا).
> التطبيق وتحققك الفعلي جزء إلزامي من إطلاق الميزات السحابية.

## ترتيب التطبيق (مفروض — لا تعكسه)

| # | الملف | لماذا بهذا الترتيب |
|---|---|---|
| 0001 | `20261219000001_initial_schema.sql` | الجداول (poems, users, interactions…) — أساس كل شيء |
| 0002 | `20261219000002_rls_policies.sql` | RLS الجداول — تُعرّف على جداول 0001 |
| 0003 | `20261219000003_bump_counter.sql` | دوال العدادات (يعتمد على poems من 0001) |
| 0004 | `20261219000004_storage_policies.sql` | دلو `poems-media` الخاص + سياسات جديدة تشير إلى جداول موجودة (`poems` في شرط SELECT) — **يجب بعد 0001** |
| 0005 | `20261219000005_poem_images.sql` | عمود `images` في `poems` — يعمي على RLS الموجودة فلا يكسرها |
| 0006 | `20261227000006_poetic_replies.sql` | رباط «المجاراة ← الأساس» خادميًا + RLS + trigger إشعار «مجاراة جديدة» (server-authored، النوع `system`) — **يعتمد على `poems` و`notifications` من 0001؛ يجب بعد 0002** |

## خطوات التنفيذ (يدويًا عبر SQL Editor أو CLI)

```
Dashboard ← مشروعك ← SQL Editor ← الصق محتوى كل ملف بالترتيب المنفذ أعلاه، نفّذ واحدًا واحدًا:
  1. 20261219000001_initial_schema.sql
  2. 20261219000002_rls_policies.sql
  3. 20261219000003_bump_counter.sql
  4. 20261219000004_storage_policies.sql
  5. 20261219000005_poem_images.sql
  6. 20261227000006_poetic_replies.sql
أو عبر CLI (من جذر المشروع):  supabase link --project-ref <ref> && supabase db push
```

## 0006 — «المجاراة الشعرية» (اختياري لكن موصى به)

تُنشئ جدول `poetic_replies` خادميًا (poem_id → PK) يُستخدم لاحقًا لمزامنة الرباط بين الأجهزة،
وتضيف trigger يُنشئ إشعار `system` «مجاراة جديدة» لصاحب القصيدة الأساس — يُحلّ محل
القيد الحالي: الإشعارات server-authored ولا مسار عميل-لعميل لها.

التحقق بعد التطبيق:

```sql
-- الجدول موجود مع FK + RLS
SELECT conname FROM pg_constraint WHERE conrelid = 'public.poetic_replies'::regclass;
SELECT policyname FROM pg_policies WHERE schemaname='public' AND tablename='poetic_replies';
-- متوقع 4 سياسات: select / insert_own / update_own / delete_own

-- الـtrigger ووظيفته موجودان
SELECT tgname FROM pg_trigger WHERE tgname = 'poetic_replies_notify';
```

ملاحظات مراجعة بيد المالك (لا تُطبَّق تلقائيًا):
- في `20261219000002_rls_policies.sql` سياسة `notifications_all_own` تقارن `text = uuid`؛
  صياغة 0006 تستخدم `auth.uid()::text` صراحةً. يُستحسن مراجعة 0002 وتطبيق نفس الصبّ
  (`auth.uid()::text = recipient_id`) عند أول تعديل له — خارج نطاق هذه الهجرة.
- trigger الإشعار لا يُطلق إن كان صاحب الأصل هو كاتب المجاراة (لا إشعار لذاته) — مقصود.
- رجوع 0006 آمن: `DROP TRIGGER poetic_replies_notify ON poetic_replies;` ثم
  `DROP FUNCTION notify_poetic_reply();` ثم `DROP TABLE poetic_replies;` — لا يمس poems/notifications.


## التحقق بعد التطبيق (إلزامي قبل تفعيل Supabase في التطبيق)

```sql
-- 1) الدلو موجود وخاص
SELECT id, public FROM storage.buckets WHERE id = 'poems-media';
-- متوقع: public = false

-- 2) عمود images موجود بقيمة افتراضية
SELECT column_name, column_default, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'poems' AND column_name = 'images';
-- متوقع: images | '[]'::text | NO

-- 3) سياسات التخزين الأربعة موجودة
SELECT policyname, cmd
FROM pg_policies
WHERE schemaname = 'storage' AND tablename = 'objects' AND policyname LIKE 'poems_media_%'
ORDER BY policyname;
-- متوقع 4 صفوف: select/insert/update/delete — poems_media_insert_own / select / update_own / delete_own
```

اختبار سالب: رفع عميلٍ معدّل باسم `{uid-آخر}/media/image/x.jpg` يجب أن يُرفض (WITH CHECK).
اختبار موجب: رفع أول منشور بصور من التطبيق بعد `flutter run` يجب أن ينجح.

## أخطاء شائعة
- **عمود images مفقود (42703) بعد تفعيل التطبيق قبل 0005**: مزامنة الإنشاء تسقط للطابور وقد تتعطل حتى التطبيق؛ طبّق 0005 ثم أعد المحاولة (`sync_queue` يُعاد تلقائيًا).
- **بدون 0004**: كل رفع يُرفض على الدلو (42501) — التطبيق يبقى محليًا فقط.
- لا تحذف بيانات الجداول أبدًا؛ كل ترحيل additive/safe (لا DROP).

## الرجوع (Rollback) — فقط بترتيب معكوس وبشكل موثّق
```sql
DROP POLICY IF EXISTS poems_media_delete_own ON storage.objects;
DROP POLICY IF EXISTS poems_media_update_own ON storage.objects;
DROP POLICY IF EXISTS poems_media_insert_own ON storage.objects;
DROP POLICY IF EXISTS poems_media_select ON storage.objects;
DELETE FROM storage.buckets WHERE id = 'poems-media';  -- فقط بعد إفراغ/ترحيل المحتوى
ALTER TABLE poems DROP COLUMN IF EXISTS images;         -- سيمحو روابط الصور المحفوظة بالخادم!
```
الرجوع عن 0005 يمسح روابط صور منشورة — **لا تنفذه إلا بخطة تصدير (JSON dump) أولًا**.
