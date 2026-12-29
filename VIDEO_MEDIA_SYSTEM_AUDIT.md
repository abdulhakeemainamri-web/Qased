# تدقيق منظومة الفيديو والصور المصغرة والأغلفة — قاصد

**التاريخ:** 2026-12-29 · الفرع: `arena/662d2c86-qased` · آخر كوميت عند التدقيق: `bbf431a`
**الحالة:** تدقيق فعلي للكود + إصلاحات داخل البنية الحالية — **لم يُشغَّل Flutter/الجهاز** في بيئة العمل (لا SDK). كل إصلاح هنا «غير مُختبَر تشغيليًا».
**التقنية الفعلية:** Flutter + Supabase Storage (دلو `poems-media` خاص، مسارات `{uid}/{مجلد}/{اسم ثابت}`، روابط موقّعة 10 سنوات، `x-upsert` على نفس المفتاح) + drift/SQLite محلي (`poem_media` + `poem_media_meta` خام) + `poems` (SQLite) / Postgres (`poems`, `poem_media` بعد الترحيل). **لا يوجد Firebase في المشروع — ولا يُعاد إدخاله.**

## 1) البنية الحالية — من يفعل ماذا فعليًا

| الطبقة | الملف | الوظيفة |
|---|---|---|
| قراءة بيانات الملف قبل الضغط | `VideoCompressionService.getMediaInfo` → `VideoCompress.getMediaInfo` | width/height/duration/orientation — مصدر الأبعاد قبل النشر |
| حساب محلي نقي (لا Flutter، لا IO) | `lib/core/media/media_dimensions.dart` | `applyRotation` · `effectiveAspectRatio` · `fitWithin` · `isInvalidFrameStats` · `coverPanBounds`/`cropRect` |
| ضغط/قص + إعادة قراءة **بعد** الضغط | `VideoCompressionService.compressVideo` → إعادة `getMediaInfo(outFile)` في `VideoPrePublishScreen._process` | الفيديو المعتمد = الناتج أو الأصل عند التراجع |
| مرشح إحصائي للإطارات | `VideoThumbnailService` (`extractFrames`/`bestFrame`/`_extractValidated` + `_frameStatsIsolate` عبر `compute`) | mean/stddev؛ استبعاد السوداء/المسطحة/البيضاء؛ إعادة بإزاحة ±600ms/±6000ms |
| شاشة تجهيز الفيديو | `video_pre_publish_screen.dart` | معاينة VideoPlayer + `fitWithin` · قص · جودة · غلاف (إطار مرشّح أو صورة مخصصة تُقص بنسبة الفيديو) · نتيجة `VideoEditResult` |
| غلاف مقصوص من صورة المنتقي | `cover_crop_screen.dart` + `cropRect` في media_dimensions | تُحفظ دائمًا بنسبة الفيديو |
| المشغّل بعد النشر | `video_player_widget.dart` (`_displayRatio`، `fitWithin`، `_shell`، `_poster`) | قشرة بنسبة مخزّنة؛ بلا قص؛ بوستر حقيقي قبل التشغيل |
| البطاقة/المعرض | `post_card.dart` (VideoPlayerWidget عبر `poem.hasVideo`) · `post_media_gallery.dart` (`BoxFit.cover` بلاطات صور نمطية) | صور = cover ببلاطات ثابتة؛ فيديو = قشرة نسبة الفيديو |
| محلية أولًا | `poems_local_data_source` (`_applyLocalSingletons`/`_applyVideoThumbnails`/`_imagesByPoem` — local قبل cloud) · `poem_media_meta` (aspect_ratio محلي) | دون اتصال تكتمل البطاقة بالنسبة |
| سحابية | `supabase_row_mappers` (حقول `video_aspect_ratio/width/height` تُكتب دائمًا عند وجودها؛ تُقرأ بعد ترحيل 0008) · `poem_media_meta` سحابيًا عبر `poem_media.remote_url` | التزامن عبر الأجهزة يتطلب 0008 (**غير مطبقة**) |
| الرفع | `StorageUploadService` (Dio، تقدم حقيقي، إلغاء) متزامن + `MediaUploadManager` (طابور SQLite دائم، `drain`، كبح `maxRetries=3`) | مؤكد الفشل قبل «نُشر» (F15/F16) |
| الحذف | `poem_management_service.deletePoem` → `clearUploadedMedia` + `MediaStorageService.deletePoemSubtree` + Purge كائنات Storage بمسار الكائن | F20/F23 |

## 2) خريطة تدفق الفيديو (اختيار ← نشر وعرض)

اختيار من المنتقي (`image_picker`/منتقي فيديو → **نسخة دائمة qased_media**) →
`VideoPrePublishScreen` (getMediaInfo؛ استخراج 6 مرشحي غلاف مُتحققين؛ قص/جودة اختياري؛ معاينة VideoPlayer) →
`VideoCompressionService` (compressVideo؛ إن كان الناتج ≥ الأصل ولا قص → يُرجع الأصل) →
إعادة `getMediaInfo(الملف المعتمد)` → `VideoEditResult` (workingFile/coverPath/aspectRatio/durationMs) →
`create_poem_screen` (نشر متزامن Dio + `attachVideoMediaMeta` + `recordUploaded` للـ poem_media + فشل الغلاف المتزامن → **طابور مؤجل** + `videoThumbnailCleared` عند فشل غلاف البديل) →
دورات العرض: `PoemModel` (aspectRatio محلي من poem_media_meta أولًا) → PostCard → VideoPlayerWidget (قشرة `fitWithin`).

## 3) المشكلات المكتشفة + الأسباب الجذرية + الحالة

| # | المشكلة | السبب الجذري | الحالة |
|---|---|---|---|
| V1 | معاينة قبل النشر تستند إلى أبعاد خام بغض النظر عن الدوران | قديمة (عولجت في b797252: النسبة الفعالة بعد applyRotation) | مصحح — لم يُختبر على الجهاز |
| V2 | الإطار الأول يُعتمد غلافًا بلا تحقق | عولجت في جولات سابقة (مرشح إحصائي mean/stddev + إعادة بإزاحة) | مصحح — غير مُختبَر |
| V3 | غلاف قديم يبقى بعد استبدال الفيديو | attachThumbnailRow insert-only → استبدال كامل + F15 (drain يرفع غلاف الفيديو الجديد) + F19 (علم `videoThumbnailCleared`) | مصحح — غير مُختبَر |
| V4 | قفزة ارتفاع البطاقة عند بدء التشغيل | الحاوية تتشكل من نسبة المشغّل الخام → b797252: المخزنة أولًا؛ eb08c7e: فشل الغلاف يُمسح صراحة؛ poster قبل التشغيل | مصحح — غير مُختبَر |
| V5 | فشل تهيئة مشغّل معاينة التجهيز = سبينر لا نهائي | لا حالة خطأ في `_initPlayer` | **أُصلح هذه الجولة** (`_initError` + إعادة المحاولة) — غير مُختبَر |
| V6 | حذف كائنات التخزين المستبدلة بروابط موقّعة يحذف فيديو المنشور الحي | اسم ثابت `{poemId}_video.mp4` + مقارنة نصية → F23 (مقارنة بمسار الكائن) | مصحح — غير مُختبَر |
| V7 | `poem_media` لا يسجّل الرفع المتزامن → دون اتصال لا يعرض؛ الحذف يترك بقايا | F17/F18/F20 | مصحح — غير مُختبَر |
| V8 | صور المنشور تُرفع من مسار المنتقي المؤقت (تُمحى) | F22 durable-first | مصحح — غير مُختبَر |
| V9 | احتمال حذف فيديو/audioحي عند الاستبدال مقابل موضع حي | نفس F23 | مصحح |
| V10 | `poem_media` لا يُعرض محليًا أولًا دائمًا | عولجت (Documents local-first) من جولات سابقة | مصحح |
| V11 | فيديو مضغوط يعيد أبعادًا مغايرة للمخزّنة | عولجت (outInfo يُعاد قراءته دائمًا قبل بناء الحمولة) | مصحح — غير مُختبَر |
| V12 | عبر الأجهزة: نسب الفيديو لا تصل إلا بعد ترحيل 0008 | عمود `video_aspect_ratio/width/height` ينتظر SQL | **مفتوح — قرار المستخدم** |
| V13 | `PoemModel.videoAspectRatio` مصدر النسبة عبر التغذية/البحث/البروفايل/التفاصيل/التحميلات موحد | PostCard واحد لكل الشاشات (لا منطق مستقل) | متحقق بالقراءة |

## 4) تكراريات/تعارضات معمارية — موثقة (لا حذف وظيفة بلا موافقة)

- `VideoCompressionService.logger` (LoggerService) مقابل `AppLogger` في نفس الملف/البدائل — قيمتان للتوثيق؛ لا توحيد إجباري الآن.
- `VideoMediaInfo.aspectRatio` (خام) مقابل `effectiveAspectRatio` — الأول للعرَض فقط؛ الثاني هو المعتمد للعرض؛ التزم به في أي كود جديد.
- `attachThumbnailRow` — **صفر call sites** في الشاشات؛ محفوظ كوقود بديل؛ لا يُحذف الآن (قرار المستخدم موثق في SYSTEM_TEST_REPORT §4).
- `isInvalidFrameStats` mean<26 يلتقط السوداء فعليًا؛ المشاهد الليلية الصحيحة تلتقطها قاعدة stddev<8 فقط إن كانت مسطحة — لا رفض لمشهد ليلي بمحتوى متباين.

## 5) المخاطر المتبقية

1. **لا SDK في بيئة العمل** — كل الاختبارات تنتظر ويندوز (analyze نجَح سابقًا عدا 4 issues ثم أُزيلت — لا يُدَّعى سلامة build).
2. ترحيلتا **0005 و0008 غير مطبقتين** — عبر-الأجهزة بلا نسب/صور؛ محلية أولًا تغطي جهاز النشر.
3. نافذة إعادة محاولة الغلاف المؤجل عبر الطابور — غلاف مؤقت غائب ثم يعود (موثقة سابقًا §7-د2 في HARDENING).
4. `VideoPlayer` الخام داخل SizedBox في التجهيز — لا يحترم نسبة بنفسه؛ تعتمد النسبة من SizedBox (fitWithin→نسبة🏛️).

## 6) خطة الإصلاح — الأولويات المنفذة/المعلقة

- **A — البيانات والأبعاد:** منفذة (b797252 + تقرير 6).
- **B — الأغلفة:** منفذة (غلاف مرشح + قص بنسبة + durable-first + استبدال ذري + F15/F19).
- **C — المعاينة:** منفذة + حالة خطأ صريحة هذه الجولة (V5).
- **D — الضغط/الرفع:** منفذة F15–F23 (drain يملك الغلاف عند الاسترداد).
- **E — العرض بعد النشر:** موحد عبر PostCard (feed/profile/search/details/downloads).
- **F — الاختبارات على الجهاز:** **لم يُنفَّذ — ينتظر Windows (analyze/test/run --profile + البروتوكول).**

## 7) ترتيب تنفيذ لاحق مقترح

1. `flutter analyze` + `flutter test test/publishing test/data` على Windows.
2. بروتوكول الفيديو على جهاز (المعاينة/الغلاف/النشر/التبديل/الحذف/وضع الطيران) — `MEDIA_SYSTEM_INTEGRATION_TESTS.md`.
3. تطبيق 0005 + 0008 (سؤال للمستخدم — قبلها عبر-الأجهزة غير مكتملة).
4. توحيد مخطط تسمية كائنات drain المؤجل (`media/{type}/{poemId}/…`) — موثق، لم يُنفذ.
