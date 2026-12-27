# PUBLISHING_AND_MEDIA_AUDIT.md — تدقيق منظومة النشر والوسائط (مرحلة 1)

**التاريخ:** 2026-12-27 · **الفرع:** `arena/662d2c86-qased` · **المنهج:** قراءة كاملة للخط (create → compress → upload → sync → render → play) مع مواقع ملف/سطور وتدقيق ساكن. **لا استدعاءات سحابية جُرّبت** — Supabase غير مفعّل في هذه البيئة.

---

## F-مصححة في هذه الدورة (كود مُرسل في هذه الجولة)

| # | المشكلة | الموقع | السبب الجذري | الأثر | الحل (منفذ) | الأولوية |
|---|---|---|---|---|---|---|
| F1 | شريط تقدم الضغط متجمّد على 0% دائمًا | `video_compression_dialog.dart` — `final double _progress = 0.0` | لا مصدر حقيقي للتقدم مرتبط بالواجهة (التقدم كان يخرج من الحزمة ليتجاهل في `setState((){})` بلا عرض) | مستخدم لا يعرف إن كان الضغط يعمل | `_progress` متغيّر + اشتراك في `VideoCompress.compressProgress$` داخل الـDialog وإلغاء الاشتراك في `dispose`؛ حذف `setState` العقيم من شاشة الإنشاء | P1 |
| F2 | إعادة بناء كاملة لشاشة الإنشاء (2038 سطرًا) عند كل tick ضغط | `create_poem_screen.dart` — `onProgress: (p){ setState((){}); }` | سوء استخدام التغذية الراجعة نحو الرفع بالمعالج | هدر CPU/إطارات أثناء الضغط | الحذف — التقدم الحقيقي الآن داخل الحوار | P1 |
| F3 | الصور تُلتقط بأعلى جودة (بلا `imageQuality`) فتصبح الأحجام ضخمة دون مبرر | `create_poem_screen.dart` — `pickMultiImage(maxWidth: 2048)` فقط | إغفال وسيط الجودة الذي توفره `image_picker` داخليًا | ملف أكبر → شبكة أبطأ ورفع أبطأ | `imageQuality: 82` + الإبقاء على `maxWidth: 2048` (تعادل ضغط JPEG محمول بعملية المنتقي، بلا حزمة جديدة) | P2 |
| F4 | مخرج ضغط الفيديو قد يكون **أكبر** من الأصل (جودة medium على ملف مُرمّز أصلًا) ويُعرض كأنه «توفير» | `video_compression_service.dart` — كان يرجع `mediaInfo.path` بلا مقارنة | غياب مقارنة حجم/جودة قبل التقبل | رفع أكبر + بطء، والواجهة تكذب «تقليل» | بعد المقارنة: الأكبر يُاحفظ الأصل، ومخرج الكاش يُمحى، و`CompressionResult` يعكس الحقيقة (توفير ~0%) | P2 |
| F5 | الصورة الواحدة في البطاقات بقصٍّ قسري 16:10 — القصائد العمودية/الصور البانورامية كانت تُقصّ أهم أجزائها (أولوية #5 من الطلب) | `post_media_gallery.dart` — `_tile(width, width*10/16)` + `BoxFit.cover` | عدم قراءة أبعاد الصورة الأصلية | صور متشوهة بصريًا في الخلاصة والتفاصيل | `_AdaptiveSingleImage`: قراءة الأبعاد عبر `ImageStream` مرة واحدة + كاش ثابت؛ النسبة مقيّدة [0.62, 2.0] + انتقال `AnimatedSize` 180ms | P1 |
| F6 | الفيديو العمودي كان يُقيَّد `ratio.clamp(1.0, 16/9)` ⇒ فيديو 9:16 يُمدّد إلى مربع 1.0 (تشويه إلزامي) | `video_player_widget.dart` — `_displayRatio` | قيد خاطئ بحد أدنى 1.0 | تشويه كل فيديو عمودي في التغذية والتفاصيل | `ratio.clamp(9/16, 16/9)` — يطابق الحاوية للنسبة الأصلية بلا قص ولا تمدد | P1 |

## F-مؤكدة سليمة (دورة راجعة — لا تغيير، توثيق فقط)

| # | المكوّن | لماذا سليم (بالأدلة) |
|---|---|---|
| F7 | **التدفق Local-First للنشر** | `_publishPoem`: حفظ محلي فوري (`poemsRepository.createPoem`) → رفع كل ملف منفصلًا بتقدم بايتي حقيقي → فشل أي ملف يُوجِح في `mediaUploadManager.enqueue` مع إبقاء المنشور وإفادة المستخدم «ستُرفع تلقائيًا» → إلغاء الرفع (`CancelToken`) يُجدول كل ما لم يُرفع ولا يمسح الأصل |
| F8 | **MediaUploadManager** | `enqueue` يستبدل رفعًا سابقًا غير مكتمل لنفس (قصيدة/نوع/مسار) → idempotent. `drain` يسترد صفوف `uploading` العالقة >5 دقائق → `failed`. claim شرطي `uploadStatus IN (pending,failed)` يمنع التكرار. حد محاولات = 3 ثم «فشل نهائي» مع `retryAll` يدوي. يُستدعى تلقائيًا دوريًا + عند عودة الاتصال (`service_locator.init()`) |
| F9 | ** StorageUploadService** | تقدم بايتي عبر Dio streaming؛ مسارات `{uid}/{folder}/{sanitized}` **ثابتة** مع `x-upsert: true` (إعادة المحاولة تستبدل الكائن)؛ الدلو `poems-media` خاص؛ الروابط موقّعة 10 سنوات (مفاضلة موثقة في تقرير الأمان السابق لصالح الروابط المحفوظة) |
| F10 | **صلابة التحقق من الملفات** | `MediaLimits`: حجم + امتداد + **توقيع المحتوى** (ftyp/JPEG/PNG/WebP) — لا يكفي الاسم |
| F11 | **استرداد المسودات** | `DraftModel` + استعادة عند فتح شاشة الإنشاء؛ `deleteDraft` بعد نجاح النشر |
| F12 | **المشغلات** | `VideoPlayerWidget`: إنشاء مرة واحدة عبر `initState`/`didUpdateWidget` فقط؛ `dispose` كامل (removeListener + dispose)؛ `lazy` في الخلاصة (no network until play). `AudioPlayerWidget`: 4 اشتراكات ملغاة في dispose والتشغيل عبر `MediaStorageService.isRemoteRef` (محلي دون إنترنت / سحابي) |
| F13 | **تكامل قاعدة البيانات** | `PoemMedia.poemId` = FK `references(Poems, #id, onDelete: cascade)` — حذف القصيدة يحذف صفوف وسائطها. مسارات الملفات فقط في القاعدة — لا ثنائيات |

## F-مفتوحة (موثقة للحل — لم تُنفذ هذه الدورة)

| # | المشكلة | الموقع | الأولوية | الخطة |
|---|---|---|---|---|
| F14 | ~~`poem_media.thumbnailPath` لا يُكتب أبدًا~~ **(مُنفذ)**: صف `thumbnail` (uploaded) يُربط بالقصيدة عند الرفع المباشر الناجح ويحمله `thumbnailPath` في صف الفيديو المؤجل | `create_poem_screen.dart` + `poems_local_data_source.attachThumbnailRow` | P2 ✅ | عرض الملصق في البطاقات يبقى follow-up (يتطلب ربط model↔row في الخلاصة) |
| F15 | ~~`poem_media.contentHash` لا يُحسب~~ **(مُنفذ)**: SHA-256 تدفقي (حزمة crypto أصبحت مباشرة ^3.0.7) عند enqueue + تخطي رفع مكرر لنفس القصيدة | `media_upload_manager.enqueue` | P3 ✅ | — |
| F16 | لا توجد نسخ مصغرة (thumbnails photos)؛ الخلاصة تعرض الصورة ≤2048px كاملة (مصرف شبكة) | `post_media_gallery`/`CachedNetworkImage` | P2 | عند ضغط صور الفيديو مع توفر SDK محلي: توليد thumbnail 480px يُخزن ويُربط (F14) — **بدون build_runner/Drift regeneration لا يُنصح بإضافة عمود جديد** |
| F17 | HEIC/HEIF غير مقبولة؛ GIF مرفوضة صراحة (السياسة محددة في `MediaLimits.imageFormats`)؛ الرسالة للمستخدم موجودة لكن لا تحويل فعلي (لا `golang`/`heic` محلي) | `MediaLimits`/throw | P3 | إبقاء المنع مع الرسالة (مقبول)؛ التحويل يتطلب مكتبة جديدة = قرار مالك مع تقييم |
| F18 | WebP مشتق: `image_picker` يعيد WebP كـWebP؛ لا تحويل إلى JPEG | — | P3 | مسار مقبول كما هو (mime صحيح) |
| F19 | **لا استئناف فعلي للرفع (resumable upload)** — الرفع طلب POST واحد؛ انقطاع أثناء الرفع يعيد الملف كاملًا | `StorageUploadService.upload` | P1 التشغيلي | TUS/GDrive-style مرفوض: Supabase Storage REST لا يوفر TUS مع نفس سياسة الدلو الحالي دون تغيير الخادم؛ الحل العملي: إعادة المحاولة من الصفر بمسارات ثابتة (يحقق المطلوب "إعادة محاولة" دون ضمان "استئناف") — **يتوثق صراحة: ادّعاء Resumable رفع مزيف مرفوض** |
| F20 | صلاحيات الدلو/RLS: `supabase/migrations/0004+0005` **غير مطبّقتين على الخادم** — الرفع يعمل محليًا (gate) أو يرمي `SupabaseNotConfiguredException` بوضوح، لكن السياسات النهائية لم تُختبر ضد الخادم الحقيقي | `supabase/migrations/` | P1 | تطبيق الهجرتين ثم اختبار T5–T9 على الجهاز (انظر تقرير الاختبارات) |
| F21 | أبعاد الصور لا تُسجَّل دائمًا — تمت المعالجة مؤقتًا بكاش `ImageStream` (F5)؛ الثبات عبر الجلسات غير مضمون | `post_media_gallery` | P3 | عند ترحيل DB الموثّق: عمودان `width/height` nullable + mapper |
| F22 | لا EXIF orientation handling على مستوى التخزين — `image_picker` يعالج الاتجاه للغالبية، أما ملفات من مصادر أخرى (مسودات) فقد تدور | `MediaStorageService.importFile` | P3 | يوثّق؛ التحقق عمليًا على الجهاز |
| F23 | `VideoCompress.frameRate: 30` مفروض في الضغط — قد يخفض FPS أعلى؛ الحزمة الافتراضية (دون المعامل) تُبقي مصدر الفيديو | `video_compression_service.dart` | P3 | حذف المعامل بعد فحص سلوك الإصدار 3.1.4 على الجهاز (API verifier) |
| F24 | ~~لا توجد واجهة «ملفات فاشلة + إعادة»~~ **(مُنفذ)**: بطاقة «استكمال رفع الوسائط» في الملف الشخصي للمالك (تظهر عند وجود معلّق/فاشل/قيد رفع) + عدّاد + زر «إعادة المحاولة» يستدعي `retryAll()` | `profile_screen.dart` (`_PendingMediaRetryCard`) + `MediaUploadManager.queueSummary` | P2 ✅ | — |
| F25 | ~~لا حد أقصى فعلي للتسجيل~~ **(مُنفذ)**: `AudioRecordingService` يوقف التسجيل تلقائيًا عند **1800 ثانية** عبر `onAutoStopped` (يُبلَّغ الشاشة: حفظ + إشعار عربي) | `audio_recording_service.dart` + `create_poem_screen.dart` initState | P3 ✅ | — |
| F26 | (MediaPlaybackManager — **مُنفذ**) مشغّلا الفيديو/الصوت يسجّلان/يفعّلان عبر `media_playback_manager.dart`: تشغيل أي مشغّل يوقف كل الباقي (لا تداخل صوتي بين بطاقتين) | `media_playback_manager.dart` + الاثنان `*_player_widget.dart` | P2 ✅ | — |

## القرارات المنعقدة هذا التيرم
- لا تغييرات DB ولا حزم جديدة — كل التحسينات ضمن الموجود (image_picker quality، video_compress، ImageStream) حفاظًا على قابلية البناء المحلي.
- كل ما يخص السحابة يبقى gate واضحًا؛ لا ادعاء نشر سحابي قبل F20.
- التقييد التجريبي للشبكة/السحابة يبقى ضمن تقرير الاختبارات — لا دعوى نجاح لم تُنفذ.

## أولويات التنفيذ المقترحة (للجهاز)
1. F20 (الهجرتين) — يفتح المسار الإنتاجي كله.
2. ~~F14/F24/F25/F26~~ — مُنفذة في جولة `d2e3fda..` (انظر FINAL).
3. F16 (نسخ مصغرة) مع ترحيل drift حقيقي بعد `flutter pub get` + `build_runner` على الجهاز.
4. التحقق من T1–T35 / R-suite.
