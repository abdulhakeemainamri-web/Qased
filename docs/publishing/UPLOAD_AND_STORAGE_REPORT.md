# UPLOAD_AND_STORAGE_REPORT.md — الرفع والتخزين (مرحلة 4)

**التاريخ:** 2026-12-27 · **المنفذ:** `StorageUploadService` + `MediaUploadManager` + `MediaLimits`

## 1. مسار رفع واحد (يُنفذ فعليًا في `_publishPoem`)
1. نسخة دائمة (f04): الملف قبل أي إرسال — `MediaStorageService.importFile`.
2. كائن ثابت `{uid}/{folder}/{sanitized}` + `x-upsert: true` ⇒ إعادة المحاولة تستبدل نفسه (لا نسخ).
3. `Dio` streaming مع `onSendProgress(sent,total)` ⇒ نسبة 0→1 حقيقية — لا 0/1 وهمية.
4. `CancelToken` من الواجهة ⇒ `StorageUploadCancelledException` ≠ فشل معاد.
5. بعد الرفع: `updatePoem` بالروابط + `sync_queue` بـ payload محدّث (الصور مدموجة من `poem_media`).

## 2. رفع منشور متعدد الوسائط (السياسة المنفذة)
- كل مرفق مستقل الحالة: صور ضمن حلقة، اضرب-ثم-أقرأ (counter) — فشل واحد لا يُسقط الكل.
- فشل ⇒ `enqueue()` مع `fileSize` و`duration`؛ تُعرض للمستخدم رسالة واحدة باسم أنواع الفشل.
- استثناء الإلغاء: القيام بنفس الجدولة لكل ملف لم تُرفَع صورته لاحقًا (uploadedImageIndexes).
- لا يعتمد على ترتيب نجاح؛ عند دمج صور المزامنة تُرتَّب بـ `OrderingTerm.asc(createdAt)` كما في `_attachUrlToPoem`.

## 3. Resumable؟ الجواب الصادق
**لا يوجد رفع قابل للاستئناف (tus) في هذا التنفيذ.** انقطاع أثناء POST يعيد الملف كاملًا عبر الطابور (بمسارات ثابتة). لا يُدَّعى الاستئناف. البديل العملي: الملفات الكبيرة مقيدة بـ`MediaLimits` (500MB) والحذف مبكر عند الإلغاء، وidempotent paths تمنع التكرار.

## 3.1 بصمات المحتوى (SHA-256) — `contentHash` (2026-12-27)
`enqueue` تحسب الآن SHA-256 تدفقي (`sha256.bind` + `File.openRead`) بثبات ذاكرة مهما ضخم الملف:
- تُخزَّن في `poem_media.contentHash` (عمود + فهرس موجودان schemaً).
- إن وُجد صف `uploaded` بنفس البصمة لنفس القصيدة ⇒ يُتخطى الإدخال (لا رفع مكرر لنفس الملف).
- `crypto ^3.0.7` أصبح اعتمادية مباشرة (كان transitive — لا تنزيل جديد؛ lock حُدّث).

## 3.2 «استكمال الرفع» للمالك (F24 — منفذ)
`MediaUploadManager.queueSummary()` تعيد `{pending, uploading, failed}` بحالات الطابور؛ وبطاقة
`_PendingMediaRetryCard` في الملف الشخصي للمالك (`profile_screen.dart`) تظهر عند وجود أي منها مع
زر «إعادة المحاولة» يستدعي `retryAll()`. البصمة/العدادات تخص جهاز المالك (single-tenant device) — ليست قراءة لبيانات الآخرين.

## 4. استرداد ما بعد الإغلاق القسري
- `drain()` يسترد `uploadStatus='uploading'` و`updatedAt` أقدم من 5 دقائق ⇒ `failed` (لا يبقى عالقًا أبدًا).
- `retryCount < 3` يعيد للصف؛ عند الاستنفاد ⇒ `failed` نهائي مع `MediaUploadManager.retryAll()` يدوي.
- على أي إغلاق أثناء «حفظ محلي»: القصيدة موجودة بـ`sync_status='pending'` ⇒ تُزامن عند الإقلاع عبر `SyncManager` — الرفع الفعلي للوسائط عبر `mediaUploadManager.drain()` الموجود في `ServiceLocator.init()` + `startAutoSync` دوريًا + عند عودة الاتصال.

## 4.1 تطبيق الهجرتين — الخطوات الدقيقة (لا تُنفذ من بيئة التدقيق: لا CLI ولا اعتمادات هنا)
الترتيب مفروض (ب-الإكمال قبل تفعيل Supabase في التطبيق):
```
1) supabase.com ← مشروعك ← SQL Editor ← الصق ونفّذ: supabase/migrations/20261219000004_storage_policies.sql
2) ثم SQL Editor ← نفّذ: supabase/migrations/20261219000005_poem_images.sql
   (أو عبر CLI: supabase link --project-ref <project-ref> && supabase db push)
3) تحقق بعد التطبيق:
   - Storage ← Buckets: `poems-media` موجود بحالة private
   - SELECT column_name FROM information_schema.columns WHERE table_name='poems' AND column_name='images';
     ← صف واحد (text, DEFAULT '[]')
   - SELECT policyname FROM pg_policies WHERE schemaname='storage' AND tablename='objects';
     ← poems_media_select / poems_media_insert_own / poems_media_update_own / poems_media_delete_own
4) اختبار حي على الجهاز بعد flutter run: رفع صورة كمرفق — يجب أن ينجح؛ ومحاولة عميل معدّل باسم
   `{uid-آخر}/media/image/...` ⇒ يجب أن تُرفض (WITH CHECK).
```
**بدون هذه الخطوة**: كل رفع يُرفض بدلو Supabase (التطبيق يبقى محليًا 100%؛ الرفع يرمي خطأً واضحًا ويُرحّل للطابور — لا تلف للبيانات، لكن لا نشر سحابيًا).

## 5. الأمان (حيث يقف التحقق اليوم)
| القطب | الآن | المتبقي |
|---|---|---|
| النوع/الحجم/الاسم | `MediaLimits` + `sanitizeObjectName` | — |
| توقيع المحتوى | magic bytes (صور/video ftyp) | — |
| التخويل على الدلو | بوابة: لا جلسة ⇒ `StateError`؛ لا رفع | سياسات الدلو (`0004_storage_policies.sql`) — **غير مطبّقة بعد** |
| RLS على الجداول | `0005_poem_images.sql` — **غير مطبّقة بعد** | تطبيق الهجرتين ثم اختبار دلو على خادم فعلي |
| ملكية الكائن | `{uid}/...` إلزامي + `_uid` من الجلسة | سياسات INSERT/SELECT/DELETE على `poems-media` التي تمنع `uid≠auth.uid()` |
| الروابط | موقّعة 10 سنوات (مفاضلة موثقة) | بدائل أقصر مع جهة عرض (proxy) — قرار |

## 6. الحذف
- حذف القصيدة: `poem_media` ← CASCADE من `poems.id`؛ `poem_management_service` يلغي الرفع المعلّق (`cancelForPoem`).
- حذف الكائن السحابي عند استبدال/حذف وسائط: `deleteObjects`/`deleteByUrl` — best-effort (لا يرمي) — مُستخدم عند استبدال وسائط المنشور.

## 7. فحوصات مطلوبة على الجهاز (لا تُنفذ هنا)
1. رفع صورة 15MB على شبكة بطيئة (راقب التقدم: لا قفز 0→1).
2. إيقاف الشبكة أثناء رفع فيديو 100MB ثم عودتها (يجب ألا يُكرر كائنين؛ يجب ألا يفسد الصف).
3. إغلاق التطبيق فجأة أثناء «رفع الفيديو» → إعادة فتح (pending/failed منطقي؛ لا ملف يتيم في `qased_media` يفشل بأثر).
4. إلغاء الرفع من الواجهة ثم ملاحظة النتيجة المحلية (القصيدة تبقى + ملاحظة «ستُرفع لاحقًا»).
5. حذف قصيدة بمرفق معلّق (لا يبقى رفع مستقبلي للملف المحذوف).
