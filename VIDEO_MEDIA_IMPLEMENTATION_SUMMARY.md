# ملخص التنفيذ — منظومة الفيديو والصور المصغرة والأغلفة

**التاريخ:** 2026-12-29 · **الحالة:** تنفيذ موثق داخل البنية الحالية؛ **لم يُشغَّل على الجهاز**.

## 1) الملفات المُنشأة/المعدلة في هذه الجولة (غير مُختبَر تشغيليًا)
**هذه الجولة (توقعات Windows):**
- `lib/features/create_poem/video_pre_publish_screen.dart` — حالة خطأ تهيئة المعاينة (`_initError` + رسالة عربية + «إعادة المحاولة»؛ `dispose` للمشغّل السابق قبل إعادة التهيئة).

**هذه الجلسات إجمالاً (الفرع مقابل master):**
- الكود الأساسي: `media_dimensions.dart` · `video_compression_service.dart` · `video_thumbnail_service.dart` (إحصائي + compute) · `video_player_widget.dart` (maybeOf للتحليل؛ fitWithin؛ `_displayRatio`) · `post_card.dart` · `post_media_gallery.dart` · `image_helper.dart` · `create_poem_screen.dart` · `edit_poem_screen.dart` · `create_poem/cover_crop_screen.dart` · `video_pre_publish_screen.dart` · `media_storage_service.dart` · `poem_management_service.dart` · `poems_local_data_source.dart` · `media_upload_manager.dart` · `poem_model.dart` · mappers (`entity/supabase_row`) · `poems_repository.dart` (clearUploadedMedia؛ attachThumbnailRow بعد F18).
- حارسة الوسائط: `storage_upload_service` (dialog/رفع) · مخطط: لا ترحيل جديد في هذا الفرع (0005/0008 موجودة في الفرع — **لم تُطبق**).
- التوثيق المُحدّث/المُنشأ: `VIDEO_SYSTEM_FULL_REVIEW_AND_HARDENING.md` §7 (F15–F23 + خريطة) · `VIDEO_SYSTEM_TEST_REPORT.md` §1ز · وملفات هذه الجولة الثمانية.
- إصلاحات analyze (bbf431a): `poems_local_data_source.dart` (deleteDurableIfOurs بدل File) · `image_thumbnail_service.dart`/`video_thumbnail_service.dart` (إسقاط typed_data) · `video_player_widget.dart` (Scrollable.maybeOf).

## 2) الإصلاحات المنفذة — ملخص تشغيلي
- **F15 (حرجة):** drain يرفع غلاف الفيديو المؤجل — لا يضيع «فيديو سحابي بلا غلاف» صامت.
- **F16 (حرجة):** فشل رفع الغلاف يظهر للمستخدم + طابور retry مستقل.
- **F17:** رفع مباشر = صف `uploaded` في poem_media دائمًا.
- **F18:** استبدال كامل للغلاف (صفوف وملفات qased_media).
- **F19:** مسح `video_thumbnail` فقط عند طلب صريح (التبديل البديل الفاشل/إزالة الفيديو) — لا مسح SD صامت أثناء retries.
- **F20:** حذف المنشور يمحو qased_media + كائن التخزين + صفوف poem_media كاملة.
- **F21:** إزالة مصغرات الصور الخلفية من فضاء `thumbnail` لفضاء غلاف الفيديو المفرد.
- **F22:** صور دائمة قبل الرفع (لا منتقى مؤقت).
- **F23 (حرجة):** حذف الكائنات المستبدلة بمسار الكائن — **لا حذف للفيديو الحي بعد أي استبدال**.
- **V5 (هذه الجولة):** فشل تهيئة معاينة الفيديو = رسالة + إعادة محاولة بدل سبينر لا نهائي.

## 3) ماذا يعمل محليًا وماذا لا عبر الأجهزة
- نفس الجهاز: تكتمل السلسلة محليًا (qased_media + poem_media_meta) — المعاينة/الغلاف/العرض بعد النشر صحيحة ضمن القصيدة نفسها.
- عبر الأجهزة: `video_aspect_ratio/width/height` و`poems.video_url` لا تصل إلا بعد 0005+0008 — **قرار المستخدم**؛ بدونهما يُلجأ للمسح المحلي على أي جهاز يعرض نفس المنشور.
- المنشورات القديمة: تُعرض كما هي؛ AR المفقودة تُستنتج من مشغل/بوستر بعد أول تهيئة (قفزة وحيدة) — لا migration.

## 4) ملاحظات متبقية (موثقة، لا تُحل هذه الجلسة)
1. **`attachThumbnailRow` صفر call sites** — محفوظ كAPI بديل (قرار المستخدم معلق).
2. **مخطط تسمية كائنات drain المؤجل** يختلف عن مخطط النشر — توحيد مقترح غير منفذ.
3. **PIXEL/DAR و PAR≠1** — غير مدعوم في video_compress ⇒ حدود عرضية موثقة.
4. **`_applyLocalSingletons`/`_imagesByPoem`** تعمل local-first — سحابية يتطلب poem_media_meta على الخادم (0008).
5. **الاختبارات لم تُشغَّل** على الجهاز؛ بيئة العمل بلا SDK.
6. **الغلاف يُقص بنسبة الفيديو دائمًا** (custom cover) — الإطارات المستخرجة أبعادها = أبعاد الفيديو.
7. `VideoCompressionService.LoggerService` مقابل `AppLogger` — اعتمادان متوازيان قيد الإبقاء (لا توحيد الآن).

## 5) ما يلزم لاعتبار المهمة «مكتملة فعليًا»
1. `flutter pub get && flutter analyze && flutter test test/publishing test/data` على Windows.
2. `flutter run --profile` + بروتوكول الفيديو P1…P13 (`MEDIA_SYSTEM_INTEGRATION_TESTS.md`) — مع فحص: المعاينة، الغلاف، النشر، الاستبدال ×3، وضع الطيران، الحذف، ملء الشاشة.
3. استجابة analyze في حال ظهرت مسائل أخرى (أرسل المخرجات سأصحح).
4. (اختياري بموافقة) تطبيق 0005/0008 على Supabase.
