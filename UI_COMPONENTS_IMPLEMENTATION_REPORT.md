# تقرير التنفيذ — مكونات الواجهة الثلاثة (بطاقة المنشور · التنقل · الإنشاء)

**الفرع:** `arena/662d2c86-qased` · **التاريخ:** 2026-12-28 · **المرجع:** `UI_COMPONENTS_AUDIT.md` · `UI_DESIGN_SYSTEM_UPDATES.md`
**المنهج:** تنفيذ فعلي داخل المشروع بعد فحص الكود القائم — لا استبدال لما هو سليم، ولا وظائف وهمية. **لا يوجد Flutter/Dart في بيئة العمل — كل ما يلي غير مُتحقق منه تشغيليًا بعد؛ انظر `UI_COMPONENTS_TEST_REPORT.md` وخطوات الجهاز.**

---

## 1. ماذا كان موجودًا قبل التطوير؟

المكونات الثلاثة كانت في منتصف إعادة تصميم أكبر (بطاقة v2 + كبسولة تنقل عائمة + رموز تصميم موحدة). لم يبدأ هذا العمل من الصفر — ووفق المواصفة "لا تستبدل وظائف موجودة":

- **البطاقة:** حديثة نسبيًا أصلًا (Amiri، طي 4 أسطر، Selector للتفاعلات، مزامنة مالك، وسائط تكيفية).
- **شريط التنقل:** كبسولة عائمة بـ`pill` + مؤشر متحرك + شارة حقيقية من المستودع — بديل ناضج عن `BottomNavigationBar` القياسي.
- **زر الإنشاء:** لا FAB مستقل — **مدمج** كزر ذهبي وسط الكبسولة (قرار معماري سليم، اعتُمد).

## 2. المشكلات المُثبتة (من التدقيق) والمُلجمة في هذا التنفيذ

| # | المشكلة | القرار | الملف |
|---|---|---|---|
| A1 | `AnimatedSize` بمحاذاة `topRight` لا لغوية الاتجاه | ← `Alignment.topCenter` (النمو رأسي؛ لا انحياز) | `post_card.dart` |
| A2 | زر «عرض المزيد» بلا Semantics ولا مؤشر اتجاه | ← Semantics(button, label) + `AnimatedRotation` 180° على chevron `expand_more_rounded` | `post_card.dart` |
| B1 | موضع الشارة `left: 16` مطلق (يشبه RTL بالصدفة ويكسر LTR) | ← `PositionedDirectional(end: 16)` | `app_navigation_bar.dart` |
| B2 | لا Tooltip على الوجهات الأربع | ← Tooltip بنفس التسمية | `app_navigation_bar.dart` |
| B3 | الزر الذهبي بلا حركة ضغطة | ← StatefulWidget: تصغير 0.92 بـ`AnimatedScale` 120ms + `HapticFeedback.mediumImpact` | `app_navigation_bar.dart` |
| B4 | Semantics «كتابة قصيدة جديدة» غير دقيقة (المنشئ كامل الوسائط) | ← «إنشاء منشور جديد» + Tooltip مطابق | `app_navigation_bar.dart` |
| B5 | لا Tooltip على الزر الذهبي | ← Tooltip «إنشاء منشور جديد» | `app_navigation_bar.dart` |
| C1 | زر «العودة للأعلى» `right: 20` مطلق بلا tooltip | ← `PositionedDirectional(end: 16)` + `tooltip` على الـFAB | `home_screen.dart` |
| C2 | literal `104` للمسافة السفلية خلف الكبسولة | ← `AppSpacing.bottomNavClearance` (مصدر واحد) + import `app_design_tokens` | `home_screen.dart` |

## 3. ما تُرك عمدًا (ومبرره)

- **لا إعادة كتابة من الصفر:** المعمارية القائمة سليمة وتتوافق مع «حافظ على ما يعمل».
- **لا زر متابعة الشاعر** في الرأس — لا دعم خلفي؛ ممنوع الوهمي.
- **لا double-tap-to-like** — يتعارض مع فتح التفاصيل من البطاقة؛ بديل: نبض زر الإعجاب الحالي.
- **لا Bottom Sheet لأنواع النشر** — كل الأنواع عبر `CreatePoemScreen` الواحد؛ قائمة مكررة بلا قيمة.
- **لا تغيير على المؤشر المتحرك** (220ms) أو أبعاد الكبسولة — التفعيل الحالي لا يزيح التخطيط.
- **لا تغيير على وظائف النشر/التفاعلات/الوسائط** — zero-risk محصور.
- **لا حذف وجهات تنقّل** — الفهارس الدلالية 0/1/3/4 محفوظة كما هي (2 محجوز للإنشاء).

## 4. المكونات المُحدّثة / المُضافة

| المكوّن | الحالة بعد التنفيذ |
|---|---|
| `PostCard._buildBody` | نمو رأسي بمرساة محايدة — لا انحياز اتجاهي في RTL/LTR |
| `PostCard._buildExpandButton` | زر بـ Semantics + aria-like label ديناميكي («طي القصيدة»/«عرض القصيدة كاملة») + chevron دوّار |
| `AppNavigationBar.destination` | directional badge + tooltips |
| `_GoldenCreateButton` | Stateful مع ضغطة ملموسة وقراءة صادقة للدلالة |
| زر «العودة للأعلى» | directional + tooltip (الـFAB يبث Semantics تلقائيًا منه) |

لا مكونات جديدة مضافة — **كلها توسيعات متوافقة مع بنية v2**.

## 5. الملفات المعدّلة (هذا التطوير)

```
lib/core/widgets/post_card.dart
lib/core/widgets/app_navigation_bar.dart
lib/features/home/home_screen.dart
test/ui/app_navigation_bar_test.dart   (جديد)
UI_COMPONENTS_AUDIT.md                  (جديد)
UI_DESIGN_SYSTEM_UPDATES.md             (جديد)
UI_COMPONENTS_IMPLEMENTATION_REPORT.md  (هذا الملف)
UI_COMPONENTS_TEST_REPORT.md            (جديد)
```

فحص التكامل: كل ملف معدّل خضع لفحص توازن الأقواس/المعقوفات (0 انحراف)؛ الفروع `PositionedDirectional`/`Tooltip`/`AnimatedScale` مراجعة بنيويًا. **لم يُترجم التكليف — تأجيل حتمي لجهازك.**

## 6. الأداء وإعادة البناء

- بطاقة: `Selector` (من 6eff146) يبقي إعادة البناء محصورة بالبطاقة المعنية؛ الرأس بـ`select`؛ وسائط lazy؛ لا إضاءة جديدة تُضاف على المسار الساخن.
- الشريط: `AnimatedContainer/Switcher` قصيرة، والمؤشر لا يغيّر أبعاد الشريط (padding تخطيطي للحشوة الداخلية فقط).
- الزر الذهبي: `setState` محليتين ضئيلتين لكل ضغطة (onTapDown/Up) — لا يُبنى إلا نفس الزر.
- حالة الصفحة محفوظة عبر `IndexedStack` — لا وميض/إعادة تحميل تبويبات عند التنقل.
- ظل واحد لكل سطح في المكونات الثلاثة.

## 7. RTL / Light-Dark / التكيف

- كل المواضع الاتجاهية الجديدة directional (`PositionedDirectional` في الشارة والعودة للأعلى؛ `AlignmentDirectional` في زر الطي كما كان).
- لا لون خام جديد؛ كلها رموز `semanticColors`/scheme كما هو معتمد.
- الوضعان الفاتح/الداكن يعملان بنفس المكونات دون تفريع — الخلفية `cardSurface` المدروسة تمنع «البياض الحاد».
- الشاشات ≥ 320px: labels بشريط واحد + ellipsis؛ القطر الذهبي ثابت 64 لا يتنافس مع المحتوى؛ الفجوة 72 للزر + 4 وجهات بـ`Expanded` تتسع حتى ~340px براحة؛ تحتاج تأكيد بصري على الجهاز (انظر قائمة الجهاز).

## 8. تدفق إنشاء المنشور (المراجعة المطلوبة والمحفوظة)

زر ذهبي ← `onCreateTap` ← `_openCreatePoem()` ← `CreatePoemScreen` كـ`fullscreenDialog` ← بعد الإغلاق: `setState(() {})` لإعادة قراءة التغذية (مع التيار الحي، التغذية تتحدث ذاتيًا). **لم يُمس التدفق** — فقط التعزيز البصري للزر والدلالة. التحقق الحقيقي من النشر (نص/صورة/فيديو/صوت) يتطلب جهازًا.

## 9. المتبقي (موثق بصدق)

1. **التحقق التشغيلي على جهاز** — analyze/test/run + القائمة اليدوية في `UI_COMPONENTS_TEST_REPORT.md`.
2. **B6** — تحقق بصري على شاشة 320px (مسح التسميات).
3. **A5** — ضبط عتبة الطي 240 حرف إلى قياس أكثر دقة (إن تبين خطأ في الممارسة).
4. **ازدواجية الرموز القديم/الجديد** (`AppColors` static legacy مقابل `AppSemanticColors`) — ترحيل تدريجي خارج نطاق هذه المهمة.
5. **RC-8** من تقرير HOME_FEED_VIDEO (قياس محلي لكل فيديو على كل emission) — ما زال قائمًا كما وُثّق.
