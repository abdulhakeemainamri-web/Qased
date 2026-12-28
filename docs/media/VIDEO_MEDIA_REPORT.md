# فيديو الوسائط — تقرير الحالة بعد إعادة الهندسة

**الفرع:** `arena/662d2c86-qased` — آخر دفع `debc3b6..afe4e44` (بعد دمج خط العمل المتوازي)
**التاريخ:** 2026-12-26 (UTC)
**منهج التحقق:** قراءة وتحليل ثابت فقط — **لا Flutter ولا Dart في بيئة التنفيذ** ⇒ لم تُشغَّل `pub get` / `analyze` / `build` / `test`. كل ما دون الجهاز التقارير أدناه غير مؤكد حتى تشغيله على جهازك.

---

## 1. ما يعمل الآن (بحسب الكود)

### في التغذية والبطاقات (`PostCard`) وفي صفحة التفاصيل
- مشغّل فيديو موحّد (`lib/core/widgets/video_player_widget.dart`): lazy حقيقي في القوائم،
  نسبة أبعاد من الفيديو الفعلي بعد التهيئة (لا قسر تشويه)، سقف ارتفاع عبر `maxHeight`،
  شارة مدة أثناء الإيقاف، حالات تحميل/خطأ بنفس الأبعاد، **زر تنزيل** يظهر فقط للروابط
  البعيدة (`MediaStorageService.isRemoteRef`)، ومواضع نقر مزدوج و±10ث وسرعة تشغيل
  وكتم صوت وملء شاشة (مع `playerId` مربوط بمدير التشغيل فلا يتعارض مشغّلان).
- التشغيل التلقائي: **معطل افتراضيًا**؛ خيارات الإعدادات «معطلة / عند توفر الاتصال / عند Wi‑Fi فقط»
  (Wi‑Fi يتطلب `ConnectivityResult.wifi` أو `ethernet`، ويفشل مغلقًا عند تعذر الاكتشاف).
  التغذية تفعّل أول بطاقة فيديو فقط (`autoplayVideo: index == 0`).
- المصغرة الحقيقية (`PoemModel.videoThumbnail`، runtime-only من صفوف `poem_media`)
  تُعرض قبل التشغيل وأثناء التحميل بدل الأيقونة العامة — عبر `_applyVideoThumbnails`
  في `poems_local_data_source.dart`.

### للناشر (إنشاء وتعديل)
- **محرر ما قبل النشر** (`lib/features/create_poem/video_pre_publish_screen.dart`):
  معاينة، قص بمجال (`RangeSlider`)، جودات (عالية/متوازنة/اقتصادية)، اختيار غلاف من إطارات،
  تقدير مخرجات، واسترجاع الأصلي. مساره مربوط بـ **النشر** (`create_poem_screen.dart`)
  و**التعديل** (`edit_poem_screen.dart`) — كلا المسارين ينسخ مخرج المحرر دائمًا إلى
  `qased_media` ثم يرفع، والغلاف يرفع كـ `thumbnail` مع `attachThumbnailRow`، ولطابور
  الرفع المؤجل `thumbnailPath` عند الفشل.
- **حُذف** الحواران القديمان (`VideoPreviewDialog`, `VideoCompressionDialog`) — لا مراجع لهما.
- فحص ناتج الضغط (`_validateCompressedOutput`) + تراجع للأصلي عند عدم التحسن الفعلي.

### التنزيل (جديد)
- `lib/core/services/video_download_service.dart`: تنزيل Dio مع `onReceiveProgress`،
  بلا مهلة كلية للمرة الواحدة، إلغاء عبر `CancelToken`، فحص الناتج عبر
  `MediaLimits.validateVideo`، فهرس JSON على القرص (`getApplicationDocumentsDirectory/qased_media/downloads/downloads_index.json`)،
  منع تكرار لكل قصيدة، حالات جارية/مكتملة/فاشلة مع رسائل عربية، استرجاع الحالة عند الإقلاع
  (التنزيلات العالقة عند القتل تتحول فاشلة)، تخفيف إشعارات التقدّم (كل 2% أو 400ms).
- **لا توجد صلاحية `download` على الخادم** — القيد **موثق في الخدمة** ولا يمكن فرضه من العميل؛
  الحماية هنا = التنزيل إلى مجلد التطبيقات الخاص فقط.
- شاشة **«التنزيلات»** (`lib/features/downloads/downloads_screen.dart`) أقسام ثلاثة +
  إلغاء/إعادة/حذف/مسح الكل، ومدخلها في الإعدادات ← الوسائط، وفتح المكتمل عبر
  `VideoPlayerWidget(lazy:false, maxHeight:null, videoUrl: localPath)` — يعمل دون اتصال.

### الاختبارات (مكتوبة وغير مشغّلة)
- `test/publishing/video_media_test.dart`: `PoemModel.videoThumbnail` (runtime-only/copyWith)،
  `CompressionResult.compressionRatio`، `VideoDownloadItem` تسلسل/استرجاع (قيمة غير معروفة ← `failed`)،
  `VideoAutoplayService` (افتراضي/online/wifi fail-closed، `SharedPreferences` mock)،
  `MediaLimits.validateVideo` لامتداد غير مدعوم.
- **لم تُشغَّل** — لا بيئة Dart هنا.

---

## 2. الدمج مع خط العمل المتوازي

أثناء الدفع تبيّن أن `origin/arena/662d2c86-qased` تقدّم بـ **31 التزامًا** من جلسات أخرى
(الثيم Dark v2، نظام النشر الكامل، الوسائط offline‑first، المجاريات الشعرية، تنقل pill،
إصلاحات بناء على الجهاز 8dd6b0a/e9e9147/5c5e3b4/64fa955، ومدمجة في master عبر PR #1–#3).
تم الدمج في `afe4e44` دون force-push (fast‑forward بعد الدمج).

**12 تعارضًا حُلّت هكذا:**
| الملف | القرار |
|---|---|
| `video_player_widget.dart` (add/add) | اعتماد نسخة HEAD (1386 سطرًا) — تحتوي إصلاحات الجهاز (`Positioned.directional`) + الميزات؛ theirs نسخة أقدم 726 سطرًا ولا تضيف شيئًا |
| `create_poem_screen.dart` | HEAD (محرر pre‑publish بدل حوار الضغط)؛ إصلاح الفاصلة المفقود (8dd6b0a) موجود في نسختنا |
| `edit_poem_screen.dart` (add/add) | HEAD (نفس معمارية النشر + رفع الغلاف)؛ إصلاحات e9e9147 (`_newAudioDuration` إلخ) لا تنطبق — الحذف سبق |
| `settings_screen.dart` | HEAD + إبقاء إصلاحات remote (الـ import/الحراسات محفوظة بالتلقائي) |
| `post_card.dart` / `poem_details_screen.dart` / `home_screen.dart` / `poem_model.dart` / `poems_local_data_source.dart` / `video_compression_service.dart` / `poem_source.dart` | تفصيليًا أو دمج تلقائي — أُبقينا حقلي `videoThumbnail` (ours) وجوارات `images/syncStatus`/الـ avatar (remote) معًا |
| `video_compression_dialog.dart` / `video_preview_dialog.dart` (modify/delete) | **حُذفا** — لا مراجع بعد إعادة الهندسة (تحقق بالبحث عن كل الرموز) |

**التحقق الثابت بعد الدمج:** توازن الأقواس على كل ملفات Dart المتغيرة (16 ملفًا سليمًا — الملفان المحذوفان مستثنيان)،
فحص رموز (لا توجد إشارات لرموز محذوفة)، فحص call-sites للوسائط الجديدة، فحص ثوابت الجهاز المدمجة.

---

## 2.5 تحديث بعد أول تشغيل على جهاز المستخدم (2026-12-26)

- **`flutter pub get` نجح** على جهاز المستخدم: ثُبِّتت `connectivity_plus 6.1.5`
  (+ platform interfaces و`dbus`/`nm` للينكس) — التحذير السابق بشأن القفل صار دون أثر.
- **`flutter analyze` وجد 9 مشاكل** في كود هذا العمل: 5 أخطاء `unchecked_use_of_nullable_value`
  في `video_pre_publish_screen.dart` (`seekTo`/`play`/`setVolume` على متحكم قابل للعدم)،
  3 معلومات `use_build_context_synchronously` (نفس الملف)، ومعلومة واحدة
  `unnecessary_brace_in_string_interps` في `video_download_service.dart`.
  **عولجت كلها** في `a4321a0` — لم تُتحقق بقراءة الجهاز بعد، وأُعيد دفعها إليه.
- **PowerShell على ويندوز لا تقبل `&&`** بين الأوامر — استخدم `;`.
- من سجل الجهاز: توقف التشغيل ظهر كـ `Lost connection to device` (انقطاع اتصال — ليس بالضرورة
  انهيارًا)، ورسائل `CCodec ... 0x80000000` و`BufferQueue ... abandoned` تظهر عادة عند تدمير
  السطح/المستدعي أثناء فك الترميز وغالبًا لا دلالة لها؛ إن ارتبطت بشاشة سوداء أو انهيار
  حقيقي فالأولوية للتبليغ عنها مع الخطوات.
- **ما زال غير مؤكد**: نجاح `analyze` بعد الإصلاح، ومرور `flutter test test/publishing`،
  وسلوك المشغّل/القص/التنزيل على الجهاز.

## 3. ما لم يُتحقق منه (بصراحة)

1. **لا `flutter pub get`** — أُضيفت `connectivity_plus: ^6.1.5` إلى `pubspec.yaml` (بموافقتك)
   لكن **`pubspec.lock` لم يُحدَّث** (لا يمكن تشغيل pub هنا). **شغّل `flutter pub get` أولًا على جهازك.**
2. **لا `flutter analyze` / `flutter build` / `flutter test`**. إصلاحات البناء السابقة من الجهاز محفوظة،
   لكن الدمج والكود الجديد لم يُترجما قط. احتمال أخطاء توقيع/نوع وارد — **اعتبر البناء الأول جلسة إصلاح حقيقية**.
3. **لا تجربة جهاز**: المشغل، القص، الجودات، رفع الغلاف، التنزيل/الإلغاء/الاسترجاع، التشغيل التلقائي
   (خصوصًا Wi‑Fi)، وأداء التمرير مع فيديو — كلها **غير مؤكدة**.
4. الاختبارات المكتوبة (`test/publishing/video_media_test.dart`) قد تحتوي أخطاء بسيطة (مثلاً تواقيع drift) — صححها ضمن `flutter test`.

### أوامر التحقق المطلوبة على جهازك
```bash
flutter pub get
flutter analyze
flutter test test/publishing
flutter run --profile   # فحص فعلي: مغذية → مشغل → محرر → نشر → تنزيل → مجلد «التنزيلات»
```

---

## 4. قيود وقرارات موثقة

- **لا DB جديدة**: `videoThumbnail` runtime-only؛ لا هجرات drift/SQL. `attachThumbnailRow` يكتب في
  `poem_media` (النمط الموجود) فقط بعد نجاح رفع الغلاف.
- **لا حزم سوى `connectivity_plus`** (بموافقتك الصريحة). التنزيل عبر Dio الموجودة مسبقًا.
- **لا ادعاء «مكتمل»**: لا شيء معلن جاهزًا للإنتاج قبل `analyze+test+run` على جهازك.
- **النشر التلقائي** للتغذية: أول بطاقة فقط، وخلف إعداد المستخدم، وعلى Wi‑Fi افتراضيًا مغلق التشغيل عند تعذر الكشف.
- `_enterFullScreen` يمرر `playerId` فعليًا (تحققت من الكود بعد الدمج) — القيد السابق منعدم.

## 5. متابعة مقترحة (لم تُنفَّذ بعد)
1. تشغيل فحوص الجهاز الأربعة أعلاه وإصلاح ما يظهر.
2. تشغيل الاختبارات وإضافة اختبارات للطبقات القابلة للعزل (مثال: تسلسل فهرس التنزيلات).
3. إن أردت PR: الفرع جاهز بعد التحقق على الجهاز فقط — طلبت إبقاءه دون PR حتى ذلك.
