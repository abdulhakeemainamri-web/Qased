# UI_PERFORMANCE_AND_RESPONSIVENESS.md — الأداء والتجاوب

**المرحلة:** F من خطة UI/UX · **التاريخ:** 2026-12-26 · **الفرع:** `arena/662d2c86-qased`

---

## 1. القرارات المؤثرة على الأداء (منفذة)

| القرار | الأثر |
|---|---|
| `IndexedStack` بدل `switch` | التبويبات تُبنى مرة واحدة وتبقى حية — إلغاء إعادة بناء كاملة والمحفظة على موضع التمرير وWidgetsState لكل تبويب. لا توجد قرص/هدم متكرر أو إعادة اشتراك Stream لكل ضغطة |
| `_unreadCountStream` واحد مشترك | بثّ SQLite واحد يُقرأ في مكانين (الشريط + SliverAppBar)؛ drift emits عبر نفس الـ"watch" — لا يتم فتح اتصالين مختلفين لكل زر |
| زر «العودة للأعلى» بعتبة واحدة | setState فقط عند **تجاوز** عتبة 300 (وليس عند كل بكسل تمرير) — ويقلل التخطيطات غير الضرورية كليًا |
| حذف `_animationController/_fabAnimation/elasticOut` بقائمة | الـFAB الذي كان يحرك WasElastic لكل تمرير أُزيل؛ الشريط الجديد يستخدم `AnimatedContainer` 220ms easeOutCubic محليًا (لا Ticker دائم) |
| مسافة feed 80 → 104 | فضاء ثابت بدل قياس MediaQuery متكرر |
| `const` في كل المكوّنات الجديدة (`AppNavigationBar`، `AppDrawer`، أطفال IndexedStack) | تثبيت الشجرة الثابتة؛ لا إعادة إنشاء إلا عند تغيّر props |
| animation selection في الشريط | AnimatedSwitcher للأيقونات + AnimatedContainer للائرة active — كلتاهما أقصر من animate_do المتوغل |

## 2. مصادر الحرارة المعزولة (شاملة — قائمة مراقبة)
| المصدر | الموضع | الإجراء |
|---|---|---|
| `FadeInUp` مع `delay = index*60ms (clamp 300)` في feed | `_buildEnhancedHomeTabWithStream` | موجود من السابق؛ مقبول ≤ 300ms لأول 5 عناصر فقط؛ لم يُضف أي تأخير جديد |
| `ShimmerLoadingWrapper` | حالة التحميل | يُبنى فقط أثناء waiting — لا يُعاد بناؤها مع التغيّر |
| `watchFeed` rebuilds | StreamBuilder للتغذية | أي إشعار جديد يعيد بناء SliverList — غير قابل للتجنب (مرغوب)؛ SliverChildBuilderDelegate lazily builds |
| مؤشرات العدادين (Unread) | StreamBuilder داخل Icon | إعادة بناء أيقونة الجرس فقط، لا الشريط كاملًا |
| `MediaQuery.viewPaddingOf` | الشريط/Drawer/Header | مرة واحدة لكل بناء؛ لا MediaQuery العام تحت الشجرة |

## 3. التجاوب ومسارات التخطيط
- كل قياسات الشاشات نسبية (SliverList/Sliver*+padding)؛ الشريط بأبعاد ثابتة منطقيّة (64/84) آمنة على جميع الأحجام.
- **الفجوة المقصودة:** لا يوجد `ResponsiveBreakpoints`/عمودين للأجهزة اللوحية بعد؛ الطلب الإلزامي «تجاوب» يتحقق للهاتف حاليًا فقط. مقترح التنفيذ (عند توفر SDK محلي): `LayoutBuilder` في `_buildEnhancedHomeTabWithStream` — `maxWidth > 900` → SliverGrid 2-عمود بمسافات 20/16؛ `600–900` → maxContentWidth=640 مع توسيط المحتوى.
- لا استخدام لـ`OrientationBuilder` حاليًا — كل الشاشات عمودية أولًا.

## 4. RTL والعربية والأداء
- RTL من `MaterialApp.builder` العام (موجود وpreserved)؛ كل الشاشات الجديدة (الشريط/الدرج) تعتمد `EdgeInsets` متناظرة بـ`left/right` بترتيب معكوس عند RTL تلقائيًا أو `padding: symmetric` — لا `left:` مستقل يكسر RTL.
- لا يتم حساب اتجاه يدويًا في المكونات الجديدة؛ الأيقونات المتجاهة (السهم في «عرض الملف الشخصي») مضبوطة دلاليًا (نحت `arrow_back_rounded`=الجهة الأمامية في RTL).

## 5. بيئة التنفيذ وحدودها
- **لا يوجد Flutter/Dart SDK في بيئة التنفيذ** — لا `flutter analyze`، لا قياس زمني على جهاز، لا profile build هذا التيرم. نافذة التحقق التشغيلي موثقة في `UI_UX_REGRESSION_TEST_REPORT.md`.
- ما أُخذ بعين الاعتبار من المبادئ: لا عمليات حسابية في `build()` (كل القيم computed مرة)، لا `setState` بلا داعٍ، `const` حيث الإمكان، عدم إرفاق `shouldRebuild` بلا داعٍ (`_StickyHeaderDelegate` يبقى كما هو).
