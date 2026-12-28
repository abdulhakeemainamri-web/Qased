# تقرير التنفيذ — منظومة المتابعة والملفات الشخصية (Follow System v1)

> التاريخ: 2026-12-28 · الفرع: `arena/662d2c86-qased` · القاعدة الإلزامية: **لا حزم جديدة، لا حذف ميزات، لا كسر RTL/الثيمتين.**
> ⚠️ **كل بنود «شُغّل» معلنة صراحة أدناه — لم يُشغَّل أي ثنائي Dart/Flutter في بيئة التنفيذ.**

## 1) ما أُنجز فعلًا في هذه الجولة

### 1.1 Backend / البيانات
| الملف | التغيير | السبب |
|---|---|---|
| `supabase/migrations/20261228000007_follow_integrity_and_notifications.sql` | **جديد**: قيد منع المتابعة الذاتية + تنظيف صفوف الذات + فهرس `notifications_follow_pair_unique` + محفّز `handle_follow_notification()` (SECURITY DEFINER) | البرومبت: إشعار المتابعة كان غير قابل للوصول + لا منع خادمي للذات |
| `lib/core/data/datasources/remote/remote_data_sources.dart` | `RemoteFollowRow` + `fetchFollowList` + `findUserByUsername` + `listPoets` في الواجهات | عقد بيانات للقوائم/الاكتشاف/التفرد |
| `lib/core/data/datasources/remote/supabase_remote_data_sources.dart` | تنفيذ الثلاثة (or-ilike + range + inFilter بلا N+1) | سحب فعلي عبر الأجهزة |
| `.../local/social_local_data_source.dart` | `fetchFollowersPage/fetchFollowingPage` (LIMIT/OFFSET + ترشيح محلي) + `_hydrate` (ترطيب IN واحد) + `myFollowingAmong` + `upsertFollowsFromPull` + حارس «لا متابعة ذات» + **إصلاح unfollow** (لا طابور دون صف محذوف) | القوائم المحلية أولًا + صحة الطابور |
| `.../local/users_local_data_source.dart` | `getPoets(sort, school, limit, offset)` | الاكتشاف دون اتصال |
| `lib/core/data/repositories/social_repository.dart` | رفض متابعة الذات + تفويض صفحتا المتابعون/المتابَعون (سحب→ترطيب→قراءة محلية) | سياسة واحدة عبر/دون إنترنت |
| `lib/core/data/repositories/users_repository.dart` | `isUsernameTaken` (محلي COLLATE-like ثم سحابي best-effort) + `discoverPoets` | تفرد username + اكتشاف حقيقي |
| `lib/core/models/user_model.dart` | حقل `username` اختياري + copyWith/fromJson/toJson | كان موجودًا بالمخططين ومفقودًا من النموذج |
| `lib/core/data/mappers/entity_mappers.dart` + `supabase_row_mappers.dart` | نقل `username` (toCompanion بـ Value.absent إن غاب؛ toModel؛ userFromRow؛ userToRow/userUpdateFields) | لا يُمسح بالاسم الفارغ |
| `lib/core/services/auth_provider.dart` + `auth_service.dart` | تمرير `username` عبر updateProfile→updateUserProfile | نشر تغيير الاسم للخادم |

### 1.2 شاشات وتفاعل
| الملف | التغيير |
|---|---|
| `lib/core/navigation/profile_navigation.dart` | **جديد**: `openProfile(context, userId)` — النقطة المركزية الوحيدة للتنقل للملف؛ المالك بنفس المعرّف → ProfileScreen(مالك)؛ غيره → زائر |
| `lib/features/social/widgets/follow_button.dart` | **جديد**: زر مركزي — حالات (غير مسجّل/ذات/جارٍ/يتابع/لا يتابع) + تفاؤل مع ارتداد + خطأ موضعي — لا يعيد بناء الشاشة |
| `lib/features/social/screens/follows_screen.dart` | **جديد**: شاشة المتابعون/المتابَعون — تبويبان، Pagination (20/صفحة)، بحث مشفّر (350ms)، حالات Loading/Empty/Error، نقر على الهوية → الملف، FollowButton في كل صف،شارة «بيانات الحساب غير متاحة دون إنترنت» لصفوف الهوية المجهولة — بلا أي اسم وهمي |
| `lib/features/profile/profile_screen.dart` | عدّادا المتابعون/المتابَعون صارا قابلين للنقر ويفتحان القائمة المناسبة؛ استبدال `_toggleFollow` اليدوي بـ `FollowButton`؛ مشاركة (ShareService) في الـ AppBar؛ عرض `@username`؛ بطاقة القصيدة تمرر `onAuthorTap` |
| `lib/features/home/home_screen.dart` | `onAuthorTap` على بطاقتي التغذية (openProfile)؛ القائمة الجانبية تُفتح على صفحة الملف لا على التحرير |
| `lib/core/widgets/app_drawer.dart` | أفاتار المالك ودود إلى onOpenProfile (زر وقابلية دلالية) |
| `lib/features/search/search_screen.dart` | نقر نتيجة الشاعر → الملف؛ بطاقة القصيدة `onAuthorTap`؛ **قسم «اكتشف الشعراء»** (تبويبا «حديثو الانضمام/الأنشط» + ترشيح المدرسة الشعرية + نتائج حقيقية + نقر → الملف) في الحالة الفارغة |
| `lib/features/poem_details/poem_details_screen.dart` | نقر الكاتب (الصورة+الاسم) ونقر أسماء المعلقين/أفاتاراتهم → الملف |
| `lib/features/comments/comments_screen.dart` | نقر الأفاتار والاسم في كل تعليق → الملف |
| `lib/features/notifications/notifications_screen.dart` | النقر: `follow`→ملف المرسل؛ `like/comment/mention/share`→`_openPoem(relatedPoemId)` (getPoem محلي ثم push) مع حالات فشل لطيفة — يُعلم كمقروء دائمًا |
| `lib/core/services/notification_service.dart` | ترطيب صورة مُرسِل إشعار المتابعة من **المخزّن المحلي** قبل العرض (بدون N+1 سحابي؛ يغيب ⇒ الأيقونة) — يلبّي شرط «إشعار يحمل actor + صورة» بأفضل صدق ممكن ضمن البيانات الحالية |
| `lib/features/profile/edit_profile_screen.dart` | حقل «اسم المستخدم» (اختياري، 3–20 حرفًا، يعم العربية، محرم بدايات/نهايات ونقاط متكررة) + **تفرد محلي وتقليدي + تحقق سحابي best-effort قبل الحفظ** + نفس النمط على updateProfile |

### 1.3 اختبارات (لا تشغيل — انظر القسم 3)
- `test/data/follow_system_test.dart` **جديد** — تغطية: idempotence، حظر الذات، unfollow بلا متابعة (لا انحراف)، full cycle، ترطيب القوائم/البحث/الترتيب.
- `test/data/repository_test_base.dart` — FakeCloud يدعم `fetchFollowList/findUserByUsername/listPoets` (توافق الواجهة) — **بدونه تفتك الترجمة كل الاختبارات**.

## 2) ما لم يُنفذ وما سبب عدم تنفيذه
1. **خاص/بلوك/إبلاغ/طلبات متابعة** — قرار منتج مستقل (ARCHITECTURE §5)، لا «نصف تنفيذ».
2. **سحب خلفي دوري للعلاقات** — خارج نطاق الحلقة؛ موثق كقيد (AUDIT §3.1).
3. **إخفاء `email` عن القراءة العامة** (R1) — يكسر قراءات `.select()` الحالية عبر التطبيق؛ يتطلب view + ترحيل قراءات (SECURITY §4 R1).
4. **شارة توثيق** — لا يوجد مصدر لها في أي مخطط؛ لن تُخترع.
5. **push** — لا خدمة دفع متاحة في المكدس.
6. **حالة «الحساب غير متاح/محذوف» الصريحة في الملف** — تعرض الحالة العامة فقط (audit §1.3)؛ الرسائل المخصصة تحتاج معيار موزعًا (لا مرجع لحذف الحسابات موزّع حاليًا).

## 3) حالة التحقق — معلنة بلا مجاملة
- **لم يُشغَّل `flutter analyze` ولا أي اختبار** — لا ثنائي Dart/Flutter في بيئة التنفيذ (الشبكة محصورة في مستودعات محدودة، والأدوات غير مثبتة). أي ادعاء "نجحت الاختبارات" سيكون تزويرًا — **لا توجد نتيجة تشغيل**.
- ما لُمس: توازن الأقواس لـ 11 ملفًا (فحص نصي آلي)، ومراجعة يدوية دقيقة لكل ملف معدّل، ومطابقة أنماط الاستدعاء مع كود يعمل فعلًا في الشجرة.
- المهاجرة `20261228000007` **لم تُنفذ على قاعدة حية** — Supabase غير قابل للوصول من بيئة التنفيذ. أوامر التحقق التشغيلي في SECURITY §6.
- **المطلوب من جهاز صاحب المشروع** (بالترتيب):
  ```powershell
  flutter pub get
  dart run build_runner build --delete-conflicting-outputs   # فقط إن تغيّرت مخططات drift
  flutter analyze
  flutter test test/data/follow_system_test.dart
  flutter test                                          # البقية
  ```
  ثم تطبيق المهاجرة عبر سيرفر SQL: `psql ... -f supabase/migrations/20261228000007_follow_integrity_and_notifications.sql` (أو `supabase db push`).

## 4) امتثال الضوابط
لا حزم · لا حذف ميزات · لا كسر RTL/RTL الافتراضي (كل الجديد بـ Cairo/RTL/الألوان الدلالية) · لا كسر الوضعين · لا تعديل عدادات من العميل · لا أسماء وهمية (صف «مستخدم قاصد» + شارة جهل الهوية) · Pagination في كل قائمة جديدة · لا حذف بيانات · لا افتراضات Firebase.

## 5) قرارات واعية بعدم الدمج
- **زر المتابعة داخل تفاصيل القصيدة** (`_toggleFollowPoet`) أُبقي على التصميم الحالي (نسق OnGradient) لكنه يمر بالمستودع نفسه بـ `currentUserId` نفسه — لا منطق مكرر، فقط شكل مختلف عمدًا.
- **شارة «الأنشط»** — تُبنى على `poems_count` المعلن فقط؛ لا شيء أخلاقي يُجمَّد كـ«الأكثر شهرة».
- **البريد في `searchUsers`** باقٍ لأسباب R1 (SECURITY §4) — موقوف تنفيذه لكن موثق.


## 6) التغذية في الرئيسية — «الكل / العمودي / الحر / النثري / المفضلة / متابَعون» (أُضيف ولم يُشغَّل)

> ملاحظة سابقة: كانت شارات التصفية في `home_filters.dart` شكلية (`setState` فقط ولا تصل إلى `watchFeed`). تم تحويلها الآن إلى مصادر SQLite حقيقية:

- **الكل** → `watchFeed(limit: 20)` — كما هو بلا تغيير.
- **عمودي / حر / نثري** → `watchFeed(poemType: 'classical'|'free'|'prose')` — قيد SQL `poemType IN` مع إسقاط tombstone (`isDeleted=false`) — **مصدر بيانات موجود فعليًا في جدول `poems`**.
- **المفضلة** → `watchSavedFeed(limit: 20)` — `innerJoin` على `savedPoems` (مستخدم الحالي، ترتيب آخر حفظ). التسمية «مفضلة» تطابق `PostCard` («حفظ في المفضلة»).
- **متابَعون** (جديد) → `watchFollowingFeed(limit: 20)` — `innerJoin` على `follows` (`followerId = currentUserId`)، unique(follower, following) ⇒ لا تكرار. **محلي بالكامل ويعمل offline ولحظي مع أي متابعة/إلغاء**.
- الحالة الفارغة لكل تبويب: نص و زر خاصان (اكتشف الشعراء ⇒ البحث / «عرض الكل» / تصفّح الرئيسية) — بدل نص عام واحد.
- **التبديل عبر setState مع إعادة استخدام التيار** (`_mainFeedStream`/`_followingFeedStream`/`_savedFeedStream`) — لا يُعاد بناء البطاقات عند التنقل بين التبويبات.
- **مُضاف في الاختبار**: حالة «تظهر قصائد من أتابعهم وتختفي عند الإلغاء» — **لم تُشغّل**.
- **غير مُغطى**: مسار `useStreams == false` (المسار القديم في الواجهة) يبقى بلا تبويب متابَعون — الفرع ميت لأن `useStreams = true` ثابتة، ولم يُرِد توسيعه بلا طلب.
- **`OrderingTerm.desc(db.savedPoems.createdAt)`/`db.poems.createdAt` على جداول منضمّة** — ميزة drift قياسية لكنها **لم تُجمّع/لم تُنفذ**.
- التغذية ما تزال بلا تصفية تعاقدية (**لا عرض عمودي القصائد العامة فقط** — أي قصيدة عامة visible كما هي)
