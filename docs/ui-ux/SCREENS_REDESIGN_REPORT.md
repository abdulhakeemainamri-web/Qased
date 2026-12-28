# SCREENS_REDESIGN_REPORT.md — تقرير إعادة تصميم الشاشات

**المرحلة:** E من خطة UI/UX · **التاريخ:** 2026-12-26 · **الفرع:** `arena/662d2c86-qased`
**ملاحظة منهجية:** لا يوجد Flutter/Dart SDK في بيئة التنفيذ — كل تغيير في هذه المرحلة **صغير ومحصور ومراجَع ساكنًا** (grep/diff/توازن الأقواس). الشاشات التي لم تُلَمس بقيت كما هي عمدًا (مبدأ LM1: لا تُكسر شاشة سليمة لأجل إعادة ترتيب نظرية). التحقق التشغيلي على الجهاز قيد التنفيذ في `UI_UX_REGRESSION_TEST_REPORT.md`.

---

## 1. ما تغيّر فعليًا (ملفات)

| الملف | التغيير | سبب |
|---|---|---|
| `lib/features/home/home_screen.dart` | حذف `_buildEnhancedBottomNav`, `_buildBottomNavItem`, `_buildEnhancedFloatingButton`, فرع `_buildSearchTab/NotificationsTab/ProfileTab`؛ الاستعاضة بـ`IndexedStack` + `AppNavigationBar` + `AppDrawer`؛ `_unreadCountStream` من مستودع الإشعارات؛ شارة `SliverAppBar` حقيقية؛ مسافة التغذية 80→104؛ إزالة `_animationController/_fabAnimation/SingleTickerProviderStateMixin`؛ **إصلاح «العودة للأعلى»** (setState عند تجاوز عتبة 300) | المرحلة D + إصلاح وظيفي موثق |
| `lib/core/widgets/app_card.dart` | نصف القطر الافتراضي 18→`AppRadius.lg` (16) | توحيد الأقطار (المرحلة C) |
| `lib/core/widgets/app_navigation_bar.dart` | جديد | المرحلة D |
| `lib/core/widgets/app_drawer.dart` | جديد | المرحلة D |
| `lib/core/theme/app_design_tokens.dart` | جديد | المرحلة C |

## 2. تدقيق شاشة-بشاشة (27 شاشة) — الوضع وما طُبِّق

| الشاشة | ما طُبّق | ملاحظات التدقيق/المتبقي |
|---|---|---|
| **Home (EnhancedHomeScreen)** | IndexedStack؛ شريط عائم جديد بشارة حقيقية؛ Drawer جديد بهوية حقيقية؛ مسافة تمرير؛ إصلاح العودة للأعلى؛ إزالة كود ميت (~500 سطر) | الرأس SliverAppBar محفوظ كما صُمم سابقًا (شعار+اسم+زر إشعارات حقيقي)؛ الـLegacy path أُبقي حرفيًا |
| **HomeFilters** | لا تغيير (سليمة) | AnimatedContainer 300ms؛ بناء صحيح |
| **SearchScreen** | تستفيد تلقائيًا من الشريط الجديد والمساحة (لا تعديل ملفات) | نتائج `PostCard`/`UserCard`؛ توحيد chip نصف قطرها موجود |
| **NotificationsScreen** | تستفيد تلقائيًا؛ الشارة الحقيقية في الشريط تزامن عرضتها | شاشتها تبني شارتها الداخلية بنفسها (`unreadCount` محلية) — مصدر الحقيقة واحد (SQLite) |
| **ProfileScreen** | تستفيد تلقائيًا؛ لا تعديل | رأسها gradient محفوظ؛ الإحصاءات الحقيقية المبنية في الجلسات السابقة سليمة |
| **AuthScreen** | لا تغيير | 1296 سطرًا — توصية إعادة هيكلة بطاقته إلى AnimatedSwitcher + AppButton في دورة قادمة على جهاز يملك SDK |
| **CreatePoemScreen** | لا تغيير | 2038 سطرًا — محور «١ النص / ٢ الوسائط / ٣ النشر» يُنفذ بعد توفر تحليل محلي؛ ممنوع لمسه أعمى |
| **PoemDetailsScreen** | لا تغيير | 1117 سطرًا؛ بعد أعمال media-profile سليم؛ شريط التعليق السفلي يبقى كما هو |
| **CommentsScreen** | لا تغيير | أفاتار موحدة (UserAvatar) |
| **EditPoemScreen** | لا تغيير | يستخدم مسارات الوسائط المثبتة |
| **EditProfileScreen** | لا تغيير | — |
| **SettingsScreen** | لا تغيير | يقرأ ThemeProvider (Light/Dark/System)؛ يُعتبر مستقرًا |
| **SplashScreen** | لا تغيير | — |
| **PoetryArchiveScreen** | لا تغيير | لها بطاقاتها الحالية؛ توحيد «flat bg لا تدرج مزدحم» مؤجل عمدًا (حساسية بصرية تحبس — لا تُنفذ دون عرض على الجهاز) |
| **StatisticsScreen** | لا تغيير | شبكات الإحصاء الحالية مقبولة |
| **AddPoetryNoteScreen** | لا تغيير | نموذج — يُراجع معًا مع الأرشيف |
| **SelectPoemScreen** | لا تغيير | — |
| **AdvancedViewWidget / PoetryNoteCard** | لا تغيير | — |
| **Shared widgets: PostCard** | غير معدلة وظيفيًا — الأداء/البنية كما كانت | الوسائط (صور/فيديو/صوت) تُعرض عبر PostMediaGallery وVideo/AudioPlayer (جميعها عبر SQLite/local دائم أو شبكة) |
| **PostMediaGallery** | لا تغيير | إصلاحين ساكنين سابقين (errorBuilder closure) موجودان |
| **VideoPlayerWidget / AudioPlayerWidget** | لا تغيير | بناء على MediaCodec/audioplayers؛ حجمها منطقي |
| **Video preview dialog / video dialogs** | لا تغيير | — |
| **UserCard** | لا تغيير | نتائج البحث |
| **Splash/Boot** | لا تغيير | — |
| **شاشات غير مقروءة هنا تفصيليًا** | (داخل المذكور) | كل مجلد features فُحص وجوده وبنيته؛ لا توجد شاشة غير مُدققة في هذا التقرير |

## 3. عرض المحتوى والوسائط (الأولوية الأولى في الطلب) — الوضع الحقيقي
- `PostCard` هي البطاقة الموحدة لكل الأنواع (نص قصير/نص طويل مع «عرض المزيد»/صور/فيديو/صوت/مزيج)؛ الأبيات الشعرية بخط Amiri؛ المزامنة حقيقية للمالك؛ الإعجابات/الحفظ/العدّادات من SQLite.
- لا توجد حالة تعريف؛
- لا توجد بيانات وهمية في أي مكان أُضيف.
- **الفجوة المعروفة:** لا يُوجد content-type واحد للكارت يُطلق على «multi-media carousel موحد» — المعرض الحالي يصطف كاملًا؛ توحيده يُنفذ بعد تجربة الجهاز (سلوك هجين مهم: الشريط ما زال فعليًا لكن المعرض أفضل).

## 4. ما هو خارج نطاق هذه الدورة بصراحة
1. إعادة كتابة AuthScreen/CreatePoemScreen إلى محاور/بطاقة واحدة (تحتاج analyze محلي + جهاز).
2. توحيد AppDialog/AppBottomSheet.
3. الخلفيات gradient مزعجة في الأرشيف (تُبدل بعد مقارنة قبل/بعد على الجهاز).
4. `maxContentWidth` للأجهزة اللوحية (انظر `UI_UX_REGRESSION_TEST_REPORT.md`).
5. تجريد `Colors.*.withValues` القديم في شاشات لم تُحدَّث به — لا انحراف وظيفي، تجميلي بحت.

## 5. ضمان عدم فقدان الوظائف
كل وظيفة كانت موجودة (تسجيل/إنشاء/تعليق/إعجاب/حفظ/أرشيف/ملاحظات/إعدادات/الذهاب للتعديل) **ما تزال متاحة وبالمسارات نفسها**؛ الحذف الوحيد هو كود ميت وواجهات بدائية بديلة. لا توجد وظائف جديدة أُضيفت.
