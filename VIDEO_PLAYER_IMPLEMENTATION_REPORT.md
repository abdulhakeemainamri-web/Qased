# VIDEO_PLAYER_IMPLEMENTATION_REPORT — مشغّل الفيديو (Home + Details)

**التاريخ:** 2026-12-26 · الفرع `arena/662d2c86-qased` · **لم تُشغّل الواجهة بعد — هذا وصف المكتوب والمتبقّي.**

## 1) المعمارية
مكوّن واحد: `lib/core/widgets/video_player_widget.dart` — `VideoPlayerWidget` (بطاقة) + `FullScreenVideoPlayer` (ملء الشاشة يشارك نفس المتحكم). لا يوجد «مشغّلان مختلفان» — Home وDetails يختلفان فقط في `lazy: true|false` وفي الحاوية المحيطة (تفاصيل = `FadeInUp` + بطاقة مستقلة).

```
VideoPlayerWidget(url, lazy, videoThumbnail, maxHeight, autoplay, aspectRatio, downloadPoemId?)
 ├─ MediaPlaybackManager (منع تداخل الصوت — singleton يسجّل pause per id)
 ├─ _shell: LayoutBuilder → العرض = min(المتاح، سقف × النسبة) — النسبة من
 │    1) controller.value.aspectRatio (بعد التهيئة)
 │    2) widget.aspectRatio (مخزّن/مُدمج من الخادم بعد 0008)
 │    3) 16/9 (fallback للقديم غير المعروف فقط)
 ├─ VideoPlayerController (networkUrl أو file حسب المرجع) — يُنشأ عند الطلب فقط (lazy)
 └─ WidgetsBindingObserver: pause عند paused/inactive/hidden
```

## 2) حالات المشغّل (تُدار بتيارات منفصلة لا bool واحد)
| الحالة | بوابة الدخول | الواجهة |
|---|---|---|
| Initial | `_controller == null && !lazy` — lazy انتظر النقر | placeholder (بوستر أو أيقونة) + زر تشغيل |
| Starting | `_isStarting == true` | مؤشر دائري + «جاري تحميل الفيديو» + بوستر خلفه |
| Initialized/Playing | `_isInitialized && isPlaying` | VideoPlayer + سطح نقر يبدّل التحكمات |
| Paused/Completed | `!isPlaying` | زر تشغيل/عودة + شريط تقدم (أو زر replay عند النهاية) |
| Error | `_isError` (مرجع ملف محلي مفقود أو initialize فشل) | رسالة عربية + زر إعادة المحاولة |

**إضافات جولة الإصلاح:** نقر أي جزء من السطح في حالة Initial/Loading/Error/Loaded لا يتسرب إلى `AppCard.onTap` — عُصارف النقر تمتص (`HitTestBehavior.opaque`) — **فتح التفاصيل صار من مناطق مستقلة فقط** (الرأس/العنوان/الأزرار/الخلاصة النصية).

## 3) شريط التقدم (SliderTheme)
- المسار: `Slider` مرتبط بـ`controller.value.position/duration` — لا Timer مستقل.
- **السحب:** `onChangeStart` يثبّت حالة `_seekDragging`؛ `onChanged` يحدّث الواجهة فقط؛ `onChangeEnd` ينفّذ `seekTo` واحدًا — مُطبق في النسختين (بطاقة + ملء الشاشة).
- **الأزمنة:** `_formatDuration` يعرض h:mm:ss — يتبع موضع السحب أثناء السحب لا موضع المشغّل.
- **المدة الكلية:** `duration` من المتحكم؛ عند `Duration.zero` قيمة max = 1 بلا قسمة على صفر.
- **النهاية:** `_isAtEnd` (موضع ≥ duration − 250ms والتوقف) ⇒ زر replay + `_showControls` يعود تلقائيًا.
- **متبقٍ (موثق):** لا seek منتظم أثناء buffering طويل؛ لا «time beyond buffered» (video_player لا يعرض bufferedBefore كـ value مستقر للاعتماد عليه بصريًا).

## 4) ملء الشاشة
- يفتح `FullScreenVideoPlayer` بنفس المتحكم (لا إعادة initialize تحسسي — يستدعي نفس Future).
- نسبة العرض = `AspectRatio(controller.value.aspectRatio)` — لا تشويه.
- شريط علوي: عودة + «الفيديو كامل الشاشة» + Spacer.
- تنقل مزدوج النقر: يمين/يسار ±10s — RTL-agnostic عمداً.
- شريط تقدم + سرعة تشغيل + كتم + إغلاق صريح — كلها مهيّأة بنفس جودة البطاقة.
- زر النظام للخلف يرجع — `Navigator.pop` — والمتحكم يستأنف ما كان عليه في البطاقة (لا إعادة تشغيل).

## 5) الصوت والسياسة
- سياسة التشغيل التلقائي محلية (SharedPreferences: off/online/wifi)، الافتراضي off — لا يشتغل شيء بلا إذن.
- كتم/إلغاء مع حفظ `_resumeVolume` — يبقى بعد الدخول/الخروج من ملء الشاشة (نفس المتحكم).
- `MediaPlaybackManager.activate` قبل التشغيل؛ `deactivate` عند الإيقاف — لا يتداخل صوتان.

## 6) متبقٍّ (لا يُخفى)
- لا إعادة إنشاء للمتحكم عند تنقل المستخدم للتفاصيل والعودة — المتحكم يبقى في حالة البطاقة؛ إن انتهى في التفاصيل العودة تُظهر الحالة كما هي — هذا قرار مقصود (لا جلسة متعارضة)، لكنه يعني أن «مزامنة الموضع» ليست ثمة حاجة إليها.
- لا اختبار widget/integration — يتطلب جهازًا.
- `FullScreenVideoPlayer._initializeFuture` يستدعي `controller.initialize()` مرة ثانية — رخيصة (video_player يعيد نفس الـ Future) لكنها ليست صفر-تكلفة — موثق كما هو مقصود.
- لم تُراجع سياسة `SystemChrome` بعد الخروج في كل السيناريوهات (edgeToEdge بعد dispose).
