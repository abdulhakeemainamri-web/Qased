# POETRY_MATCHING_AUDIT.md — تدقيق منظومة المجاراة الشعرية قبل التنفيذ

**التاريخ:** 2026-12-27 · **الفرع:** `arena/662d2c86-qased` · **الطريقة:** فحص فعلي للكود (لا افتراضات من المواصفة) — المراجع بالمسار + خط الدفق كاملًا من الإنشاء إلى العرض والتفاعل.

## 1. الوضع الحالي للمنشورات (القصيدة كنموذج تشغيلي)

| الطبقة | الموجود | المسار |
|---|---|---|
| النموذج | `PoemModel` (عنوان/محتوى/نوع/وسائط/وسوم/عدّادات/isLiked/isSaved/syncStatus) | `lib/core/models/poem_model.dart` |
| قاعدة محلية | Drift: `Poems` + `PoemMedia` + `Drafts` + `SyncQueue` + `Notifications`… (22 جدولًا)؛ `schemaVersion=2`؛ استراتيجية موثقة `QasedMigration` (onCreate/منقحة بـ `if (from<N)`/`beforeOpen`) | `lib/core/database/` |
| التوليد | `app_database.g.dart` (19873 سطرًا) **محفوظ في المستودع**؛ إضافة جداول drift جديدة تتطلب `build_runner` على جهاز يفعّله | — |
| التخزين الدائم | `qased_media` عبر `MediaStorageService.importFile` (نسخة دائمة قبل أي رفع؛ idempotent؛ دلالات kind: image/video/audio/thumbnail) | `lib/core/services/media_storage_service.dart` |
| الرفع | `StorageUploadService` (Dio streaming + تقدم + مسارات ثابتة + x-upsert؛ روابط موقّعة 10 سنوات) + `MediaUploadManager` (claim شرطي/استرداد عالق/SHA-256 dedupe/`queueSummary`/`retryAll`) | `lib/core/services/`, `lib/core/data/sync/media_upload_manager.dart` |
| المزامنة | Local-First: حفظ محلي → `sync_queue` (entityType='poem'، payload=`toSyncJson`) → `SyncManager` عند الاتصال؛ payload الصور يدمج من `poem_media` | `lib/core/data/sync/sync_handlers.dart`, `poems_local_data_source.dart` |
| المسودة | `Drafts` محليًا بالكامل (Local-First، `syncStatus=local_only`)؛ UI الحفظ/الاستعادة في شاشة إنشاء المنشور | `drafts_local_data_source.dart`, `create_poem_screen.dart` |
| العرض | `PostCard` (تغذية) → `PoemDetailsScreen` (تفاصيل: AppBar تدرّج/محتوى/تفاعل/تعليقات/سحب للأسفل) — lazy players + بحث محلي + حفظ | `lib/features/poem_details/poem_details_screen.dart` |
| التفاعلات | `InteractionsProvider` (like/save/comment/share/view) → `SocialLocalDataSource` + sync_queue (تضمين payloads) → الواجهة تقرأ `isLiked` من القاعدة | `lib/core/providers/interactions_provider.dart` |
| الإشعارات | محليًا عبر `NotificationsLocalDataSource` + سحب server-authored؛ **لا يوجد مسار إنشاء من العميل لإشعار مستخدم آخر** (server-generated فقط؛ لا triggers في الهجرات) | `notifications_repository.dart` |
| الملف الشخصي | خلاصة (`watchPoetPoems`) + إحصائيات + تدفقات | `features/profile/profile_screen.dart` |
| البحث | `PoemsLocalDataSource.search` (محتوى/عنوان) + سجل `SearchHistory` | `poems_local_data_source.dart`, `search_screen.dart` |
| إدارة المالك | `PoemManagementService` (isOwner/openEdit/confirmAndDelete) | `lib/core/services/poem_management_service.dart` |
| تكامل العلاقات | **لا يوجد أي نموذج علاقة بين قصيدتين** — هذا هو الغائب الجوهري | — |

## 2. ما يمكن إعادة استخدامه (بلا تكرار)
- **القصيدة** نفسها كوعاء للنص/الوسائط — المجاراة **قصيدة مستقلة** (ملكية نصوص محفوظة؛ لا خلط أبيات).
- كامل خط النشر Local-First (createPoem → updatePoem → sync_queue → drain) — المجاراة ترث Offline/إعادة المحاولة/الاسترداد **دون كود جديد**.
- `PostCard`/`PoemDetailsScreen`/الاكتشاف/التعليقات/الإعجاب/الحفظ/المشاركة/العدّادات **كما هي**.
- `PoemManagementService` (تعديل/حذف جوابية بمنطق المالك نفسه).
- `Drafts` للمسودة (بتمييز عبر `poemType='match'` + حمولة meta في `mediaPath` — دون ترحيل).
- نظام المسموحات الحالي (ownership via poetId) — لا جديد.
- `Notifications` محليًا — للقراءة فقط في المجاراة (لا مسار إنشاء عابر للأجهزة — موثق كقيد).

## 3. الفجوات (ما لا يوجد اليوم)
| # | الفجوة | الأثر |
|---|---|---|
| G1 | لا نموذج يعبِّر عن «جوابية لـ»: original_poem_id / matching_kind / declared meter/rhyme/rawi | استحالة أي علاقة |
| G2 | لا واجهة إنشاء مستقلة (زر عام + شارة) | تجربة شكلية — محظورة في المواصفة |
| G3 | لا عرض للعلاقة بصريًا (بطاقة الأصل ← المجاراة) | استعصاء تصفح العالم الشعري |
| G4 | لا أقسام «مجارَياتي» / «قصائدي التي جُوريت» في الملف | غياب أرشيف |
| G5 | لا شارات/تصنيف «مجاريات» في البحث | اكتشاف ناقص |
| G6 | لا مسار إشعار «أنشأ مجاراة لقصيدتك» — الإشعارات server-authored بلا إنشاء من العميل | يجب التصميم الآن أو توثيقه كقادم |
| G7 | لا مزامنة للرابط قصيدة↔أشقها مع السحابة (يتطلب جدولًا خادميًا + معالج مزامنة) | المحتوى يُزامن، «العلاقة» تخص هذا الجهاز فقط الآن |
| G8 | لا تحليل عروضي — **ولا أصل بيانات لكسر/بحر القصيدة الأصلية** (`poems` لا تحمل meter/rawi) | التحليل الحقيقي غير متاح محليًا إلا عبر **مقارنة معلنات الشاعر** (meter/rawi تُسأل للمستخدم) — وأي نتيجة آنية يجب أن تُوسَم بوصفها مقارنة معلنات لا حكمًا |
| G9 | `PostCard` بلا دعم «محتوى ردّ على قصيدة» بصريًا (يتطلب مؤشر علاقة) — الحل: بطاقة جديدة/شارة من مصدر العلاقة فوق البطاقة المشتركة |
| G10 | Pagination للمجاريات — القوائم الحالية ترجع الكل (limit افتراضي) — يكفي حد معقول مع `Limit` explicit |

## 4. قيود بيئة التنفيذ (صراحة)
1. لا Flutter/Dart محليًا في بيئة التدقيق — **التحقق (analyze/test/run) على جهاز المستخدم فقط**.
2. `app_database.g.dart` محفوظ؛ **إضافة جدول drift تتطلب build_runner على جهاز المستخدم** — لذا التصميم المحلي لـG1 يعتمد **جدول خام (raw SQL) مُدار عبر `customStatement/customSelect`** بإنشاء `IF NOT EXISTS` في `beforeOpen`: يعمل الآن دون توليد كود، ولا يكسر جداول drift، وقابل للترقية لاحقًا لجدول drift بخطة ترحيل موثقة.
3. الهجرة السحابية `0006_poetic_replies.sql` تُكتب في المستودع لكن **لا يمكن تطبيقها من هنا** (لا اتصال/CLI) — المحتوى نفسه يُزامن طبيعيًا؛ مزامنة **الرابط** تشترط تطبيق الهجرة + معالج مزامنة لاحق (موثق، ليس في هذا النطاق).

## 5. استراتيجية الاستغلال (لا نظام موازٍ)
```
القصيدة الأصلية (poems)          المجاراة (poems)
        │                               │
        └───────────┐     ┌─────────────┘
                    ▼     ▼
        poetic_replies (raw، محلي الآن)
        poem_id → poems.id (ON DELETE CASCADE للرابط فقط؛
                            حذف القصيدة الأصلية ≠ حذف الجوابية — تبقى قصيدة مستقلة بلا رابط)
```
- المجاراة **قصيدة كاملة**: تعديلها/حذفها/إعجابها/تعليقها/حفظها/مشاركتها بمنطق المالك الحالي بلا نسخ منطق.
- `isMatch == وجود صف رابط` — لا علم في `poems` ⇒ **لا تلوث لـsync/payload/migration**.
- العداد `repliesCount` = `SELECT COUNT(*) WHERE original_poem_id=?` — لا عمود مكرر يتعارض.

## 6. المخاطر والتبعيات
| الخطر | التخفيف |
|---|---|
| حذف الأصل أثناء عرض الجوابية | الرابط يتلاشى (CASCADE)؛ البطاقة تعرض حالة «القصيدة الأصلية لم تعد متاحة» بدل الانهيار |
| ازدواجية ظهور الجوابية في البحث/الخلاصة (كقصيدة عادية + رد) | مطلوب — هي قصيدة مستقلة في الواقع؛ تُميَّز بشارة فقط |
| إشعار مزعج للأصلي | لن يُنشأ أي إشعار من العميل هذا (G6) — توثيق فقط |
| جدول خام بدون drift | مقبول وموثق (سابقة raw SQL: `db.customUpdate` للعدادات موجود)؛ يُغطى بـUI empty/error states + اختبارات منطقية خالصة؛ الترقية الموثقة لاحقًا |
| ترتيب الحذف عند حذف الأصل | CASCADE للرابط فقط (النص يبقى ملك صاحبه) |
| فشل المزامنة للرابط سحابيًا | الفشل يؤثر على **اكتشاف العلاقة عبر الأجهزة** فقط — المحتوى يصل؛ لا تلف بيانات |

## 7. خطة التنفيذ (مراحل)
1. **التدقيق** (هذا الملف) ✅
2. **التصميم** (`POETRY_MATCHING_DESIGN.md`) — دورة الحياة + الشاشات + حالات الواجهة + الصلاحيات ✅
3. **التنفيذ الأساسي**: `PoetryReplyModel` + `PoetryMatchService` (جدول خام + استعلامات) + شاشة الإنشاء (`PoetryMatchComposerScreen`) + نشر (`createPoem` كالمعتاد) + ربط (`poetic_replies`) + استجابة «جارِ هذه القصيدة» في التفاصيل + بطاقة مرجع الأصل + قسم «مجاريات هذه القصيدة» + حارس التكرار المنطقي (لا رابط مكرر poem_id)
4. **العرض والتفاعل**: بطاقة `PoetryReplyCard` + قسم التفاصيل + الملف الشخصي (مجارياتي / قصائدي التي جُوريت) + شارة «مجاراة» في البحث + استخدام مسارات التفاعل الحالية كما هي (لا كود تفاعل جديد)
5. **المتقدم**: مقارنة المعلنات (بحر/قافية/روي) كـ«مقارنة معلنات الشاعر» لا حكمًا تحليليًا فعليًا (موسوم بذلك) + توثيق التحديات كخارطة طريق (لا تُنفذ الآن) + لا تحليل وهمي
6. **الاختبار**: اختبارات Unit خالصة للمنطق (payload/mapper/compare) — التحقق الكامل على الجهاز بعد `flutter pub get` + build
7. **التقرير النهائي** (`POETRY_MATCHING_IMPLEMENTATION_REPORT.md`)

## 8. الملفات المتوقع تعديلها/إنشاؤها
**جديدة:** `core/models/poetry_match_model.dart` · `core/services/poetry_match_service.dart` · `features/poetry_matching/poetry_match_composer_screen.dart` · `features/poetry_matching/widgets/{original_poem_reference_card,poetry_reply_card,poetry_replies_section}.dart` · `supabase/migrations/20261227000006_poetic_replies.sql` · `test/poetry_matching/poetry_match_logic_test.dart` · `docs/poetry-matching/*`.
**معدلة:** `poem_details_screen.dart` (زر + مرجع + قسم) · `profile_screen.dart` (قسمان) · `search_screen.dart` (شارة) · `supabase/README.md` (0006).

## 9. ما لن يُنفذ هذا الإصدار وسببه
- تحليلات عروضية «حقيقية» (بحر/روي من النص): لا مصدر بيانات للأصلي + استحالة التحقق آليًا بموثوقية — **سيُعرض فقط «مقارنة معلنات الشاعر» إن أدخلها المستخدم**، موسومة دائمًا باحتماليتها.
- مزامنة الرابط سحابيًا + إشعارات عابرة الأجهزة للإنشاء: يتطلب جدولًا خادميًا + دالة/Trigger — يُكتب كـ0006 + موثق كخطوة مالك (لا يمكن تطبيقها من هنا).
- سلاسل المجاريات/التحديات: معمارية قابلة للتوسع (`match_kind`, `challenge_id` عمود مستقبلي في 0006) دون بناء واجهات مسابقات الآن.

---

## 10. ملحق ما بعد التنفيذ (2026-12-27)
- المرحلة ٣ و٤ نُفّذتا برمجيًا (راجع `POETRY_MATCHING_IMPLEMENTATION_REPORT.md` و`POETRY_MATCHING_DESIGN.md` ملحق أ).
- **G6 (الإشعار) أُغلق جزئيًا**: 0006 مكتوب (جدول خادمي + RLS + trigger «مجاراة جديدة» بنوع `system`) — التطبيق بيد المالك؛ قبله لا إشعارات للمالك — مقصود.
- **G4 (المزامنة) ما زال مفتوحًا** بقرار: المحلي يعمل كاملًا؛ الجهاز الثاني يرى الجوابية قصيدة عادية بلا رباط — موثق.
- الفجوات G1/G2/G3/G5/G7/G8/G9/G10: أُغلقت برمجيًا أو أُعيد توثيقها كمؤجلة (انظر التقرير §5).
