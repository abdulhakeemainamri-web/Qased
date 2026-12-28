# MEDIA_AND_PROFILE_CURRENT_STATE_AUDIT.md — تدقيق الوسائط والملف الشخصي

**التطبيق:** اتحاد الشعراء (Qased) · **التاريخ:** 2026-12-26 · **الفرع:** `arena/662d2c86-qased`
**المنهج:** فحص فعلي للبنية (قراءة الكود + grep + تتبع مسار البيانات واجهة ← Provider ← Repository ← DataSource ← DB/Storage). لا افتراضات بلا دليل من الكود نفسه.

---

## 1. خارطة مسار الوسائط (كما كانت قبل هذا التطوير)

```
اختيار (image_picker / video_selection_service / audio_recording_service)
        │  ملف في كاش المنتقي المؤقت (cache/gallery tmp)
        ▼
معاينة (create_poem_screen / edit_poem_screen)  ← نجاح المعاينة ≠ استمرارية الملف
        ▼
إنشاء المنشور (Local-First: حفظ مسودة/صف قصيدة في SQLite + طابور مزامنة)
        ▼
رفع فوري للسحابة (Dio + تقدم حقيقي → Supabase Storage `poems-media`)
   │  عند الفشل: media_upload_manager.enqueue (صف poem_media pending) ✅ كانت موجودة
        ▼
مزامنة البيانات (sync_manager + طابور، ارتباط بـ Connectivity)
        ▼
استرجاع وعرض: Cards / تفاصيل / بروفايل ← CachedNetworkImage(url سحابي فقط) ❌
        ▼
تشغيل: VideoPlayerController.networkUrl / Audioplayers UrlSource ❌ شبكي فقط
        ▼
مشاركة: ShareService (محلي مباشر، سحابي ≤50MB مؤقت)
```

### نقاط الفشل المؤكدة (بالدليل من الكود قبل الإصلاح)

| # | المشكلة | الدليل | الأثر |
|---|---------|--------|-------|
| 1 | مشغلات ومعرض شبكيّون فقط — أي مرجع غير `http` لا يُعرض ولا يُشغَّل | `video_player_widget.dart` كان `VideoPlayerController.networkUrl` دائمًا؛ `audio_player_widget.dart` كان `UrlSource` دائمًا؛ `post_media_gallery.dart` كان `CachedNetworkImage` دائمًا | وسائط محلية بعد إعادة التشغيل = شاشة سوداء/خطأ |
| 2 | اختيار الملفات يحتفظ بمسارات كاش مؤقتة للمنتقي | `create_poem_screen.dart` (قبل الإصلاح) كان `File(xFile.path)` في `_imageFiles`/`_selectedVideoFile`؛ idem للتعديل | ملف يُمسح عند إعادة التشغيل ⇒ فشل الحفظ/المزامنة لاحقًا |
| 3 | `ImageHelper.getImageProvider/isValidImageUrl/buildNetworkImage` ترفض كل ما لا يبدأ بـ `http` | `image_helper.dart` قبل الإصلاح | مسارات محلية لا تُعرض أبدًا |
| 4 | `UserModel.getValidAvatarUrl()` يعيد `https://i.pravatar.cc/150?img=12` عند غياب/فساد الصورة | `user_model.dart` (وأيضًا `poem_model.dart` و`poem_source.dart`) | **صورة موحّدة لكل المستخدمين** تظهر مكان الصورة الحقيقية |
| 5 | `uploadProfilePhoto(file, userId)` تجاهل `userId` وكتب `profile/avatar.jpg` ثابتًا مع `x-upsert` | `storage_upload_service.dart` | **كل مستخدم يرفع صورته يستولي على صورة الجميع** |
| 6 | المحول السحابي يمرّر المسارات المحلية كما هي في payloads (poem/user) | `supabase_row_mappers.dart` قبل الإصلاح | مسارات جهاز محلية تصل عمود `avatar`/`video_url` على الخادم — يفسد حسابات الأجهزة الأخرى |
| 7 | `_applyLocalSingletons`/`_imagesByPoem` غائبة: صور localPath pending لا تُقرأ | `poems_local_data_source.dart` قبل الإصلاح كان يقرأ `uploaded+remoteUrl` فقط | لا عرض لصور منشورة دون اتصال حتى بعد نجاح/تعليق الرفع محليًا |
| 8 | تفاصيل القصيدة: **لا قسم صور أصلًا**؛ زر التعليق `onTap: () {}`؛ رأس بلا متابعة | `poem_details_screen.dart` | متطلبات المحور 2 لا تتحقق؛ زر شكلي |
| 9 | بروفايل: تبويبا «المحفوظات»/«الإعجابات» يعرضان `_buildEmptyState` دائمًا؛ `isFollowing=false` دائمًا ولا تُحمَّل؛ قائمة قصائد المستخدم **لا تُعبأ أبدًا** (`userPoems` غير مستخدمة) | `profile_screen.dart` قبل الإصلاح | تبويبات شكلية، عدّادات/متابعة/قوائم غير حقيقية |
| 10 | بروفايل: stream المستخدم يُنشأ في `build` فيعيد الاشتراك (ومعه `refreshUser` سحابي) مع كل setState | `profile_screen.dart` | استعلامات سحابية مكررة + إعادة بناء لا تنتهي عمليًا |
| 11 | إحصاءات البروفايل تقرأ أعمدة denormalized (`poems_count`/`followers_count`) لا تُحدَّث محليًا عند النشر/المتابعة ⇒ دائمًا 0 أو قديمة | `user_model.dart`/`profile_screen.dart` | أرقام وهمية تخالف «لا أرقام ثابتة» |
| 12 | تعديل البروفايل دون اتصال = رسالة «احتفظ بالقديمة» مع إبقاء الصورة **القديمة**؛ رفع الصورة فقط عند توفر الاتصال من الواجهة؛ لا التقاط عند عودة الاتصال | `edit_profile_screen.dart`/`auth_provider.dart` (`_onConnectivityChanged` كانت تضبط علمًا فقط) | الصورة الجديدة تُفقد عند الحفظ دون اتصال |
| 13 | `getValidAvatarUrl` في `comment_model` وايضًا يعيد pravatar | `comment_model.dart` | التعليقات بصورة stock موحدة |
| 14 | `sync_queue` يدمج نفس (entity+operation) pending — جيد — لكن payload إصدار الوسائط المحلية كان قد يصل للخادم عبر `poemToRow.images` (لم يكن مُرشّحًا http-only) | `supabase_row_mappers.dart` + `entity_mappers.toSyncJson` | روابط/مسارات خاطئة للخادم |
| 15 | `upsertFromPull` يحترم `syncStatus != synced` (يسجل تعارض ولا يدعس المحلي) — نقطة قوة موجودة يجب الإبقاء عليها | `users_local_data_source.dart` | سياسة التعارض قائمة ومفيدة (تُوثَّق في MEDIA_SYNC_STRATEGY) |

### نقاط قوة مؤكدة يجب عدم كسرها
- بنية Local-First حقيقية: SQLite (Drift) + `poems_local_data_source` + طوابير `sync_queue` مع دمج نفس (الكيان،العملية) الـpending.
- `media_upload_manager` مكتمل هندسيًا: pending→uploading→uploaded/failed، حد 20 لكل تصريف، استرداد صف `uploading` عالق >5د، إلغاء بمفتاح (قصيدة،نوع،مسار)، `_attachUrlToPoem` يدمج صور poem_media في payload التحديث.
- `poems_repository`: `watchPoetPoems` + بث من SQLite + `refreshPoetPoems` best-effort.
- استمرارية الصور عبر `poem_media` (media_type='image', upload_status) مع `savePoem`/`applyRemotePoem` — دون `schemaVersion` جديد.
- `usersRepository.watchUser` StreamBuilder للبث المحلي المستمر.
- `share_service`: محلي مباشر / سحابي مؤقت ≤50MB / عدّادات بعد نجاح فقط.
- `upsertFromPull` سياسة تعارض محافظة (محلي معلّق لا يدعسه السحب).

---

## 2. ما أُصلح فعلًا في هذا التطوير (قبل كتابة هذا التقرير)

| البند | الإصلاح | المسار |
|-------|---------|--------|
| 1,3 | مشغّلات ومعرض محلية: اختيار مصدر التشغيل بـ `MediaStorageService.classifyRef` (شبكة→Network/UrlSource؛ مسار محلي دائم→File/DeviceFileSource؛ معرض صور `Image.file` مع حالة خطأ للملف المفقود) | `video_player_widget.dart`, `audio_player_widget.dart`, `post_media_gallery.dart`, `image_helper.dart` |
| 2 | خدمة جديدة `MediaStorageService`: نسخ دائم إلى `qased_media/{user}/{poem|imports}/{kind}/` + تنظيم حسب المستخدم/المنشور/النوع + `classifyRef`/`stripFileScheme`/فحص وجود محلي + لا نسخ عند تعذر النسخ (احتياط آمن) | `media_storage_service.dart` (جديد) |
| 2 | الاختيار أصبح `importFile` في: صور الإنشاء والتعديل، فيديو الإنشاء والتعديل (ما بعد الضغط)، صوت التسجيل، صورة البروفايل | `create_poem_screen.dart`, `edit_poem_screen.dart`, `edit_profile_screen.dart` |
| 4,13 | إزالة pravatar كليًا من النماذج الثلاثة + `poem_source` — الغائب = أحرف افتتاحية عبر ودجت موحد `UserAvatar` (صورة حقيقية محلية/سحابية، وإلا أحرف؛ مفتاح كاش (مستخدم،مرجع) لمنع صورة مستخدم آخر من إعادة التدوير) | `user_model.dart`, `poem_model.dart`, `comment_model.dart`, `poem_source.dart`, `user_avatar.dart` (جديد), كل مواضع الأفاتار (post_card, user_card, comments, details, profile, edit profile, search, notifications, composer) |
| 5 | مسار الرفع `profile/{userId}/avatar.{ext}` باسم ثابت — لا مشاركة بين المستخدمين، وامتداد/Content-Type من الملف الفعلي | `storage_upload_service.dart` |
| 6 | `poemToRow`/`poemUpdateFields`/`toSyncJson`-المصاحب/`userToRow`/`userUpdateFields` ترشح http-only — المسارات المحلية لا تصل السحابة أبدًا، و`userUpdateFields` يحذف الحقل إن لم يكن رابطًا | `supabase_row_mappers.dart`, `entity_mappers.dart` |
| 7 | قراءة الصور تدمج: مرفوع سحابي ← وإلا مسار محلي دائم **موجود فعلًا**؛ وفيديو/صوت: رابط سحابة إن وجد، وإلا أفضل صف poem_media (مرفوع أولًا ثم محلي موجود)؛ حداثة صورة/اسم الشاعر تُقرأ من صف users المحلي وقت كل قراءة | `poems_local_data_source.dart` (`_imagesByPoem`/`_applyLocalSingletons`/`_applyPoetFreshness`) |
| 8 | قسم «معرض الصور (n)» في التفاصيل (PostMediaGallery — يعمل دون اتصال)؛ زر التعليق يركّز حقل التعليق؛ زر متابعة الشاعر (حالة حقيقية من DB + تبديل عبر socialRepository) | `poem_details_screen.dart` |
| 9,11 | تبويبات بروفايل حقيقية: «القصائد» بث من SQLite، «المحفوظات»/«الإعجابات» **للمالك فقط** وتُعبأ من جداول savedPoems/likes عبر `poemsRepository.getSavedPoems/getLikedPoems`؛ `isFollowing` تُحمَّل من DB عند الفتح وتُعاد بعد التبديل؛ إحصاءات من `countByPoet` (جدول poems) و`followersCountOf/followingCountOf` (جدول follows) بمقاسمة الأعلى مع العمود المنسوخ | `profile_screen.dart`, `poems_repository.dart`, `social_repository.dart`, `social_local_data_source.dart`, `poems_local_data_source.dart` |
| 10 | `_userStream` memoized لكل userId — لا إعادة اشتراك ولا `refreshUser` مكرر مع كل rebuild | `profile_screen.dart` |
| 12 | حفظ محلي أولًا (المسار الدائم) ← الصورة تظهر فورًا دون اتصال؛ محاولة رفع عند توفر الاتصال/السحابة؛ عند الفشل تبقى المحلية ولا تُستبدل؛ `_onConnectivityChanged` → عند عودة الاتصال (انتقال offline→online) `_syncPendingAvatar()` ترفع المسار المحلي ثم تعيد `updateProfile(avatar: remoteUrl)` | `edit_profile_screen.dart`, `auth_provider.dart` |
| 14 | http-only في المحولات + `_attachUrlToPoem` يدمج صور poem_media في payload التحديث (السلوك القديم سليم وبقي) | maps/manager |
| — | صورة المستخدم/المتابعة/الإعجابات في تفاصيل/إشعارات/بحث: ودجات موحدة | شاشات متعددة |

---

## 3. ما لم يُنفذ بعد (صراحةً — لا يدّعى اكتماله)

1. **لا Flutter SDK في بيئة العمل الحالية** — `flutter analyze`/`flutter test`/`flutter run` لم تُشغَّل بعد هذا التطوير. التحقق الساكن المنفذ: ماسح أقواس/أقواس مدرك للمساقات والسلاسل/raw strings عبر كل الملفات المعدلة (OK) + مراجعة diff يدوية + تتبع كل مرجع جديد بالاسم (UserAvatar args، MediaStorageService.classifyRef…). الخطوة التالية المطلوبة: سحب الفرع على جهاز المطوّر ثم `flutter analyze` ثم `flutter test` ثم تشغيل التطبيق وعلى جهاز حقيقي/محاكي.
2. **قص/ضبط موضع الصورة الشخصية داخل منتقي الصور** غير مدعوم (`image_picker` بلا crop) — أقصى ما تحقق: `maxWidth/maxHeight:500` + `imageQuality:85` + المعاينة قبل الحفظ. القص الكامل يحتاج `image_cropper` (مرحلة لاحقة موثقة في OFFLINE_MEDIA_DEVELOPMENT_PLAN).
3. **سياسة تعارض الخادم ↔ الجهاز** موجودة آليًا (`upsertFromPull` يحفظ المحلي المعلّق ويسجل تعارضًا) لكن **لا توجد واجهة حل تعارض** — الحالي: العرض للمحلي المعلّق والتأجيل للسحابة. واجهة اختيار المستخدم = مرحلة لاحقة.
4. **تنظيف الملفات اليتيمة** (نسخ مستوردة من قصائد/صور شخصية محذوفة دون مزامنة) — لا يوجد Garbage Collector بعد. قيد الحذف الحالي غير قابل للتلف: لا حذف محلي قبل اكتمال المزامنة — لكن تراكم النسخ المؤقتة ممكن.
5. **مصغّرات فيديو منظومة poem_media** موجودة جزئيًا (VideoCompress.getFileThumbnail عند الضغط) لكن لا تُستهلك في البطاقة بعد — البطاقة تعتمد على نسبة أبعاد الفيديو + شارة مدة.
6. **التطبيق لا يزال يحتاج تطبيق ترحيلتَي 0004/0005** على Supabase الفعلي قبل تفعيل المفاتيح/الصور السحابية.
7. **اختبار A/B حقيقي للمستخدمين** (تسجيل دخول تبديل الحسابات على جهاز) — موثق كخطوات في OFFLINE_TEST_REPORT ويحتاج جهازًا فعليًا.
8. **مزامنة صور البروفايل للأجهزة الأخرى**: الصورة المرفوعة من جهاز تنزل عبر `refreshUser`/السحب على أجهزة أخرى — لكن لا بث فوري؛ أي جهاز ثانٍ يرى الصورة بعد أول سحب أو بعد تحديث البروفايل هناك.

---

## 4. الأولويات المعتمدة في التنفيذ

1. **(P0) موثوقية الوسائط محليًا**: نسخ دائم عند الاختيار، تشغيل محلي في المشغلات، عرض محلي في البطاقة/التفاصيل/البروفايل — **منجزة برمجيًا**، بانتظار التحقق على الجهاز.
2. **(P0) الصورة الشخصية الحقيقية لكل مستخدم**: مسار رفع خاص + ودجت موحد + مفتاح كاش (مستخدم،مرجع) + إزالة كل stock موحد — **منجزة برمجيًا**.
3. **(P0) لا مسارات محلية إلى الخادم**: http-only في المحولات + مزامنة الأفاتار عند عودة الاتصال — **منجزة برمجيًا**.
4. **(P1) بروفايل حقيقي**: إحصاءات من القاعدة، قوائم فعلية، متابعة حقيقية — **منجزة برمجيًا**.
5. **(P1) تفاصيل القصيدة مكتملة**: معرض صور + متابعة + تفاعل بلا أزرار شكلية — **منجزة برمجيًا**.
6. **(P2) تجربة موحّدة وتلميع بصري** — ضمن الثيم v2/البطاقة الموحدة السابقة + لا أزرار شكلية.
7. **(P2) اختبارات موثقة وتشغيل على الجهاز** — الخطوة التالية المطلوبة من المطوّر.
8. **(P3) قص الصورة داخل التطبيق + حل التعارض بواجهة + GC الملفات اليتيمة** — مراحل لاحقة موثقة.

---

## 5. خريطة نقاط الفشل ↔ المعالجة (لكل نقطة فشل محتملة من المهمة)

| نقطة الفشل | قبل | بعد |
|---|---|---|
| فقدان مسار الملف بعد الإغلاق | مسار كاش مؤقت | **مرجع دائم `qased_media/...`** (لا نسخ عند التعطل = المصدر يبقى) |
| حفظ رابط مؤقت بدل مسار دائم | نعم | مسارات المنتقي لا تُحفظ أبدًا — `importFile` شرط مسبق |
| الاعتماد على رابط سحابي دون إنترنت | نعم (شبكي فقط) | المشغل/المعرض/الصورة يختار المصدر بـ`classifyRef` |
| فشل تحميل الصور/فيديو بعد إعادة التشغيل | نعم | `Image.file`/`VideoPlayerController.file` من المسار الدائم؛ عند غياب الملف: حالة خطأ صريحة في المعرض/المشغل |
| استخدامات `file://` غير صحيحة | — | `stripFileScheme` موحدة (Uri.parse().toFilePath) تصلح كل المنافذ |
| عدم توافق صيغ الوسائط | فحوص `MediaLimits` (موجودة) | نفسها + http-only لا تتأثر |
| رفع جزئي/فاشل | `pending→failed` + retry (موجود) | كما هو + الملفات تبقى محلية ولا تُحذف |
| حذف الملف المحلي قبل اكتمال المزامنة | لا يحدث أصلًا (لا حذف) | كما هو + القراءة تتطلب وجود الملف |
| عدم تطابق القاعدة مع الملفات | صور localPath pending بلا قراءة | القراءة تتحقق `File.exists` وتتجاهل المفقود |
| عدم تحديث UI بعد تغيير الصورة | كان لا ينعكس | البث المحلي `watchUser` + memoized stream + مفتاح كاش مختلف |
| صورة افتراضية بدل الحقيقية | pravatar إجباري | **لا صورة افتراضية موحدة أبدًا** — أحرف افتتاحية فقط عند الغياب |
