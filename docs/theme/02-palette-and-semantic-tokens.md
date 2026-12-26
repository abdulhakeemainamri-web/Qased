# اللوحة الجديدة والألوان الدلالية

> المرحلتان 2 و3. مصدر الحقيقة الوحيد: `lib/core/theme/app_semantic_colors.dart`
> (`AppSemanticColors extends ThemeExtension`) + `ColorScheme` مكتمل
> (`lightColorScheme`/`darkColorScheme`) داخل الملف نفسه.
> الوصول من الشاشات عبر امتداد `ThemeColorsExt` على `BuildContext`
> (مثال: `context.cardSurfaceColor`، `context.brandTextColor`).

## الهوية

- **فاتح دافئ غير أبيض صِرف**: خلفية كريمية `#F7F2E7` وبطاقات عاجية
  `#FFFEFA`، نص بني عميق `#211A12` — طابع ورقي أدبي مريح للقراءة الطويلة.
- **داكن متدرج غير أسود مطلق**: خلفية `#171310` وبطاقات `#292119` ثم
  مرتفعة `#342A20`، نص كريمي `#F4EBD8`.
- **براند ذهبي واحد** بهذا الاتجاهين: ذهب معتم للنص في الفاتح
  (`brandText #7A5410` — تباينه 6.06:1 على الخلفية) وذهبي مضيء في الداكن
  (`#E7C46A` — ‏10.99:1).
- أسطح الشعر (`poetrySurface`/`poetryText`) مخصصة لمتن القصيدة بأميري.

## قواعد التباين المعتمدة

- نص عادي ≥ 4.5:1، نص كبير/رسوميات ≥ 3:1 (WCAG 2.2) لكل لون نصّي/أيقوني
  على سطحه المقصود. أمثلة محسوبة: نص أساسي فاتح 15.40:1، ثانوي 6.94:1،
  خطأ `#B3261E` مع الأبيض 6.54:1، نجاح `#146C43` ‏6.45:1، معلومات
  `#175CD3` على حاويتها 5.11:1؛ داكن: نص أساسي ≥14:1، ثانوي 9.19:1،
  خطأ `#FFB4AB` ‏10.88:1، نجاح `#7BD7A4` ‏10.64:1.
- **لا دلالة باللون وحده**: الأخطاء/النجاحات/التحذيرات تُرافقها أيقونات
  و/أو نصوص صريحة و/أو اختلاف وزن/شكل (الشارات الملوّنة تُبنى كصبغة:
  خلفية دلالية شفافة + حد + نص بنفس اللون — لا أبيض على لون خام).

## جدول الرموز الدلالية واستعمالها

ملاحظة شفافية: `mediaScrim` بقناة ألفا `0xE6` (≈90%)،
و`shadowColor` بقناة `0x1A` فاتح / `0x73` داكن.

| الرمز | فاتح | داكن | الاستعمال |
| --- | --- | --- | --- |
| scaffoldBackground | #F7F2E7 | #171310 | خلفية الشاشات |
| surfaceSubtle | #FBF8F0 | #211B15 | أسطح خفيفة/حالة فارغة/خلفيات دقيقة |
| cardSurface | #FFFEFA | #292119 | سطح البطاقات والحاويات |
| cardElevatedSurface | #FFFFFF | #342A20 | سطح مرتفع (قوائم/شرائح) |
| inputFill | #FFFEFA | #211B15 | تعبئة حقول الإدخال |
| inputFillFocused | #FFFFFF | #292119 | تعبئة الحقل عند التركيز |
| textPrimary | #211A12 | #F4EBD8 | نص أساسي |
| textSecondary | #5C5142 | #CDBFA6 | نص ثانوي/عناوين فرعية |
| textTertiary | #756A59 | #B3A48C | نص ثالثي (تواريخ/عدادات) |
| textHint | #6B5D4A | #C9B99E | نص تلميحي داخل الحقول |
| textDisabled | #978A75 | #8D7E68 | نص/أيقونات معطلة |
| textInverse | #FFF9EA | #211A12 | نص على أسطح معكوسة |
| brand | #8C6414 | #E7C46A | لون البراند الرسومي (مؤشرات/حدود مميزة) |
| brandText | #7A5410 | #E7C46A | نص/أيقونات براند مقروءة |
| brandOnFilled | #FFFFFF | #2A1D03 | نص على زر براند مصمت |
| brandOnGradient | #211A12 | #2A1D03 | نص/أيقونة على `brandGradient` |
| brandContainer | #EBD9A7 | #55400F | حاوية براند (شارات/اختيارات) |
| onBrandContainer | #3C2B07 | #F9E7B8 | نص على `brandContainer` (9.11:1 فاتح) |
| borderSubtle | #D8CBB2 | #4A4033 | فواصل وحدود خفيفة |
| borderStrong | #85755F | #9A8A70 | حدود حقول/بطاقات مميزة |
| iconPrimary | #3B3124 | #EDE2CC | أيقونات أساسية |
| iconSecondary | #5C5142 | #CDBFA6 | أيقونات ثانوية |
| iconDisabled | #978A75 | #8D7E68 | أيقونات معطلة |
| success / onSuccess | #146C43 / #FFF | #7BD7A4 / #052E1B | حالة نجاح ونصها |
| successContainer / on… | #D9F2E3 / #05301E | #14532D / #D9F2E3 | حاوية نجاح (سناكبار/تنبيه) |
| warning / onWarning | #7A4A00 / #FFF | #FFD28F / #3A2400 | تحذير ونصه |
| warningContainer / on… | #FFF0C2 / #3A2400 | #7A5410 / #FFF0C2 | حاوية تحذير (أوفلاين) |
| info / onInfo | #175CD3 / #FFF | #9CC2FF / #071F4D | معلومات ونصها |
| infoContainer / on… | #DCE9FF / #071F4D | #24467A / #DCE9FF | حاوية معلومات |
| like | #C62F26 | #FF8A80 | إعجاب/نقاط تنبيه |
| commentAction | #175CD3 | #9CC2FF | إجراء تعليق |
| share | #146C43 | #7BD7A4 | إجراء مشاركة |
| poetrySurface | #FFFEF9 | #241D16 | سطح متن القصيدة |
| poetryText | #2A2118 | #F4EBD8 | متن القصيدة |
| poetrySecondaryText | #665741 | #D8CBB2 | معاينة/نص شعري ثانوي |
| poetryAccent | #7A5410 | #E7C46A | تمييز شعري |
| poetryBorder | #D8CBB2 | #554838 | حد بطاقة شعرية |
| poetryHighlight | #F3DE9E | #6B5518 | تظليل كلمات (مع poetryOnHighlight) |
| poetryOnHighlight | #2A2118 | #FFF3C4 | نص فوق التظليل |
| mediaScrim | #120E0A | #0B0908 | سطح وسائط داكن مقصود (فيديو) |
| mediaForeground | #FFF8E8 | #FFF8E8 | عناصر فوق الوسائط |
| mediaAccent | #E7C46A | #E7C46A | ذهبي مضيء فوق أسطح الوسائط الداكنة دائماً |
| shimmerBase / shimmerHighlight | #E7DCC4 / #FFF8E7 | #2E2720 / #453A2C | هيكل تحميل لامع |
| offlineSurface / offlineText | #7A4A00 / #FFF | #7A4A00 / #FFF | شريط انقطاع (قديم متوافق) |
| offlineContainer / on… | #FFF0C2 / #3A2400 | #7A5410 / #FFF0C2 | حاوية انقطاع |
| shadowColor | #171008 (10%) | #000 (45%) | ظلال البطاقات |

### التدرجات

| التدرج | فاتح | داكن |
| --- | --- | --- |
| backgroundGradient | #F8F3E8 ← #F1EAD8 ← #FAF6EC | #1D1712 ← #120E0B ← #171310 |
| cardGradient | #FFFEFA ← #FBF8F1 | #2E2720 ← #241D16 |
| brandGradient | #D9B45B ← #A87C1F | #F0D488 ← #C79A2E |
| poetryGradient | #FFFEF8 ← #FAF3E0 | #292119 ← #1E1710 |
| headerGradient | #FFFDF7 ← #F7F0DF | #241D16 ← #171310 |

## `ColorScheme` المكتمل

`lightColorScheme`/`darkColorScheme` يشتقّان من الرموز أعلاه ويغطيان كل
أدوار Material 3 (primary/secondary/tertiary + on* + containers + surface
بدرجاتها + error و onError/errorContainer/onErrorContainer + inverse* +
outline/scrim/shadow…). الودجتات تستهلك `Theme.of(context).colorScheme`
أو امتداد `ThemeColorsExt` — لا سلاسل لونية في الشاشات.

## مزودا الثيم (حفظ واستعادة)

- `ThemeProvider.themeMode`: `ThemeMode` ثلاثي محفوظ نصياً في `theme_mode`
  (`light`/`dark`/`system`)؛ يُزامَن `dark_mode` القديم بالقيمة المحلولة
  للتوافق مع أي قارئ قديم. وضع النظام يُستعاد فعلياً بعد إعادة التشغيل
  (إصلاح العيب القديم).
- `SettingsProvider.SettingsModel.themeMode` بنفس التخزين المحلي
  (`theme_mode`) والسحابي (`themeMode`) مع fallback لقيم `dark_mode`
  القديمة عند غياب النصي.
- شاشة الإعدادات تعرض `SegmentedButton<ThemeMode>` (فاتح/داكن/نظام)
  وتزامن المزودين في الاتجاهين.
- أيقونات شريط النظام تُشتق من السطوع الفعلي (`resolveIsDark` /
  `context.isDarkContent`) في `main.dart` والرئيسية.
