# HOME_FEED_VIDEO — التدقيق الهندسي للأسباب الجذرية

**الفرع:** `arena/662d2c86-qased` (2026-12-26) · **النطاق:** الصفحة الرئيسية، بطاقات المنشورات، الفيديو، المصغرات، التفاعلات، Pagination.
**المنهج:** قراءة فعلية للكود على الفرع بعد الدمج (afe4e44/1d2073c) — لا افتراضات؛ كل سبب مربوط بملف وسطر.

> ملاحظة: توجد طبقة سابقة غير ذات علاقة (إصلاحات بناء + تنزيل + تقرير سابق `docs/media/`) — هذا التدقيق يخص **Home Feed حصرًا**.

---

## 1. الخلاصة التنفيذية (الأسباب الجذرية مرتبة بالخطورة)

| # | السبب الجذري | أين | الأثر |
|---|---|---|---|
| RC-1 | **Stream يُنشأ داخل `build()`**: `_poemsRepo.watchFeed(limit: 20)` يُستدعى في كل بناء → كل `setState` يُلغي الاشتراك ويعيد إنشاء التيار (waiting → إعادة تركيب الشجرة) | `home_screen.dart` `_buildEnhancedHomeTabWithStream` | **الوميض + فشل تشغيل الفيديو في Home** (البطاقة تُفكّك ويُستدعى dispose في منتصف التهيئة) |
| RC-2 | **لا احتفاظ بآخر بيانات أثناء `ConnectionState.waiting`** — `SliverFillRemaining(_buildLoadingState())` يستبدل القائمة كاملة | نفس الموضع | تختفي كل المنشورات ثم تعود — **الوميض المرئي** |
| RC-3 | **لا يوجد AR مخزّن** (لا للفيديو ولا للمصغر) — `_displayRatio` يرجع 16/9 حتى `initialize()`، ثم يقفز للنسبة الحقيقية | `post_card.dart`، `video_player_widget.dart`، نموذج `PoemModel` | قفزة أبعاد البطاقة (Layout Shift)، تشوه/قص، «فيديو لا يظهر بنسبته» |
| RC-4 | **`context.watch<AuthProvider>()` داخل رأس البطاقة** — أي إشعار من مزود المصادقة يعيد بناء كل البطاقات الظاهرة | `post_card.dart` `_buildHeader` | إعادة بناء جماعية بلا داعٍ |
| RC-5 | **تفاعلات بلا Selector**: `Consumer<InteractionsProvider>` لصف الأزرار يبني كل البطاقات على كل `notifyListeners` (إعجاب = إشعاران) | `post_card.dart` `_buildActions` | وميض/استهلاك أثناء التفاعل |
| RC-6 | **صورة الغلاف تتجمد (Stale Cover)**: مسار التخزين باسم ثابت `${poemId}_cover.*` ⇒ نفس URL بعد إعادة الرفع ⇒ `CachedNetworkImage` يعرض القديم | `create_poem_screen.dart`، `edit_poem_screen.dart` | «غلاف قديم/خاطئ لا يتغير» |
| RC-7 | **`_scheduleFeedReplyIdsLoad`** يطلق `setState` بعد كل إطار مناسب — كان يتحد مع RC-1 لإشعال إعادة اشتراك إضافية | `home_screen.dart` | وميض ثانوي — يصبح غير مؤذٍ بعد إصلاح RC-1 |
| RC-8 | **`watchFeed` → `_withFlags` → `_applyVideoThumbnails`** ينفّذ `localRefExists` لكل فيديو في كل emission | `poems_local_data_source.dart` | عمل ملف-نظامي على كل نبض — ضغط أداء (ليس سببيًا للوميض) |
| RC-9 | **`FadeInUp` مع `delay: index*60ms`** — بعد أي إعادة تركيب كاملة (RC-1) تُعاد الرسوم على كل البطاقات الظاهرة | `home_screen.dart` | وميض بصري داعم |
| RC-10 | **لا Rotation Metadata handling** — `VideoMediaInfo.aspectRatio` يقسم width/height الخام؛ الفيديو العمودي 90/270 قد يخزن نسبة مقلوبة (يُصحّح هنا باعتماد orientation) | `video_compression_service.dart`، يُنفَّذ في مسار الحفظ | AR خاطئ مخزّن لفيديوهات عمودية |

---

## 2. تتبع المسار الفعلي (كيف يعمل الآن)

### 2.1 جلب المنشورات
`EnhancedHomeScreen._buildEnhancedHomeTabWithStream` → `StreamBuilder(stream: _poemsRepo.watchFeed(limit: 20))` →
`PoemsRepository.watchFeed` → `local.watchFeed` → Drift `.watch()` على جدول `poems` + `asyncMap(_withFlags)` →
`_withFlags` (يرفع flags الإعجاب/الحفظ + `_applyVideoThumbnails`) → `List<PoemModel>`.

**كل `build()` للشاشة ينشئ تيارًا جديدًا** — StreamBuilder يقارن بالمرجع؛ المرجع يتغير دائمًا ⇒ يلغي ويُعيد الاشتراك ⇒ `waiting` حتى يصل أول لقطة من Drift ⇒ يُرجع `SliverFillRemaining(_buildLoadingState())` (Shimmer) بدل القائمة ⇒ كل العناصر (بما فيها `VideoPlayerWidget` في حالاته) تُفكّك وتُركّب ⇒ `dispose()` على الـ Controllers ⇒ **من هنا منشأ مشكلتين: الوميض و«الفيديو لا يعمل في Home»**. صفحة التفاصيل لا تعاني لأن `PoemDetailsScreen` تستلم `PoemSource` كخاصية — لا تيار يُعاد اشتراكه.

نقاط الإطلاق: أي `setState` — حتى `_onScroll` عند عبور عتبة 300px، و`_scheduleFeedReplyIdsLoad` (PostFrame callback)، و`didChangeAppLifecycleState(resumed)`، وتغيّرات التبغ.

### 2.2 بناء البطاقة
`SliverChildBuilderDelegate` → `FadeInUp(...)` → `PostCard(key: ValueKey(poem.id), ...)` → عمود: رأس (`context.watch<AuthProvider>()`) ← مرجع المصادقة يُعاد اشتراكه **لكل بطاقة** • `PostMediaGallery` للصور (BoxFit.cover/contain) • `VideoPlayerWidget(videoUrl: poem.videoUrl!, videoThumbnail: poem.videoThumbnail, autoplay: index==0, downloadPoemId, downloadLabel)` — **lazy: true افتراضيًا** • صف تفاعلات `Consumer<InteractionsProvider>`.

الهوية: `ValueKey(poem.id)` ✓ ثابت — لكن الاستبدال الكلي للعناصر تحت RC-1 يلغي أي قيمة للمفاتيح.

### 2.3 مسار تشغيل الفيديو في Home
النقر على زر التشغيل (lazy) → `_togglePlayPause()` → لا متحكم ⇒ `_createAndInitialize(autoplay: true)` → فحص ملف محلي ثم `VideoPlayerController.networkUrl/file` → `initialize()` → play.
**إذا حدث أي `setState`/rebuild في home أثناء `initialize()`** (مثلاً نبضة `_feedReplyIds` أو تمرير المستخدم) ⇒ RC-1 يفكك `VideoPlayerWidget` ⇒ `dispose: _controller?.dispose()` ⇒ المتحكم يموت والتهيئة تُهمل بصمت أو ترمى — والواجهة تعود لمكان الإسقاط (Shimmer → قائمة جديدة) — **يبدو للمستخدم أن الضغط «لا يفعل شيئًا»**.

### 2.4 المصغرات
عند الحفظ: `attachThumbnailRow` (بعد رفع غلاف/إطار؛ صف جديد كل مرة). عند القراءة: `_applyVideoThumbnails` يختار الأحدث، يفضّل http، يتحقق من وجود المحلي. **يخلو من:** أبعاد/نسبة، وبصمة إصدار ⇒ `CachedNetworkImage` مع URL ثابت (اسم ملف ثابت) لا يتغير أبدًا ⇒ الصورة القديمة تبقى طالما الملف مخزن محليًا.

### 2.5 AR الفيديو
غير مخزّن في أي طبقة. `VideoPlayerWidget._placeholderRatio = 16/9` للحالة قبل `initialize`، ثم `_displayRatio` يقفز للقيمة الحقيقية ⇒ **تغير ارتفاع البطاقة فجأة بعد الضغط على تشغيل** و`AspectRatio` الأولى غير صحيحة لمعظم الفيديوهات.

---

## 3. المشكلات المكتشفة (حسب أرقام الطلب)

### المشكلة الأولى — توحيد أبعاد الفيديو
سببها RC-3 + RC-10 + استخدام `BoxFit.cover` للبوستر بلا نسبة مختزلة للحاوية. `_shell` مقيد بـ `maxHeight` ويقلّص العرض وفق النسبة عند السقف — **معمارية صحيحة جزئيًا** لكنها تعتمد على AR لحظي غير مؤكد قبل التهيئة.

### المشكلة الثانية — الفيديو لا يعمل من Home
سببها الرئيسي **RC-1/RC-2** (إعادة الاشتراك تفكك البطاقة)، وليس صلاحية الرابط ولا lazy نفسه (lazy يعمل في التفاصيل عبر نفس المسار مع `lazy:false`).

### المشكلة الثالثة — المصغرات
الثوابت السليمة: `_applyVideoThumbnails` يفضّل السحابي، الأحدث يغلب، تحقق من المحلي، وfallback للأيقونة. العيوب: RC-6 (رابط ثابت ⇒ غلاف قديم) + لا أبعاد/نسبة (لا استقرار قبل تحميل الصورة) + تكلفة الفحص المحلي على كل emission (RC-8).

### المشكلة الرابعة — اختفاء المنشورات وظهورها أثناء التمرير
الأسباب مركّبة (مرتبة): **RC-1** (إلغاء/إعادة الاشتراك عند كل setState — يشمل التمرير عبر عتبة 300px) ← **RC-2** (لا احتفاظ بالبيانات — استبدال بقفر) ← **RC-4/RC-5** (إعادة بناء واسعة) ← **RC-9** (FadeInUp يعيد عرض الحركة) ← **RC-7** (نبض إضافي).

---

## 4. الحلول المقترحة والخطة

| # | الحل | الملفات | النوع |
|---|---|---|---|
| H-1 | تخزين `late final Stream _feedStream` في initState وإسنادها للـ StreamBuilder؛ **أثناء waiting مع hasData: ابنِ القائمة بالبيانات الحالية** بدل Shimmer كامل | `home_screen.dart` | إصلاح جذري |
| H-2 | سياسة نموذج الوسائط: إضافة حقل runtime-only `videoAspectRatio` (لا يُسلسل) + جدول خام `poem_media_meta` (نمط `poetic_replies` نفسه — بدون drift/build_runner، idempotent، CASCADE) + ملء لدي `create/edit` من `VideoMediaInfo` (مع تبديل الأبعاد لـ 90/270 درجة) | `poem_model.dart`، `migration_strategy.dart`، local DS، repo، `video_pre_publish_screen.dart` (VideoEditResult + orientation-aware AR)، `create_poem_screen.dart`، `edit_poem_screen.dart` | بيانات + معمارية |
| H-3 | `VideoPlayerWidget` يقبل `aspectRatio` مخزنًا — تفضيل: نسبة المتحكم بعد التهيئة (أدق) ← AR المخزن ← 16/9. البوستر بنفس AR ⇒ لا قفزة تخطيط | `video_player_widget.dart` | واجهة + استقرار |
| H-4 | رأس البطاقة `context.select<AuthProvider,String?>((a)=>a.currentUser?.id)` | `post_card.dart` | أداء |
| H-5 | صف الأزرار `Selector<InteractionsProvider, (bool,int,int,int,int,bool)>` — إعادة بناء البطاقة المعنية فقط على تفاعلها | `post_card.dart` | أداء |
| H-6 | أسماء stableName فريدة زمنيًا للأغلفة (`..._cover_<ms>.ext`) — يقضي على الغلاف القديم دون لمس التخزين | `create_poem_screen.dart`، `edit_poem_screen.dart` | وسائط |
| H-7 | إبقاء هوية البطاقات (`ValueKey(poem.id)`) — سليمة سلفًا؛ توحيد Shimmer يظهر فقط بدون بيانات | `home_screen.dart` | استقرار |
| H-8 | تمرير AR للمصغر/المحفوظ: نفس H-2/H-3 (الحاوية واحدة) | — | — |
| H-9 | توثيق سياسات Sliver (lazy + عدم الإبقاء على المشغلات خارج الشاشة؛ الافتراضي يكفي لأن dispose عند الإزاحة يحمي الذاكرة) | التقرير | — |

## 5. المخاطر المحتملة والمحاذير

- **H-2 يدخل جدولًا خامًا** (نمط المشروع المعتمد للجداول الخام: idempotent، CASCADE، لا يمس schema_version). لا drift/build_runner ⇒ لا توليد يدوي للكود. الفشل: `customStatement` داخل beforeOpen — آمن مع `IF NOT EXISTS`.
- **AR بعد الضغط على تشغيل**: نسبة المتحكم بعد `initialize` تغطي أي خطأ في AR المخزن (مثلاً فيديو معدّل قبل الحفظ) ⇒ لا يمكن أن يعلق المستخدم على AR خاطئ.
- **تعدد نسخ الغلاف**: أسماء فريدة زمنيًا تترك كائنات قديمة في التخزين (يتامى صغيرة الحجم) — مقبول، ولا حذف كي لا تُمس ملفات منشورات أخرى.
- **لا اختبار آلي لهذه التغييرات هنا** (لا Flutter/Dart في البيئة) — كل الإصلاحات تُثبت على جهاز المستخدم (`analyze` + `test` + `run`). الاختبارات الحالية فقط تُوسَّع بـ runtime-only field جديد.
- **`_withFlags` وRC-8**: خفض الاستدعاء عبر تخزين مؤقت لكل (poemId, updatedAt) ممكن لكنه خارج حرج المشكلة؛ يُذكر في التقرير كالمتبقي الموثق.
- التفاعلات: `Selector` على سجل record — مساواة هيكلية؛ أي اختلاف يعيد بناء صف الأزرار فقط (لا البطاقة كلها).

## 6. ما تم التحقق منه بالقراءة (لا ادعاء تشغيل)
- `watchFeed` → Drift `.watch()` + asyncMap — تيار جديد كل بناء (RC-1 مؤكد).
- `ConnectionState.waiting` → Shimmer يستبدل القائمة (RC-2 مؤكد).
- `context.watch<AuthProvider>()` بداخل الرأس (RC-4 مؤكد).
- `Consumer<InteractionsProvider>` في صف الأزرار (RC-5 مؤكد).
- اسم الغلاف الثابت في مساري النشر والتعديل (RC-6 مؤكد).
- `_displayRatio` و`_placeholderRatio` (RC-3 مؤكد).
- عدم وجود أي AR مخزن في الجدول/النموذج (RC-3 مؤكد).

## 7. خطة التنفيذ المنفذة (انظر HOME_FEED_VIDEO_IMPLEMENTATION_REPORT.md)
H-1 → H-2 → H-3 → H-4 → H-5 → H-6 — بترتيب خطورة RC ونفاذها عبر الشاشات.
