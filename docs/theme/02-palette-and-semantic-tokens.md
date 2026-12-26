# اللوحة الجديدة والألوان الدلالية

> المرحلتان 2 و3 — محدّثة بقيم v2 (انظر `04-dark-mode-improvement-plan.md`: حُسّن الدارك والفاتح معاً بعد ملاحظة المستخدم على كآبة الداكن). مصدر الحقيقة الوحيد: `lib/core/theme/app_semantic_colors.dart`
> (`AppSemanticColors extends ThemeExtension`) + `ColorScheme` مكتمل
> (`lightColorScheme`/`darkColorScheme`) داخل الملف نفسه.
> الوصول من الشاشات عبر امتداد `ThemeColorsExt` على `BuildContext`
> (مثال: `context.cardSurfaceColor`، `context.brandTextColor`).

## الهوية

- **فاتح دافئ غير أبيض صِرف**: خلفية كريمية `#F4EDDE` وبطاقات عاجية
  `#FFFEFA`، نص بني عميق `#211A12` — طابع ورقي أدبي مريح للقراءة الطويلة.
- **داكن متدرج غير أسود مطلق**: خلفية `#25201A` وبطاقات `#332C23` ثم
  مرتفعة `#40382C`، نص كريمي `#F7F0E1`.
- **براند ذهبي واحد** بهذا الاتجاهين: ذهب معتم للنص في الفاتح
  (`brandText #7A5410` — تباينه 6.06:1 على الخلفية) وذهبي مضيء في الداكن
  (`#ECC96E` — ‏10.11:1).
- أسطح الشعر (`poetrySurface`/`poetryText`) مخصصة لمتن القصيدة بأميري.

## قواعد التباين المعتمدة

- نص عادي ≥ 4.5:1، نص كبير/رسوميات ≥ 3:1 (WCAG 2.2) لكل لون نصّي/أيقوني
  على سطحه المقصود. أمثلة محسوبة: نص أساسي فاتح 15.40:1، ثانوي 6.94:1،
  خطأ `#B3261E` مع الأبيض 6.54:1، نجاح `#146C43` ‏6.45:1، معلومات
  `#175CD3` على حاويتها 5.11:1؛ داكن: نص أساسي ≥14:1، ثانوي 9.19:1،
  خطأ `#FFB4AB` ‏10.88:1، نجاح `#6FD3A0` على البطاقة 7.54:1.
- **لا دلالة باللون وحده**: الأخطاء/النجاحات/التحذيرات تُرافقها أيقونات
  و/أو نصوص صريحة و/أو اختلاف وزن/شكل (الشارات الملوّنة تُبنى كصبغة:
  خلفية دلالية شفافة + حد + نص بنفس اللون — لا أبيض على لون خام).

## جدول الرموز الدلالية واستعمالها

ملاحظة شفافية: `mediaScrim` بقناة ألفا `0xE6` (≈90%)،
و`shadowColor` بقناة `0x1A` فاتح / `0x73` داكن.

| الرمز | فاتح | داكن | الاستعمال |
| --- | --- | --- | --- |
| scaffoldBackground | #F4EDDE | #25201A | خلفية الشاشات |
| surfaceSubtle | #FBF8F0 | #2B251E | أسطح خفيفة/حالة فارغة/خلفيات دقيقة |
| cardSurface | #FFFEFA | #332C23 | سطح البطاقات والحاويات |
| cardElevatedSurface | #FFFFFF | #40382C | سطح مرتفع (قوائم/شرائح) |
| inputFill | #FAF5E9 | #2B251E | تعبئة حقول الإدخال |
| inputFillFocused | #FFFFFF | #332C23 | تعبئة الحقل عند التركيز |
| textPrimary | #211A12 | #F7F0E1 | نص أساسي |
| textSecondary | #52432F | #DCCDB2 | نص ثانوي/عناوين فرعية |
| textTertiary | #6E6250 | #C0AF93 | نص ثالثي (تواريخ/عدادات) |
| textHint | #66573F | #C9B699 | نص تلميحي داخل الحقول |
| textDisabled | #978A75 | #9A8A70 | نص/أيقونات معطلة |
| textInverse | #FFF9EA | #2B2118 | نص على أسطح معكوسة |
| brand | #8C6414 | #ECC96E | لون البراند الرسومي (مؤشرات/حدود مميزة) |
| brandText | #7A5410 | #ECC96E | نص/أيقونات براند مقروءة |
| brandOnFilled | #FFFFFF | #332303 | نص على زر براند مصمت |
| brandOnGradient | #211A12 | #332303 | نص/أيقونة على `brandGradient` |
| brandContainer | #EBD9A7 | #6E5513 | حاوية براند (شارات/اختيارات) |
| onBrandContainer | #3C2B07 | #FCEFC0 | نص على `brandContainer` (9.11:1 فاتح) |
| borderSubtle | #CDB691 | #6E5F47 | فواصل وحدود خفيفة |
| borderStrong | #8A7350 | #B39B74 | حدود حقول/بطاقات مميزة |
| iconPrimary | #3B3124 | #F1E8D2 | أيقونات أساسية |
| iconSecondary | #52432F | #DCCDB2 | أيقونات ثانوية |
| iconDisabled | #978A75 | #9A8A70 | أيقونات معطلة |
| success / onSuccess | #146C43 / #FFF | #6FD3A0 / #052E1B | حالة نجاح ونصها |
| successContainer / on… | #D9F2E3 / #05301E | #1C5133 / #D9F2E3 | حاوية نجاح (سناكبار/تنبيه) |
| warning / onWarning | #7A4A00 / #FFF | #FFC978 / #3A2400 | تحذير ونصه |
| warningContainer / on… | #FFF0C2 / #3A2400 | #8A6116 / #FFF0C2 | حاوية تحذير (أوفلاين) |
| info / onInfo | #175CD3 / #FFF | #8FB6F5 / #071F4D | معلومات ونصها |
| infoContainer / on… | #DCE9FF / #071F4D | #2A4A75 / #DCE9FF | حاوية معلومات |
| like | #C62F26 | #FF9D8F | إعجاب/نقاط تنبيه |
| commentAction | #175CD3 | #8FB6F5 | إجراء تعليق |
| share | #146C43 | #6FD3A0 | إجراء مشاركة |
| poetrySurface | #FFFEF9 | #2E2820 | سطح متن القصيدة |
| poetryText | #2A2118 | #F7F0E1 | متن القصيدة |
| poetrySecondaryText | #665741 | #DDCFB4 | معاينة/نص شعري ثانوي |
| poetryAccent | #7A5410 | #ECC96E | تمييز شعري |
| poetryBorder | #CDB691 | #6E5F47 | حد بطاقة شعرية |
| poetryHighlight | #F3DE9E | #7A5F1E | تظليل كلمات (مع poetryOnHighlight) |
| poetryOnHighlight | #2A2118 | #FFF3C4 | نص فوق التظليل |
| mediaScrim | #120E0A | #161310 | سطح وسائط داكن مقصود (فيديو) |
| mediaForeground | #FFF8E8 | #FFF8E8 | عناصر فوق الوسائط |
| mediaAccent | #E7C46A | #ECC96E | ذهبي مضيء فوق أسطح الوسائط الداكنة دائماً |
| shimmerBase / shimmerHighlight | #E7DCC4 / #FFF8E7 | #3B342A / #453A2C | هيكل تحميل لامع |
| offlineSurface / offlineText | #7A4A00 / #FFF | #8A6116 / #FFF | شريط انقطاع (قديم متوافق) |
| offlineContainer / on… | #FFF0C2 / #3A2400 | #8A6116 / #FFF0C2 | حاوية انقطاع |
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
