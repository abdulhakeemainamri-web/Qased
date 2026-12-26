# تحليل نظام الثيم القديم — Qased

> المرحلة 1 من إعادة تصميم نظام Light/Dark Theme. قياسات مستقاة من مسح ثابت
> (`grep`) وحساب نسب تباين WCAG 2.2 على كود ما قبل إعادة التصميم.

## الحصر الكمي (قبل إعادة التصميم)

| المؤشر | العدد |
| --- | --- |
| استعمالات `Colors.*` الفعلية | 547 في 36 ملفاً |
| استعمالات `AppColors.*` | 375 في 34 ملفاً |
| حرفيات `Color(0x…)` | 40 في 10 ملفات |
| تفرّعات `isDark` اليدوية | 281 في 29 ملفاً |
| استعمالات `Theme.of(context)` | 143 في 29 ملفاً |

## مصادر الحقيقة المتضاربة

1. **مصدران للثيم**: `ThemeProvider` و`SettingsProvider` يقرآن/يكتبان مفتاح
   `dark_mode` نفسه بمنطقين مختلفين، فتتضارب حالة التطبيق والخيارات.
2. **`setAutoTheme()` معطوب**: كان يضبط `ThemeMode.system` لكن يحفظ
   `dark_mode=false` فقط، فلا يُستعاد وضع النظام بعد إعادة التشغيل، و`isDarkMode`
   يعود `false` حتى لو كان نظام الجهاز داكناً.
3. **`SettingsProvider.resetSettings()`** كانت تستدعي مسح SharedPreferences
   المشترك مع الجلسة (عيب موثق I-21 في التدقيق).
4. **`ColorScheme` ناقص**: الثيمان الفاتح والداكن كانا يعرّفان ألواناً جزئية
   (surface/primary/error أساساً)؛ الحاويات الملوّنة وحالاتها
   (errorContainer، tertiaryContainer…) غائبة، فاضطرت الشاشات لألوان خام.
5. **امتداد ثيم خاطئ**: `theme_extensions.dart` القديم لم يكن `ThemeExtension`
   حقيقياً مسجلاً في `ThemeData.extensions`، بل getters يدوية على
   `Theme.of(context).brightness` مع منطق مكرر في كل موضع.

## مكوّنات مفقودة من `ThemeData`

لم يكن هناك تعريف مركزي لـ: `AppBarTheme`، `BottomNavigationBarTheme`،
`CardTheme`، `DialogTheme`، `BottomSheetTheme`، `InputDecorationTheme`،
`ChipTheme`، `TabBarTheme`، `SnackBarTheme`، `ProgressIndicatorTheme`،
`FloatingActionButtonTheme`، `ListTileTheme`، `PopupMenuTheme`،
`SwitchTheme`/`CheckboxTheme`/`RadioTheme` — فكانت كل شاشة تعيد اختراع
ألوانها وأشكالها، وأي تعديل شامل يستلزم لمس عشرات الملفات.

## مشاكل تباين مقاسة (WCAG 2.2)

| الزوج | النسبة | الحكم |
| --- | --- | --- |
| ذهبي `#D4AF37` نصاً على أبيض (عناوين/روابط في الوضع الفاتح) | 2.10:1 | **فاشل** حتى للنص الكبير (المطلوب ≥3:1) والعادي (≥4.5:1) |
| `grey[600]` على بطاقة داكنة `#1E1E2E` | 3.56:1 | **فاشل** للنص العادي |
| أبيض على `#D4AF37` (أزرار ذهبية) | 2.10:1 | **فاشل** |
| لون اختيارات/أيقونات رمادية مفتوحة على خلفيات فاتحة | متفاوت | حدودي/فاشل |

ألوان «حالة» خام (`Colors.blue`، `Colors.purple`، `Colors.cyan`…) استُعملت
كخلفيات صلبة مع نص أبيض — تخفق في الوضع الداكن خصوصاً للألوان الفاتحة
(Bright shades)؛ إضافة لاعتمادها على اللون وحده للدلالة في مواضع كثيرة.

## عيوب هيكلية أخرى

- سلاسل سطحية مصلبة (`Color(0xFF1E1E2E)`، `0xFF2A2A3E`، `0xFF0F0F1E`…)
  متناثرة في الشاشات — أي تغيير هوية يلزم بحثاً يدوياً شاملاً.
- تمرير `bool isDark` يدوياً عبر الودجتات (`AudioPlayerWidget`،
  `VideoPlayerWidget`، `AdvancedInteractionsWidget`…) فتتضاعف الواجهات
  وتتعطل إعادة البناء التلقائية عند تبديل الثيم.
- أيقونات نظام (StatusBar) مشتقة من علم محلي بدل السطوع الفعلي.
- الخطوط Cairo/Amiri سليمة ومحفوظة في التصميم الجديد كما هي.
