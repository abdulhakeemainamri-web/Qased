# VIDEO_PLAYBACK_ROOT_CAUSE_AUDIT — تدقيق جذري لمنظومة الفيديو (Home ↔ Details)

**الفرع:** `arena/662d2c86-qased` · **التاريخ:** 2026-12-26 · **النطاق:** اختيار الفيديو ← النشر ← التغذية ← التشغيل ← التفاصيل.
**المنهج:** قراءة فعلية لكل ملف مسؤول؛ ربط كل سبب بملفه. **لا توجد ثوابت مثبتة تشغيليًا — لا يوجد Dart/Flutter SDK في بيئة العمل؛ التحقق النهائي على جهاز المشروع.**

> هذا التقرير يحل محل التخمين، لا يلغيه: حيث لا يمكن إثبات سلوك وقت التشغيل يُقال ذلك صراحة.

---

## 1. الخلاصة التنفيذية — الأسباب الجذرية المثبتة (مرتبة بالخطورة)

| # | السبب الجذري | الدليل (ملف/سطر) | الأثر | الحالة بعد جولة الإصلاح هذه |
|---|---|---|---|---|
| RC-1 | `watchFeed` تُنشأ **مرة واحدة في initState** — أُصلحت مسبقًا (v3) وليست السبب الحالي | `home_screen.dart` `_mainFeedStream`/`late final` سابقًا + تعليق «_feedStream مخزّن مرة واحدة» | كان يفكك البطاقة أثناء initialize ⇒ «الفيديو لا يعمل» | مُصلح سابقًا؛ بقي الخلل أدناه |
| RC-2 | **سطح المصغرة في Home لا يملك GestureDetector** — النقر «على الفيديو» (الصورة/الفراغات) يسقط على `AppCard.onTap` ⇒ الانتقال لصفحة التفاصيل | `video_player_widget.dart` `_buildPlaceholder` (Stack بلا Gesture) ← `post_card.dart` `build` يُغلّف الكل بـ`AppCard(onTap: _openDetails)` | «عند النقر على الفيديو لا يبدأ التشغيل» — ينتقل فقط | **مُصلح الآن** — السطح كاملًا يمتص النقر ويبدأ التشغيل؛ التفاصيل تُفتح من مناطق مستقلة فقط |
| RC-3 | **النسبة (Aspect Ratio) لا تسافر فوق الجهاز المحلي أبدًا**: `poem_media_meta` جدول خام محلي كُتب فقط عند النشر على نفس الجهاز، ولا يوجد عمود خادم | `poems_local_data_source.dart` `_applyVideoMediaMeta`/`attachVideoMediaMeta` ← `supabase_row_mappers.dart` `poemToRow` (لا يرسل `video_aspect_ratio`) | كل فيديو مسحوب من السحابة/أي جهاز آخر ⇒ fallback 16/9 **بغض النظر عن نسبته** — «أبعاد موحدة مفروضة» | **مُصلح الآن** (migration 0008 + round-trip نموذج/خرائط + دفع عند النشر وعند الرفع المؤجل) |
| RC-4 | **حاوية الاستعداد (placeholder) 16/9 دائمًا للفيديو دون نسبة** ولم تُرسل النسبة مع المنشورات المحفوظة سابقًا | `video_player_widget.dart` `_placeholderRatio = 16/9` — لا بيانات حتى initialize | قفزة أبعاد / نسبة خاطئة للمحتوى القديم | قديم يبقى 16/9 حتى التهيئة الأولى — غير قابل للإصلاح بلا بيانات؛ يعالَج تدريجيًا عبر RC-3 للمستقبل |
| RC-5 | **المصغرة: إطار 0** يُختار دائمًا في `generateThumbnail` — كثير من التسجيلات تبدأ بإطار أسود ⇒ غلاف أسود | `video_compression_service.dart` `generateThumbnail` | «المصغرة سوداء/فارغة» | **مُصلح الآن** (أخذ عينة عند ~15% من المدة بحد أدنى 500ms وأقصى 3000ms؛ quality 65) |
| RC-6 | **المصغر عبر الرفع المؤجل لا يصل الخادم أبدًا**: `_attachUrlToPoem('thumbnail')` كان `column == null` ⇒ `return` مبكر بلا لمس القصيدة ولا حمولة مزامنة | `media_upload_manager.dart` `_attachUrlToPoem` | فيديو يُرفع مؤجلًا ⇒ بلا مصغر سحابية على أي جهاز (والأجهزة الأخرى تعرض الأيقونة) | **مُصلح الآن** — المصغر يلمس صف القصيدة ويُحقن في حمولة المزامنة (`video_thumbnail`) |
| RC-7 | **أبعاد الفيديو لا تسافر مع الرفع المؤجل** — الحمولة لم تكن تحمل النسبة/الأبعاد (جدول drift الخام لا يعبر JSON) | `media_upload_manager.dart` `_attachUrlToPoem` + `entity_mappers.dart` `toSyncJson` | نفس أثر RC-3 للنشر دون اتصال | **مُصلح الآن** — حقن من `poem_media_meta` في الحمولة (ratio/width/height/duration) + round-trip منJson |
| RC-8 | **عاصفة `seekTo` أثناء سحب المؤشر**: `Slider.onChanged` يستدعي `controller.seekTo` لكل حدث تحريك | `video_player_widget.dart` (Slider) — نسختان (بطاقة + ملء الشاشة) | مؤشر يهتز/يقفز، seek متكرر أثناء السحب | **مُصلح الآن** — حالة سحب محلية؛ seek واحد عند `onChangeEnd` |
| RC-9 | **`BoxFit.cover` على البوستر** مع صندوق 16/9 لمحتوى قديم النسبة ⇒ قص الأطراف | `video_player_widget.dart` `_poster` | «المصغرة مقصوصة» | **مُصلح الآن** — `BoxFit.contain` (لا قص ولا تشويه؛ فراغات scrim مقبولة) |
| RC-10 | **صفحة التفاصيل أفضل حالًا فقط لأن `lazy: false`**: initialize فورًا ⇒ لا توجد «صورة ثابتة لا تعمل» — وهذه ليست دلالة على صحة المسار | `poem_details_screen.dart` 714: `VideoPlayerWidget(... lazy: false ...)` | اختلاف السلوك Home ↔ Details لنفس المكوّن | موحّد الخيارات — نفس المكوّن، نسبة ومعالجة موحدة |

### ما هو **ليس** السبب (دحض صريح)
- ليس «خطأ في Supabase Storage URL» — الرابط نفسه يعمل في التفاصيل (lazy: false) ⇒ الرابط صالح؛ الاختلاف كان في **منى/أين يُهيأ المتحكم وأين يذهب نقر المستخدم**.
- ليس «انقطاع في نموذج PoemModel» — الحقل `videoAspectRatio` كان موجودًا ومُستهلَكًا.
- ليس «خطأ Gradle/بت بناء» — لا يمكن تفعيل هذا الادعاء دون SDK محلي؛ لم يُثبت ولا يُفترض.

---

## 2. الفرق Home ↔ Details (تشخيص الفارق الحقيقي)

| المحور | Home | Details | النتيجة |
|---|---|---|---|
| `lazy` | true (default) | false | المنزل لا يُهيئ المتحكم حتى يلمسه المستخدم — لا مشكلة بحد ذاته |
| `autoplay` | `index == 0` + سياسة المستخدم (افتراضيًا «off») | لا تُمرَّر | Home لا يبدأ وحده (مقصود حسب السياسة) |
| نقر سطح الصورة المصغرة | **يسقط على AppCard ← تفاصيل** (قبل الإصلاح) | داخل `FadeInUp` بلا زر بطاقة ⇒ المشغّل يستهلك | Home «لا يعمل» — وهو يفتح التفاصيل فعلًا |
| نسبة العرض قبلinitialize | 16/9 | 16/9 | كلاهما يعتمد التخزين — يفتقر للبيانات عبر الأجهزة (RC-3) |
| بنية المشغّل | نفس `VideoPlayerWidget` | نفس المكوّن | **نظام تشغيل واحد** — توحيد موجود فعلًا بالتصميم |

## 3. إدارة المشغلات ودورة الحياة (الوضع الحالي بعد جولة الإصلاح)
- `MediaPlaybackManager` — لا يسمح بتشغيل صوت متداخل؛ المشغّل الجديد يوقف السابق (تسجيل في `initState`/`dispose`).
- عند الخلفية/القفل — متوقف (paused/inactive/hidden).
- `FullScreenVideoPlayer` يشارك نفس المتحكم (لا تهيئة مزدوجة) — نسبة `AspectRatio(controller.value.aspectRatio)` صريحة.
- لا تجديد للمتحكم عند كل `setState` — المتحكم يُنشأ فقط عند الضغط (lazy) أو عند الدخول للتفاصيل.
- **متبقٍّ (موثق):** لا توجد مراقبة Visibility بالتمرير — متعمد استنادًا لسياسة «الأولوية للضغط»؛ التشغيل التلقائي رهن الإعداد الصريح.

## 4. مشاكل لا يجوز تأكيدها دون جهاز
1. سلوك `video_compress` مع Rotation Metadata على أجهزة حقيقية (القراءة تعتمد `orientation` من الحزمة؛ التعامل الحسابي موجود في `VideoMediaInfo.effectiveAspectRatio` و`toSyncJson`).
2. عدالة التقارب في seek على HLS/متموضعات غير مفتاحية.
3. ضغط H.264/H.265 المتعدد — `video_compress` يجب أن يتكفل به؛ بلا تحقق ميداني لا تُثبَت النتيجة.

## 5. ملفات مسؤولة (للمحاسبة)
- العرض/التشغيل: `lib/core/widgets/video_player_widget.dart`، `lib/core/widgets/post_card.dart`، `lib/features/home/home_screen.dart`
- البيانات: `lib/core/data/mappers/{supabase_row_mappers,entity_mappers}.dart`، `lib/core/data/datasources/local/poems_local_data_source.dart`
- خط المعالجة: `lib/core/services/video_compression_service.dart`، `lib/features/create_poem/video_pre_publish_screen.dart`، `lib/features/create_poem/create_poem_screen.dart`
- التأجيل/المزامنة: `lib/core/data/sync/media_upload_manager.dart`، `lib/core/data/sync/sync_handlers.dart`
- النموذج: `lib/core/models/poem_model.dart`
- الخادم: `supabase/migrations/20261228000008_video_media_meta.sql` (**غير مطبّقة**)
