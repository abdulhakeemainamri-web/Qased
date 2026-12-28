# MEDIA_SYSTEM_ARCHITECTURE.md — المعمارية الهندسية لمنظومة النشر والوسائط

**المرحلة:** 2 (التصميم) · **التاريخ:** 2026-12-27 · **الفرع:** `arena/662d2c86-qased`

---

## 1. مخطط التدفق الشامل (كما هو منفذ فعليًا)

```
إنشاء المحتوى (CreatePoemScreen)
    │
    ├─ 1. اختيار الملف (image_picker / record / video_compress / dialogs)
    │        └─ MediaLimits: امتداد + حجم + توقيع بايتات (لا اسم فقط)
    │
    ├─ 2. نسخة دائمة ← MediaStorageService.importFile()
    │        └─ <documents>/qased_media/{user}/{poem|imports}/{image|video|audio|thumbnail}/
    │           (استبدال لا تراكم عند تعارض الأسماء)
    │
    ├─ 3. حفظ محلي أولاً — PoemModel (sync_status='pending') في poems
    │        └─ poem_media صف لكل مرفق (pending + retryCount=0)
    │
    ├─ 4. رفع أثناء النشر (إن توفرت الشبكة)
    │        ├─ storage.upload() بتقدم بايتي حقيقي (Dio streaming) + CancelToken
    │        ├─ نجاح: remoteUrl ← poems.video_url / audio_url / updatePoem(images[] + ..)
    │        └─ فشل: enqueue في MediaUploadManager (لا فقدان؛ يبقى pending)
    │
    ├─ 5. طابور المزامنة ← sync_queue (payload يتضمن روابط الصور المدموجة)
    │        └─ SyncManager: push عند الاتصال (server endpoints)
    │
    └─ 6. عند الإقلاع/الاتصال: MediaUploadManager.drain()
             ├─ استرداد uploading العالق >5د ← failed
             ├─ claim شرطي (pending|failed) → uploading
             ├─ رفع عبر uploader (Supabase Storage) بمسارات ثابتة + x-upsert
             ├─ نجاح: remoteUrl + uploadStatus='uploaded' + ربط القصيدة (customUpdate + طابور update)
             └─ فشل ×3 ⇒ 'failed' نهائي (retryAll() يدويًا)
```

## 2. نموذج البيانات الموحد للمرفقات (الموجود فعلاً — يؤكد توحيد الأنواع)

`PoemMedia` (SQLite): `id · poemId(FK→poems.id, ON DELETE CASCADE) · localPath · remoteUrl · mediaType · fileSize · duration · thumbnailPath · contentHash · uploadStatus(pending|uploading|uploaded|failed) · retryCount · syncStatus · createdAt/updatedAt`.

**لا يوجد «نوع منشور» صلب** — القصيدة تحمل العنوان/المحتوى دائمًا + مؤشرات وسائط (`images: List<String>` مدمجة عبر `poem_media` عند القراءة)، ونوع `poemType` للبنية الشعرية فقط (عمودي/حر/نثري). كل مرفق = صفًا؛ لا تخزين عشوائي لكل نوع.

## 3. حالات دورة الحياة — التعيين على الواقع

التطبيق لا يملك `enum` Draft/Preparing/... بأسماء الحرفية للطلب، لكن **الحالات موجودة موزعة** عبر 3 أعمدة — موثقة هنا كتعيين رسمي:

| الحالة المنطقية | الموضع الفعلي | الرموز |
|---|---|---|
| Draft (مسودة) | جدول `drafts` عبر `DraftModel` | id=_draftId في شاشة الإنشاء |
| Preparing / Processing | ذاكرة مؤقتة في الشاشة + `MediaLimits` validation + compression | `_isPublishing`, dialogs |
| ReadyToPublish | الملفات دائمة في `qased_media` + المسودة محفوظة | — |
| SavedLocally | `poems` row exists + `sync_status='pending'` | createPoem قبل الرفع |
| PendingUpload | `poem_media.uploadStatus='pending'` | enqueue |
| Uploading | `uploadStatus='uploading'` (claim) + `sync_status='syncing'` | drain |
| PendingSync / Syncing | `poems.sync_status` + `sync_queue` row(operation=update/insert) | attachUrl |
| Published | `sync_status='synced'` + `remoteUrl` مملوء + `uploadStatus='uploaded'` | — |
| Failed (نهائي) | `uploadStatus='failed'` بعد 3 محاولات + `failedMediaIds` غير نهائية النشر | subscriptions |
| Cancelled | لا سجل دائم؛ يُسجَّل صفوف scheduled (cancelForPoem) ويعود لـ pending محليًا | `_handlePublishCancel` |

**التمييز المهم:** نجاح محلي ≠ نجاح سحابي — تُعرض دائمًا «ستُرفع تلقائيًا» لا «تم» عند فشل جزء، ولا تُعلَّم القصيدة `synced` إلا بسلسلة عابرة للشبكة + طابور المزامنة. (ملاحظة P0 السابقة: شارة syncStatus الحقيقية بجانب المنشورات للمالك — معتمدة في الكوميد `e8dee58`.)

## 4. مكوّنات الطبقات (الحالة الحالية)

```
UI: CreatePoemScreen ─→ publish/cancel/draft · ProfileScreen (لوحة استكمال الرفع)
    │
BLL: ServiceLocator (init gating), MediaUploadManager (claims+retry+SHA-256 dedupe+queueSummary),
    │   SyncManager (sync_queue), PoemsRepository.createPoem/updatePoem/attachThumbnailRow,
    │   MediaPlaybackManager (IDs فريدة لكل مشغّل — صوت واحد على الشاشة)
Connectivity: ConnectivityProvider/Service (stream on connectivity)
Local: AppDatabase (drift) → poems / poem_media / drafts / sync_queue
    │   MediaStorageService (durable import)
Remote: Supabase Storage (bucket poems-media, خاص) + Supabase*Remote
    │   (gate: SupabaseNotConfiguredException ⇒ محلية 100%)
```

## 5. قواعد السلامة الحاكمة (منفذة)
1. لا منشور بلا عنوان/محتوى (حراسة `_publishPoem`).
2. لا ملف يُرفع من مسار المنتقي المؤقت — دائمًا دائم أولًا.
3. لا رفع مكرّر: claim شرطي + مسارات كائن ثابتة + `x-upsert`.
4. فشل مرفق لا يُفشّل المنشور — يُرحَّل للطابور ويُعلَن للمستخدم صراحة.
5. إلغاء الرفع لا يفقد المنشور — جدولة كل ما تبقى والاستمرار محليًا.
6. حذف القصيدة يلغي رفع معلّق وسائطها + `ON DELETE CASCADE` للصفوف.
7. روابط موقّعة 10 سنوات (مفاضلة موثقة) — تعارض انتهاء قصيرة المرفوضة لأنها تكسر صفوف الوسائط المحفوظة.

## 6. التنظيم على القرص والخادم
- محليًا: `<documents>/qased_media/{userId|local}/{poemId|imports}/{image|video|audio|thumbnail}/<sanitizedName>`.
- على Supabase: `{uid}/media/{image|video|audio|thumbnail}/{poemId}/{poemId}_img{i}_name`، `{uid}/videos|images|audios/{poemId}/...` (المسارات الفعلية في الكود — متغايرة حسب الاستدعاء التاريخي؛ التوحيد الكامل تحت `{uid}/media/` اختياري وليس شرطًا للسلامة لأن المسار جزء fi المستخدم).
- **لا تداخل بين مستأجرين أبدًا** (uid جزء صريح من كل مسار).

## 6.5 مصغرات الصور (ج3)
`ImageThumbnailService` ( isolate عبر `compute` ): JPEG ≈480px / جودة 75؛ تُولَّد بعد الحفظ المحلي وتُرفع لاحقًا كصفوف `mediaType='thumbnail'` — لا كلفة زمن إنشاء، ولا تلوث لمسارات المعرض (`_imagesByPoem` يختار mediaType='image' فقط).

## 7. الذاكرة والموارد
- لا ثنائي في القاعدة — المسارات فقط.
- Image decode واحدة لكل صورة في البطاقات (+ ImageStream للأبعاد، ثم `CachedNetworkImage` — يفصل مقدار الـcache مرة أخرى)؛ المصغرات تُولَّد الآن (F16، ج3) والخطوة المتبقية هي تمريرها للمعرض بدل الصورة الكاملة (F16-display، F21).
- المشغلات: lazy (الخلاصة) / فورية (التفاصيل)؛ إلغاء كامل في dispose.
- ضغط الفيديو عبر `video_compress` بمسار دائم للأصلي؛ `deleteOrigin: false` (الأصل آمن)؛ التقدم عبر `compressProgress$` (إلغاء الاشتراك في dispose) — FPS مفروض 30 (قيد موثق F23، ينتظر فحص سلوك الإصدار على الجهاز).
- صوت واحد فقط يعمل في أي لحظة عبر `MediaPlaybackManager` (المشغّلات lazy في الخلاصة — تشغيل بطاقة يصمت كل المشغّلين الآخرين).

## 8. مسار التعزيز القادم (موثق، غير منفذ)
1. ترحيل drift حقيقي (build_runner على الجهاز): `poem_media.width/height` (nullable) + مزامنة خادم تعكسها.
2. `contentHash` (SHA-256) عند enqueue + دمج رفع نفس الملف مرتين.
3. ~~توليد thumbnails صور (480px)~~ **(مُنفذ ج3)** — ما تبقى: تمرير المصغرات للمعرض + ربط display.
4. TUS أو حد `attachmentSize` للملفات الضخمة (>500MB) — حالياً الرفض الواضح في `MediaLimits` أفضل من رفع نصف ملف.
5. واجهة «إعادة محاولة الوسائط الفاشلة» للمالك (المسار الخلفي `retryAll()` موجود).
