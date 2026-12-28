# HOME_FEED_VIDEO — تقرير التنفيذ

**الفرع:** `arena/662d2c86-qased` · **التاريخ:** 2026-12-28 · **المرجع:** `HOME_FEED_VIDEO_ROOT_CAUSE_AUDIT.md` (commit `c24447a`)

> **حالة التحقق:** لا يوجد Flutter/Dart في بيئة العمل هذه. كل التغييرات أدناه **منفذة ومراجعة كنص** (تطابق الأقواس/الأقواس المعقوفة/الأقواس المربعة صفري الانحراف في كل ملف، وdiff كامل مراجعة). **لم تُشغَّل ولم تُترجم ولم تُختبر على جهاز** — التحقق الحاسم على جهاز المستخدم: `flutter analyze && flutter test && flutter run` (انظر القسم 8). لا يُدَّعى إصلاح نهائي قبل نجاح هذه الخطوات.

---

## 1. ملاحظة مهمة: إصلاح حالة المستودع المحلي قبل البدء

عند استئناف العمل وُجد أن الفرع المحلي `arena/662d2c86-qased` كان على commit `c24447a` (فرع جانبي من `db5f7fe`) بينما شجرة العمل تحتوي طبقة الوسائط/النشر **كلها كتغييرات غير مُلزَمة** — أي أن المحلي والبعيد (`1d2073c`) قد تباعدا رغم أن المحتوى البصري كان مطابقًا للبعيد تمامًا (تحقق md5 + `git diff` كان فارغًا المحتوى لكل ملف). لو حُفظ أي شيء كما كان لأُنشئت التزامات عملاقة تظهر كتعارضات أو لفقدت التزام التدقيق.

**ما فعلتُه:**
1. نسخة احتياطية كاملة لشجرة العمل (`/tmp/qased_wt_backup.tar`, 12 MB).
2. تحققت أن الفارق بين شجرة العمل والفرع البعيد `1d2073c` يساوي بالضبط تغييرات هذه المهمة فقط (15 ملفًا).
3. تحويتُ شجرة العمل إلى commit واحد فوق `1d2073c` → `ae1e902` (التدقيق + كل إصلاحات H-1..H-6) ودُفع بالتقديم السريع `1d2073c..ae1e902`.
4. الالتزام `c24447a` أُلغي محليًا ويُحتفظ بمحتواه (ملف التدقيق) داخل `ae1e902`.

لا توجد خسارات: كل ملف من `1d2073c` موجود محليًا مطابقًا (md5 متطابق)، والجديد هو هذه الإصلاحات فقط.

---

## 2. ما تم تنفيذه (ربط بالجذور)

| الجذر | الإصلاح | الملفات | الحالة |
|---|---|---|---|
| RC-1 (Stream داخل `build` يعيد الاشتراك كل بناء) | `late final Stream _feedStream` يُنشأ في `initState` ويُمرَّر للـ`StreamBuilder`؛ أثناء `waiting` مع بيانات يُبنى بالبيانات الحالية بدل Shimmer | `home_screen.dart` | منفذ |
| RC-2 (لا احتفاظ بالبيانات أثناء waiting) | نفس الإصلاح أعلاه (احتفاظ، لا استبدال) | `home_screen.dart` | منفذ |
| RC-3 (لا AR مخزّن) | حقل runtime-only `videoAspectRatio` في `PoemModel` (لا يُسلسَل، لا يُدفع للخادم) + getter في `PoemSource` (`PoemJsonSource → null`) + جدول خام `poem_media_meta` (نمط `poetic_replies`: `IF NOT EXISTS`، بلا `schema_version`، CASCADE) يُملأ عند **النشر** و**التعديل** من قراءة `video_compress` (`effectiveAspectRatio` بعد Rotation metadata) + دمجه وقت القراءة (`_applyVideoMediaMeta` داخل `_applyImages`) → البطاقات والتفاصيل تحمل AR قبل أي تهيئة | `poem_model.dart`، `poem_source.dart`، `migration_strategy.dart`، `poems_local_data_source.dart`، `poems_repository.dart`، `video_compression_service.dart`، `video_pre_publish_screen.dart`، `create_poem_screen.dart`، `edit_poem_screen.dart` | منفذ |
| RC-4 (`watch<AuthProvider>` في الرأس) | `context.select<AuthProvider, String?>((a) => a.currentUser?.id)` | `post_card.dart` | منفذ |
| RC-5 (`Consumer` للتفاعلات) | `Selector<InteractionsProvider, (bool,int,int,int,int,bool)>` — تُعاد بناء صف الأزرار فقط عند تغيّر أرقام القصيدة نفسها | `post_card.dart` | منفذ |
| RC-6 (غلاف/مصغرة باسم ثابت = غلاف قديم) | أسماء `stableName` فريدة زمنيًا (`..._cover_<ms>.ext` و`..._thumb_<ms>.jpg`) في مساري النشر والتعديل | `create_poem_screen.dart`، `edit_poem_screen.dart` | منفذ |
| RC-9 (`FadeInUp delay: index*60ms`) | أُزيل غلاف الحركة المتدرجة بالكامل من قائمة التغذية (الفرعان stream/legacy) — البطاقات تظهر فورًا بثبات؛ `animate_do` ما زال مستخدمًا لزر العودة للأعلى والفلاتر | `home_screen.dart` | منفذ |
| RC-10 (Rotation غير مراعاة) | `VideoMediaInfo.effectiveAspectRatio` (يقلب الأبعاد لـ 90/270) يُخزَّن بدل AR الخام | `video_compression_service.dart` | منفذ |
| — (استقرار التهيئة) | `VideoPlayerWidget` يقبل `aspectRatio` ويفضّل: نسبة المتحكم بعد `initialize()` ← AR المخزّن ← 16/9؛ نفس النسبة للمكان الحامل (`placeholder`/`loading`/`error`/`playing`) فلا قفزة تخطيط | `video_player_widget.dart` | منفذ |
| — | قائمة التفاصيل (snapshot) تمرّن `aspectRatio` من `PoemSource` أيضًا | `poem_details_screen.dart` | منفذ |
| — | قائمة خيارات البطاقة (`PopupMenuButton`) تقرأ حالة الحفظ وقت فتح القائمة لا وقت بناء البطاقة (لا تتقادم) | `post_card.dart` | منفذ |
| — | `_videoDurationMs` يُفضّل `trimDurationMs` بعد القص | `create_poem_screen.dart`، `edit_poem_screen.dart` | منفذ |
| — (H-7) | هوية `ValueKey(poem.id)` محفوظة (سليمة سلفًا) + Shimmer لا يظهر إلا بلا بيانات | `home_screen.dart` | منفذ |

**تشغيل الفيديو من Home (إنذار المستخدم "الضغط لا يشغّل"):** الجذر كان RC-1/RC-2 — أي `setState` في التغذية (تمرير عبر عتبة 300px، `_scheduleFeedReplyIdsLoad`، `didChangeAppLifecycleState(resumed)`) كان يُعيد إنشاء التيار ⇒ `waiting` ⇒ تفكيك الشجرة ⇒ `dispose()` على `VideoPlayerController` أثناء `initialize()`. بعد H-1 أصبح مرجع التيار ثابتًا — إعادة البناء لم تعد تُفكك البطاقة، والنقر على زر التشغيل lazy ينشئ المتحكم ويُهيئ ويشغّل دون فتح التفاصيل. **هذا استنتاج من تتبع الشيفرة مرفوعًا بالتدقيق — لم يُثبت بتشغيل فعلي على جهاز بعد (انظر القسم 8).**

**ما فُحص ولم يُغيَّر (سليم كما هو):**
- `PostMediaGallery`: الصورة المنفردة تقرأ AR حقيقيًا وتُقيَّده بين 0.62 و2.0 (بدون قص حرج)، شبكة 2+ بخلايا 10:16، عارض ملء الشاشة `contain`. لا يضره شيء.
- `MediaPlaybackManager` (register/activate/deactivate/unregister): يفرض **مشغّلًا صوتيًا واحدًا كحد أقصى** — تفعيل مشغّل يوقف الآخرين كلهم. التشغيل التلقائي محكوم بإعداد المستخدم `VideoAutoplayService` (وإلا lazy).
- دورة حياة الخلفية: `paused/inactive/hidden` ⇒ إيقاف + `deactivate` في كلٍّ من المشغّل المضمن و`FullScreenVideoPlayer`.
- `dispose()`: يلغي المؤقّتات، يُلغي التسجيل من المدير، يُفكك المتحكم. لا تحرت عن مشغلات خارج الشاشة.
- Full-screen route (`fullscreenDialog`) مع immersive sticky؛ الدوران يعمل طبيعيًا (التطبيق يقبل الاتجاهات في `AndroidManifest.xml` و`Info.plist` — لا قفل portrait) والموضع محفوظ لأن نفس المتحكم يُعاد استخدامه.
- Pagination: التغذية "أحدث 20" عبر `watchFeed(limit: 20)` من Drift — **لا يوجد تمرير لانهائي في التصميم الحالي** (لم يُضف بناء جديد خشية تعقيد Zائد؛ موثّق كقيود معمارية). `_onScroll` لا يعيد البناء إلا عند عبور عتبة 300px لتبديل زر العودة للأعلى — لا طلبات متكررة، لا فقدان/تكرار عناصر، لا `Index` كمفتاح.
- Offline-First: لم يُمس أي شيء؛ AR المخزّن فشل قراءته يُرجع النموذج كما هو، وفشل كتابته لا يُسقط النشر (unawaited مع catch).

## 3. ما لم يُنفذ (ولماذا)

- **RC-8 (تدقيق محلي لكل فيديو في كل emission في `watchFeed`)**: خفض التكلفة عبر كاش `(poemId, updatedAt)` يتطلب طبقة وقت التشغيل إضافية؛ غير مرتبط بالوميض/النسب مباشرة، وموثق كالمتبقي الموصى به.
- **إطالة AR للصور في التغذية من الجدول**: المعرض صُمم adaptive عند العرض (قراءة `ImageStream` بـ cache جلسة) — يكفي؛ أي تخزين مسبق للصور يضيف عمودًا وملءً يتيمًا بلا حاجة.
- **الاختبارات الآلية لهذه التغييرات على مستوى الواجهات**: لا يمكن نشر/تشغيل Flutter هنا؛ أُضيف اختبار واحد فقط آمن تمامًا (`videoAspectRatio` runtime-only + copyWith + عدم التسلسل) في `test/publishing/video_media_test.dart`. بقية سيناريوهات القبول (تشغيل من Home، full-screen، قطع، offline، استقرار rebuilds) تتطلب جهازًا حقيقيًا وقد وُثّقت في القسم 8.
- **صور مصغرة وهمية**: ممنوعة ولم تُستخدم أي منها — المسار غلاف حقيقي أو أيقونة بديلة عند غياب أي مرجع.

## 4. الملفات المعدّلة (هذا الإكمال الأخير)

| الملف | التغيير |
|---|---|
| `lib/features/home/home_screen.dart` | إزالة غلاف `FadeInUp` من الفرعين stream/legacy (RC-9)؛ استيراد `animate_do` ما زال مستخدمًا (`FadeInLeft/Right`) |
| `lib/core/widgets/post_card.dart` | `_buildMenu`: قراءة `isSaved` داخل `itemBuilder` (وقت فتح القائمة)؛ قائمة `Selector` (بدون تغييرات إضافية عن `ae1e902`) |
| `lib/core/widgets/video_player_widget.dart` | `_buildErrorState` يستخدم `ratio: _displayRatio` (لا قفزة ارتفاع في حالة الخطأ) |
| `lib/features/create_poem/create_poem_screen.dart` | `_videoDurationMs = trimDurationMs ?? durationMs` بعد القص |
| `lib/features/poem_details/edit_poem_screen.dart` | نفس تعديل المدة |

## 5. المعمارية (بإيجاز)

القراءة: Drift `.watch()` → `asyncMap(_withFlags)` → صور (`_imagesByPoem`) → `_applyLocalSingletons` (فيديو/صوت محلي) → `_applyVideoThumbnails` (الأحدث، يفضّل http) → **`_applyVideoMediaMeta`** (AR المخزّن) → قائمة `PoemModel` للتغذية. الكتابة: `VideoEditResult` موسّع ← `_applyVideoEditResult` ← قبل الرفع: `attachVideoMediaMeta` (unawaited؛ لا يُسقط النشر) ← بعد الرفع: `attachThumbnailRow` + `stableName` فريد زمنيًا.

الجدول `poem_media_meta` عمّ يشبه `poetic_replies`: خام `IF NOT EXISTS` داخل `beforeOpen`، بلا `schema_version`، `ON DELETE CASCADE` — آمن للتثبيت بدون `build_runner`/drift codegen. فشل إنشائه لا يمنع الفتح (داخل نفس `beforeOpen`؛ `IF NOT EXISTS` idempotent).

## 6. RTL / Light-Dark / التفاعلات

- كل النصوص الحالية تبقى `textDirection: rtl` كما كانت؛ `Positioned.directional` في البطاقات كما هي.
- لم تُمس سمة الألوان — كل الألوان عبر `context.semanticColors`/tokens كما في الكود الأصلي؛ Light/Dark محفوظ.
- التفاعلات محلية optimistic (`toggleLike`/`toggleSave` في `InteractionsProvider`) — لا refetch للخلاصة عند تفاعل واحد؛ وتحديث الواجهة عبر `Selector` يضيق النطاق للبطاقة المعنية.
- لا كسر لأنواع الوسائط الأخرى: صور/صوت/مقاطع كاملة كما هي.

## 7. المخاطر وما يُراقَب

1. **جهاز المستخدم هو الحكم**: بلا `flutter analyze/test/run` لا يمكن الجزم بانعدام أي خطأ تجميعي (مثل تعارض نوع في سجل `Selector`). الخطر الأعلى: استخدام سجل Dart في `Selector` — سليم نحويًا في Dart 3.x لكن يجب أن يجتاز المحلل.
2. **`build/expired AR mismatch`**: إن كان فيديو مخزونًا بأبعاد خاطئة قديمًا، فنسبة المتحكم بعد `initialize()` تغلبها تلقائيًا (الأولوية للمتحكم).
3. **أيتام أغلفة فريدة زمنيًا**: ملفات قصيرة الحياة تتراكم في التخزين؛ حذفها غير مطروح (خوفيًا على ملفات منشورات أخرى).
4. **`didChangeAppLifecycleState(resumed) → setState(() {})`** أصبحت بلا ضرر بعد H-1 (مرجع تيار ثابت، لا إعادة اشتراك) — تُبقي الـFAB المتبدّل فقط.
5. **عمل محلي على كل emission (RC-8)** ما زال قائمًا — يسعر الأداء تحت التمرير السريع مبدئيًا.

## 8. خطوات التحقق الإلزامية على جهازك (Windows PowerShell — استخدم `;` بدل `&&`)

```powershell
cd مسار\المشروع
flutter pub get
flutter analyze
flutter test
flutter run
```

ثم يدويًا على التطبيق:
1. افتح **الرئيسية** → مرّر والحظ (لا اختفاء للبطاقات، لا تومض).
2. بطاقة فيديو عمودي (9:16) وأخرى أفقية (16:9) ومربعة → **اضغط زر التشغيل من Home** مباشرة — يجب أن يبدأ دون فتح التفاصيل، **و** مساحة البطاقة قبل وبعد التشغيل ثابتة.
3. شغّل فيديو ثم صورة/صوت آخر → يجب أن يتوقف الأول (مشغّل واحد نشط).
4. full-screen → دوّر الجهاز (لا قفل portrait) ← **الموضع محفوظ** ← عودة/خروج ← التشغيل المتضمن يستمر.
5. انشر فيديو جديدًا من شاشة الإنشاء بأبعاد عمودية → تأكد في Home أن المساحة صحيحة **قبل** الضغط.
6. سجّل خروج/دخول أو بدّل Light↔Dark ← لا وميض إضافي.
7. وضع دون اتصال ← التغذية تعمل (AR مخزن محليًا).

أي مشكلة تحليل أو تشغيل: الصق المخرجات هنا ونعالجها.

## 9. قائمة قبول الطلب (22 بندًا) — صادقًا

| # | المعيار | الحالة اليوم |
|---|---|---|
| 1 | نسب صحيحة لكل فيديو | محقق برمجيًا (AR مخزّن + rotation-aware + أولوية المتحكم)؛ **يحتاج تأكيد جهاز** |
| 2 | بطاقة متكيفة | محقق برمجيًا |
| 3 | لا ارتفاع موحد | محقق برمجيًا (`_shell` بحد أقصى `maxHeight` فقط) |
| 4 | لا قص/تشويه | محقق برمجيًا (`BoxFit` داخل حاوية بالنسبة الحقيقية؛ البوستر لا يُمدد) |
| 5 | غلاف سريع صحيح | محقق (فريد زمنيًا؛ نفس AR؛ placeholder محمّل مسبقًا) |
| 6 | **الفيديو يعمل من Home** | الجذر أُزيل (RC-1/2)؛ **لم يُؤكد بتشغيل فعلي بعد** |
| 7 | ملء شاشة | موجود سابقًا وسليم؛ orientation يعمل؛ **لم يُؤكد** |
| 8 | لا تداخل صوت | محقق (`MediaPlaybackManager`) |
| 9 | لا Controllers مكررة | محقق (register/unregister سليم؛ لا إنشاء داخل build) |
| 10 | **لا اختفاء أثناء التمرير** | الجذر أُزيل (RC-1/2 + إزالة FadeInUp)؛ **لم يُؤكد** |
| 11 | لا قفزات ارتفاع | محقق برمجيًا (تثبيت AR قبل التهيئة)؛ **لم يُؤكد** |
| 12 | Pagination سليمة | لا تمرير لا نهائي في التصميم؛ عبور عتبة 300px آمن؛ لا تكرار/فقدان |
| 13 | التفاعلات لا تبني الخلاصة | محقق (`Selector` على أرقام القصيدة المعنية) |
| 14 | Light/Dark | محفوظ (لا تعديل على الـtokens) |
| 15 | لا كسر لأنواع أخرى | محفوظ (الصور/الصوت/التفاصيل كما هي) |
| 16 | Offline-First | محفوظ (idempotent raw table؛ فشل {} آمن) |
| 17 | لا إخفاء للمحتوى | محفوظ (Shimmer لا يظهر مع بيانات) |
| 18 | لا صور مصغرة وهمية | محفوظ (لا stock imagery) |
| 19 | لا DB بلا تحليل | ملتزم (خام `IF NOT EXISTS`، بلا تغيير schema_version) |
| 20 | RTL | محفوظ |
| 21 | استعادة الموضع مع الدوران | يعمل (نفس المتحكم)؛ **يحتاج تأكيد جهاز** |
| 22 | اجتياز اختبارات التشغيل/الأداء | **معلق على الجهاز** — لا يمكن تشغيلها هنا |

---

**الخلاصة:** الجذور عولجت من البيانات حتى الواجهة، والالتزامات على الفرع فقط (`ae1e902` + هذا الإكمال). لكن **لا يُدَّعى اكتمال** — ينتظر جهازك `analyze + test + run`. أي فشل/خلل في تلك الخطوات يُرسل هنا ونصلحه ونُحدث هذا التقرير.
