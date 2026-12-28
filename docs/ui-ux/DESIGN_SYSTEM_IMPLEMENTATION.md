# DESIGN_SYSTEM_IMPLEMENTATION.md — نظام التصميم والرموز

**المرحلة:** C من خطة UI/UX · **التاريخ:** 2026-12-26 · **الفرع:** `arena/662d2c86-qased`

---

## 1. الأساس القائم المحفوظ (لم يُستبدل بل بُني فوقه)

- **`lib/core/theme/app_semantic_colors.dart`** — `AppSemanticColors` (ThemeExtension، ~90 رمزًا دلاليًا): scaffold/card/inputFill/text/brand/onBrand/borders/status/poetrySurface/mediaScrim/shimmer/offline + `brandGradient` + `backgroundGradient` + `headerGradient`، بتعريفي **light** (parchment دافئ `#FAF7F0`-grade) و**dark** (espresso `#171310`-grade) — لا قلب ألوان ميكانيكي. + `BuildContext.*` getters (`semanticColors`, `brandTextColor`, `cardSurfaceColor`, …).
- **`lib/core/theme/app_theme.dart`** — ThemeData مركزي (Amiri للعناوين العربية/الشعرية، Cairo للواجهة، radius 14 للأزرار والحقول، label Large 16/600) — يعمل كما هو.
- الخطوط: Cairo (واجهة) وAmiri (العناوين/الشعرية) — من `google_fonts` الموجود؛ لا خط جديد.

## 2. ما أُضيف في هذه الدورة

**`lib/core/theme/app_design_tokens.dart`** (جديد) — رموز غير لونية، شبكة 4pt:

| الصنف | المحتوى |
|---|---|
| `AppSpacing` | xs=4 · sm=8 · md=12 · lg=16 · xl=20 · xl2=24 · xl3=32 · xl4=40 · `screenGutter=20` · `bottomNavClearance=104` |
| `AppRadius` | sm=10 (chips) · md=14 (حقول/أزرار) · lg=16 (بطاقات) · xl=22 (بطاقات كبرى/أغطية) · pill=999 |
| `AppElevation` | card=1 · stickyHeader=2 · navigationBar=8 · sheet=16 + مصانع ظل (`cardShadow`, `navShadow`) |
| `AppIconSize` | small=18 · defaultIcon=22 · medium=24 · large=28 |

**تعديل انضباطي وحيد على مكون قائم:** `AppCard` افتراضيًا `borderRadius` من `18` → `AppRadius.lg` (16) بحدود hairline `borderSubtle` كما هي — توحيد نهائي مع نظام الأقطار المحقق ساكنًا لكل الشاشات المبنية على `AppCard` (ومنها `PostCard`).

## 3. المكوّنات المعيارية المعاد استخدامها (لا نسخ جديدة)
| المكون | الملف | الدور |
|---|---|---|
| AppCard | core/widgets/app_card.dart | حاوية البطاقة الموحدة (borderSubtle + hairline + shadow دلالية) |
| AppButton | core/widgets/app_button.dart | primary/secondary/outline + حالة ضغط + 56h موحد |
| AppTextField | core/widgets/app_text_field.dart | الحقول الموحدة + حدود حالة |
| EmptyState | core/widgets/empty_state.dart | فراغات موحدة بأيقونة + زر |
| AppNavigationBar *(جديد)* | core/widgets/app_navigation_bar.dart | الشريط العائم (المرحلة D) |
| AppDrawer *(جديد)* | core/widgets/app_drawer.dart | القائمة الجانبية المنظمة (المرحلة D) |
| UserAvatar *(مستهلك)* | core/widgets/user_avatar.dart | صورة حقيقية/أوليات، مفتاح owner+ref |
| PostCard *(مستهلك)* | core/widgets/post_card.dart | كل أنواع المنشورات (نص/صور/فيديو/صوت) — لم تتغير بنيته |

## 4. الانضباط اللوني (مُتحقق ساكنًا)
- فُحصت جميع الشاشات بـ`grep -rn "Color(0xFF"` — **صفر قيم hex مباشرة** خارج ملفات الثيم الثلاثة (semantic/theme/app_colors)؛ كل الشاشات تقرأ الرموز عبر `context.semanticColors.*`.
- `app_colors.dart` (legacy خام) لا يُستهلَك حديثًا في الشاشات المفحوصة ويُصنّف كمرجع قديم يُستبدل لاحقًا دون حذف.
- ألوان الحالات (نجاح/تحذير/خطأ/معلومات) تُقرأ من `success/warning/error/info` + حاوياتها المعرفة في الثيمين.

## 5. قواعد الالتزام للرمز والتوليد
1. لا قيمة رقم للحواف/المسافات داخل الشاشات — `AppRadius`/`AppSpacing` فقط.
2. لا لون خارج `AppSemanticColors`؛ لا `Colors.white/black` إلا في حدود قصوى مؤمَّنة (مثل خلفية الشارة الخطأ — `colorScheme.error`).
3. أي مكوّن جديد يُبنى علي `ThemeExtension` والرموز — لا خصائص منعزلة.
4. RTL عبر `textDirection` من السياق؛ الأرقام لاتينية بخط Cairo؛ النصوص الشعرية بخط Amiri دائمًا (post_card/poem_details).

## 6. الفجوات المتعمدة (موثقة، غير منفذة هذه الدورة)
- لا يوجد `AppDialog/AppBottomSheet` موحّد بعد — كل حوار مرتجل حاليًا (التأكيدات والقوائم). يُنصح بإضافتهما أولًا في التقنية التالية مع مراجعة الشاشات المستخدمة لهما.
- لا يوجد `AppErrorState` مكتمل — حالات الخطأ في الشاشات ما تزال محلية مكررة (مشكلة توحيد معروفة، لم تُكسر الشاشات لأجلها).
- `maxContentWidth` للوصول لاختبارات الأجهزة اللوحية غير منفذ — انظر `UI_UX_REGRESSION_TEST_REPORT.md`.
