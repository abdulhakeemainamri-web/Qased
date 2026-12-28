# MEDIA_PREVIEW_FIX_REPORT

**التاريخ:** 2026-12-28 · الفرع `arena/662d2c86-qased`
**الحكم:** منفَّذ؛ **لم يُشغَّل على جهاز**.

## 1) نطاق الإصلاح
المعاينة قبل النشر (شاشة التجهيز) + كل مسار لاحق يعرض نفس الفيديو/الغلاف (التغذية، الملف الشخصي، التفاصيل، البحث، المعاينة داخل شاشة الإنشاء، التنزيلات).

## 2) ما تم تنفيذه
### 2.1 معاينة ما قبل النشر (`video_pre_publish_screen.dart`)
- نسبة الملصق: **`_info?.effectiveAspectRatio` فقط** — لا وجود لأي `aspectRatio` خام في بطاقة المعاينة ولا في `_aspectLabel()` (أُزيل الاستخدام المختلط).
- **المقاسات دقيقة**: `fitWithin(sourceAspect: ratio, maxWidth: screenW − 60 (هوامش القائمة+البطاقة), maxHeight: 320)` → `SizedBox(width, height)` — لا `ConstrainedBox + AspectRatio` (التي كانت تفرض قيودًا متعارضة و«تروض» النسبة بصمت).
  - الناتج: حاوي بنسبة الفيديو دائمًا — `VideoPlayer` يملأه 1:1 (لا letterbox داخله ولا stretch).
- **بعد الاعتماد/الضغط**: `VideoEditResult` يحمل أبعاد **الملف الخارج** (`getMediaInfo(outFile)` إعادة قراءة) — حُذف افتراض «أبعاد المصدر = أبعاد الناتج».
- **الدردشة المرئية للغلاف**: بلاطات بنسبة الفيديو `(104 × AR).clamp(66..150)`؛ رسالة واضحة عند استحالة استخراج إطارات صالحة؛ أولوية الصورة المخصصة → محرر القص (انظر `VIDEO_COVER_CROPPING_REPORT.md`).
- التخزين الدائم: الغلاف المقصوص/الإطار المختار يُمرَّران كما هما عبر `VideoEditResult.coverPath` → `_prepareVideoThumbnail` → `poem_media(thumbnail)` — بلا وسيط نسبة ثالث.

### 2.2 المشغّل المشترك (`video_player_widget.dart`) — يصل لكل الشاشات
- `_shell` يعيد الحساب عبر `fitWithin` من طبقة الأبعاد المركزية (نفس المنطق المختبر) — سقف الارتفاع (`maxHeight`) يضيق العرض بنسبة ثابتة؛ لا قص/لا stretch؛ `Center` يمنع الفيض الأفقي.
- **البوستر `BoxFit.cover`** بدل `contain` — البوستر لم يعد ينتج أشرطة فارغة داخل قشرة بنسبة الفيديو؛ ولأن الغلافات الجديدة تُقصّ/تُولَّد بنسبة الفيديو، الغالب أن `cover == exact` (لا فرق بصري)، ومع الغلافات القديمة يحجب الفراغ بدل إظهاره.
- ترتيب مصادر النسبة كما يلي (لم يتغير، موثّق): `controller.value.aspectRatio` بعد التهيئة → `widget.aspectRatio` (مخزن، فعالة بعد هذا التحديث) → `_posterRatio` (قياس البوستر — احتياط legacy) → `16/9` placeholder.

### 2.3 مسار النشر (`create_poem_screen.dart`)
- `_prepareVideoThumbnail(auto)` : توليد (متحقق إحصائيًا) → تقليص ≤720px → استيراد دائم → رفع باسم زمني فريد (`poemId_thumb_<ms>.jpg` — يمنع بقاء URL قديم في كاش الشبكة) → `attachThumbnailRow`.
- `attachVideoMediaMeta(poemId, width, height, aspectRatio: effective, durationMs, fileSizeBytes)` — النسبة المحفوظة هي الفعالة بعد الضغط/القص.
- معاينة ما قبل النشر داخل شاشة الإنشاء (bottom sheet) تمرر `aspectRatio: _videoAspectRatio` (الفعالة بعد التعديل) — متسقة مع التغذية عند النشر.

### 2.4 التغطية حسب السطح
| السطح | المسار | بعد الإصلاح |
|---|---|---|
| التغذية الرئيسية | `home_screen` → `PostCard` → `VideoPlayerWidget` | قشرة بنسبة فعالة؛ بوستر `cover` ✓ |
| البحث | `search_screen` → `PostCard` (نفس) | ✓ |
| الملف الشخصي | `profile_screen` → `PostCard` (نفس) | ✓ |
| تفاصيل القصيدة | `poem_details_screen` → `VideoPlayerWidget(aspectRatio: videoAspectRatio)` | ✓ |
| التنزيلات | `downloads_screen` → `VideoPlayerWidget` (بلا نسبة مخزنة) | نسبة المشغّل بعد التهيئة (صحيح بعد أول إطار)؛ placeholder 16:9 قبلها — موثق في `MEDIA_SYSTEM_INTEGRATION_TESTS.md` |
| معاينة ما قبل النشر | `video_pre_publish_screen` | `fitWithin` على النسبة الفعالة ✓ |
| المعاينة داخل الإنشاء | `create_poem_screen` (bottom sheet) → `VideoPlayerWidget` | ✓ |

## 3) ما يُثبت هندسيًا (بلا جهاز)
- `fitWithin` تحافظ على النسبة بدقة عائمة (اختبارات `media_dimensions_test.dart`).
- `cropRect` تنتج مستطيلًا بنسبة الفيديو ±0.08 (تقريب بكسلي) لكل نسب 9:16/16:9/1:1/4:5/3:4 — نفس القص المستخدم فعليًا في المعالج.

## 4) القيود الصريحة
- **لا يُتحقَّق بصريًا دون جهاز** — تحديدًا: صحة عرض `VideoPlayer` داخل `SizedBox` بأبعاد دقيقة، وإيماءات محرر القص تحت اللمس، ومظهر البلاطات البنسبة في القائمة الأفقية.
- منشورات قديمة غلافها صورة بـ BoxFit.cover قد تُقص أطرافًا إضافية (سلوك cover متعمد لحجب الفراغ) — لا يُحذف/يُستبدل غلاف قديم تلقائيًا.
- مصدر النسبة عبر الأجهزة ما زال محليًا (`poem_media_meta` SQLite) + احتياط قياس البوستر — لا يُدَّعى شيء عن السحابة (ترحيل 0008 معلق، بعلم المستخدم).
- `downloads_screen` لا يملك نسبة مخزنة (لا عمود في سجل التنزيل) — لا يمكن إلا سلوك «placeholder → نسبة المشغّل بعد التهيئة».
