# VIDEO_MEDIA_PIPELINE_AUDIT — من الاختيار إلى أول إطار

**التاريخ:** 2026-12-26 · الفرع `arena/662d2c86-qased` · **لم تُشغّل المعالجة على أي جهاز بعد.**

## 1) مسار رفع الفيديو (كما هو الآن — بعد جولة الإصلاح)
اختيار (`VideoSelectionService` — image_picker؛ mp4/mov؛ حد أقصى `MediaLimits.videoMaxSeconds`)
→ نسخة دائمة (`MediaStorageService.importFile(kind: 'video')` — لا مسارات منتقي مؤقت)
→ محرر ما قبل النشر (`VideoPrePublishScreen`):
   - معاينة `VideoPlayerController.file` (loop)
   - `getMediaInfo` (VideoCompress) — width/height/**orientation**/duration/filesize
   - نسبة فعالة `effectiveAspectRatio` (90/270 يقلب الأبعاد) — RC-10 السابق
   - قص اختياري (start/duration) عبر `VideoCompress.compressVideo(startTime:, duration:)`
   - ضغط حسب الجودة (Low/Medium/Highest + frameRate 30 ثابت موثق F23)
   - اختيار الغلاف: إطارات عند 10/30/50/70/90% أو صورة مخصصة؛ تراجع لـ`generateThumbnail`
→ النشر (`create_poem_screen`):
   - نسخة دائمة فعلية + `attachVideoMediaMeta` محلي (poem_media_meta — ratio/width/height/duration/size)
   - رفع `videos/{poemId}/{poemId}_video.{ext}` عبر `StorageUploadService` (Supabase Storage)
   - المصغر: رفع `media/thumbnail/{poemId}/{poemId}_thumb_{epochMs}.jpg` (اسم زمني — لا كاش عالق RC-6 القديم)
   - `attachThumbnailRow` (صف poem_media type=thumbnail مرفوع)
   - **جديد:** تحديث نهائي للقصيدة يحمل `videoUrl + videoThumbnail + videoAspectRatio + videoWidth + videoHeight + videoDurationMs` — يُدفع عبر `toSyncJson`/`poemToRow/poemUpdateFields` للخادم (ترحيل 0008)
   - فشل الفيديو ⇒ الطابور (`media_upload_manager`) ⇒ عند اكتمال الرفع:
     `_attachUrlToPoem('video')` يلمس القصيدة ويحقن حمولة sync بالأبعاد من `poem_media_meta` (جديد)
     `_attachUrlToPoem('thumbnail')` يلمس القصيدة ويحقن `video_thumbnail` (جديد — كان `return` مبكرًا)
→ العرض (`watchFeed`/قراءة محلية) ← دمج محلي: `_applyVideoThumbnails` (محلي) + `_applyVideoMediaMeta` (محلي) ← إن غاب محليًا، النموذج يحمل ما جاء من الخادم (جديد)

## 2) الاستخراج والتدوير والاتجاه
- `VideoMediaInfo.aspectRatio` = width/height الخام — **يُعرض فقط في المحرر كمعلومة**
- `VideoMediaInfo.effectiveAspectRatio` = يقلب عند orientation % 180 == 90 — **هذا هو المتاح للحفظ والعرض**
- `poemToRow` يدفع `video_aspect_ratio` الفعالة كما اختارها المستخدم — المشغّل يعرض نسبة صحيحة حتى قبل أول إطار
- لا يفكّك إلا mp4/mov — avi/mkv مرفوضة في `MediaLimits.validateVideo`
- Rotation 90/270/غير ذلك: يُعالج رياضيًا؛ **لم يُتحقق ميدانيًا** (انظر قسم التحقق)

## 3) الصور المصغرة
- الإنشاء: من المحرر (الإطار المختار) — عند التراجع/الغياب: `generateThumbnail` — **يأخذ العينة عند ~15% من المدة (clamped 0.5s–3s) بدل الإطار الصفري** (RC-5 — أُصلح)
- الرفع: دائمًا بناتج الزمنية `thumb_{epochMs}.jpg` — لا اسم ثابت يعيد استخدام كاش قديم
- الربط: صف `poem_media(thumbnail)` (محلي) + **عمود الخادم `video_thumbnail`** (جديد) — السفر بين الأجهزة مضمون
- التحميل: `CachedNetworkImage` — `fit: contain` — لا قص
- الحذف/الاستبدال: صفوف جديدة بالاستبدال، القديمة آمنة؛ لا حذف ملف قبل نجاح الجديد (الرفع زمني)
- **غير مفحوص ميدانيًا:** سياسة تنظيف ذاكرة التخزين المؤقت للكاش المتراكم (النظام يدير)

## 4) نقاط التحقق (على جهاز المشروع — لم تُنفذ هنا)
| البند | المتوقع | الحالة |
|---|---|---|
| فيديو 9:16 مع orientation=90 | يظهر عموديًا بنسبة ~0.5625 | غير مُنفذ |
| فيديو 1:1 | يظهر مربعًا | غير مُنفذ |
| فيديو 16:9 | يظهر أفقيًا | غير مُنفذ |
| فيديو يبدأ بإطار أسود | المصغر غير سوداء | غير مُنفذ |
| رفع دون شبكة ثم عودة | الفيديو + المصغر تصل الخادم عبر الطابور | غير مُنفذ |
| قص الفيديو + الحفظ | النسبة = أبعاد الناتج بعد القص | غير مُنفذ |

## 5) القيود المعروفة (بصراحة)
- ترحيل الخادم `20261228000008` **غير مطبّقة** — التسلسل آمن (select يتخطى المفاتيح الغائبة) لكن: لا شيء من RC-3 يعمل سحابيًا حتى التطبيق على Supabase.
- **لم يُفحص** مسار `video_pre_publish_screen` على منصة حقيقية (video_player plugin) — الكود مكتوب وموثوق مبنيًا على إصدار الحزمة فقط.
- `frameRate: 30` ثابت موثق F23 — لم تُقارن الجودة/الحجم فعليًا.
- fullscreen لا يغيّر الاتجاه (sensor) — توجه أفقي/عمودي تتحكم به المنصة؛ لا إقحام.
