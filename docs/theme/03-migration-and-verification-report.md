# تقرير الترحيل والتحقق — المرحلتان 4 و5

## الملفات المعدّلة (44 ملفاً + ملف مركزي جديد + هذه الوثائق)

### النواة المركزية (المرحلة 3)

- `lib/core/theme/app_semantic_colors.dart` **(جديد)** — مصدر الحقيقة:
  `AppSemanticColors` (55 رمزاً + 5 تدرجات) بقيمتي فاتح/داكن،
  `lightColorScheme`/`darkColorScheme` مكتملان، امتداد `ThemeColorsExt`
  بـ79 وصولاً دلالياً (منها أسماء قديمة للتوافق كـ`cardBackground`).
  أُضيف في هذه الجولة الرمز `mediaAccent` للتحكمات فوق أسطح الوسائط.
- `lib/core/theme/app_theme.dart` — إعادة كتابة: `ThemeData` مكتمل
  المكوّنات (AppBar/Card/Dialog/BottomSheet/Input/Chip/TabBar/SnackBar/
  Progress/FAB/ListTile/PopupMenu/Checkbox/Switch…) مع
  `extensions: [semantic]` ودالة `stateValue<T>` للأنواع غير اللونية.
- `lib/core/theme/app_colors.dart` — إعادة كتابة كلوحة خام متوافقة
  محاذاةً للّون الفاتح الدلالي (أسماء قديمة ما زالت تعمل) + تصدير
  `app_semantic_colors.dart`.
- `lib/core/widgets/theme_extensions.dart` — صار re-export سطراً واحداً
  إلى `../theme/app_semantic_colors.dart` (زال الامتداد القديم المتعارض).
- `lib/core/providers/theme_provider.dart` — وضع ثلاثي
  (`theme_mode`) + مزامنة `dark_mode` القديم + `resolveIsDark`.
- `lib/core/providers/settings_provider.dart` — `themeMode` محلي وسحابي
  مع fallback تراثي؛ إزالة استدعاء `clearAll()` من `resetSettings`.
- `lib/main.dart` — `AnnotatedRegion<SystemUiOverlayStyle>` بسطوع فعلي
  + فرض RTL.

### مكوّنات مركزية (المرحلة 4)

`app_button`، `app_card`، `app_text_field`، `empty_state`،
`loading_widget`، `offline_indicator`، `unified_app_bar`، `user_card`،
`poem_card` (core)، `image_helper` (placeholders بـ`shimmerBase`).

### الشاشات والودجتات

| المجموعة | الملفات | أبرز التحسينات |
| --- | --- | --- |
| الدخول | `auth_screen`، `splash_screen`، `settings_screen`، `comments_screen` | خلفية بتدرج دلالي، تبويبات بـ`brandGradient`/`brandOnGradient`، حقول عبر الثيم المركزي، سناكبارات بحاويات دلالية مقترنة (errorContainer/successContainer)، شارات معلومات `infoContainer` بدل `blue[50]` |
| الرئيسية | `home_screen`، `enhanced_poem_card`، `poem_card`، `home_filters`، `text_highlighter_widget`، `quick_action_bar` | بطاقة بتدرج `cardGradient` وظلال دلالية، شارات نوع/وسوم بـ`brandContainer`، أزرار تفاعل بألوان دلالية (like/comment/share/tertiary)، شريط سفلي وفلاتر ودرج دلالية بالكامل، إزالة تمرير `isDark` |
| الوسائط | `audio_player_widget`، `video_player_widget` (+ ملء الشاشة)، `video_preview_dialog` | أسطح `mediaScrim` مقصودة، عناصر `mediaForeground`/`mediaAccent`، زر تشغيل بتدرج البراند، حالات خطأ/تحميل بأسطح موضوعية |
| إنشاء قصيدة | `create_poem_screen`، `video_compression_dialog`، `video_source_dialog` | صوت=tertiary، فيديو=info، موسيقى=tertiary كصبغات دلالية (خلفية/حد/نص) بدل `Colors.purple/cyan` الخام، حقول بأميري للمتن و`poetryText` |
| تفاصيل/بحث/تنبيهات | `poem_details_screen`، `search_screen`، `notifications_screen` | متن بشري `poetrySurface`/`poetryText`، بطاقة صوت `tertiaryContainer`، بحث بحقول وشرائح وتبويبات دلالية، شارات أنواع إشعارات بألوان دلالية على صبغات |
| الملف | `profile_screen`، `edit_profile_screen` | هيدر `brandGradient` بنص `brandOnGradient`، إحصائيات وشرائح مدارس بـ`brandContainer`، حقول وشارة كاميرا دلالية |
| الأرشيف | 6 ملفات `poetry_archive` | ألوان أنواع الملاحظات دلالية (info/tertiary/warning/success/brandText) كصبغات لا كخلفيات صلبة بنص أبيض |

قرار لوني موحّد: ألوان الحالات الخام المتعددة (like/comment/share/
purple/cyan…) لا تُستخدم خلفيات صلبة مع نص أبيض أبداً؛ إما حاوية دلالية
مقترنة بنصها (`*Container`/`on*Container`)، أو صبغة شفافة من اللون
الدلالي مع نص/أيقونة بنفس اللون. سناكبارات أُعيدت لثيم `SnackBar`
المركزي المعكوس بدل ألوان خام لكل موضع.

## التحقق المنفَّذ فعلاً (داخل هذه البيئة)

1. **مسح صفري للألوان الثابتة**: `grep` على كل `lib/**/*.dart` خارج
   الملفات المركزية الثلاثة (`app_semantic_colors`، `app_colors`،
   `app_theme`) —: **صفر** استعمالات `Colors.*` (عدا `Colors.transparent`
   المحايدة ثيمياً)، صفر `AppColors.*`، صفر `Color(0x…)`.
2. **تدقيق أسماء الوصول**: استخراج كل `context./ctx./semantic.` المستعمل
   ومطابقته مع getters الامتداد وحقول الرموز — اكتُشفت وأُصلحت 5 ثغرات
   (`errorContainerColor`، `onErrorContainerColor`، `iconSecondary`،
   `shadowColor` أُضيفت للامتداد؛ `semantic.primaryText` صُحّح إلى
   `textPrimary`). النتيجة النهائية: صفر أسماء مفقودة.
3. **فحص `const` الخاطئ**: ماسح يفحص كل تعبير `const X(…)` ويطابق
   الأقواس — اكتُشف وأُصلح 4 مواضع (`const Text`/`const Icon`/
   `const TextStyle` بألوان ديناميكية في auth×2، ضغط فيديو، أرشيف).
   النتيجة: صفر مخالفات.
4. **توازن الأقواس بدلتا**: لكل ملف معدّل، فروق عدّ `{}`/`()`/`[]`
   بين HEAD والحالي متطابقة (عدا `theme_provider.dart` المعاد كتابته
   كلياً في مرحلة سابقة — فُحص يدوياً سطراً سطراً وهو متوازن البنية).
5. **مراجعة الاستدعاءات**: لا مستدعٍ يمرر `isDark` بعد اليوم للودجتات
   المنزوعة البارامتر (`AudioPlayerWidget`/`VideoPlayerWidget`/
   `AdvancedInteractionsWidget`/`TextHighlighterWidget`)؛ الاختبارات
   الحالية لا تمس واجهات الثيم.

## ما تعذّر — بصدق

- **`flutter analyze` / `flutter test` / البناء: لم تُشغَّل.** بيئة
  التنفيذ بلا Flutter/Dart SDK، والشبكة الخارجية محصورة بمضيفات
  (GitHub/npm/PyPI) تمنع جلب SDK من `storage.googleapis.com` وجلب
  الحزم من `pub.dev` (تجارب موثقة: فشل SSL إلى المضيفين، و404 لمسار
  خاطئ). لذلك لم يُتحقق من الترجمة — قد يكشف analyze أخطاء متبقية
  (احتمالات معروفة: أسماء أنواع ثيمات بين إصدارات Flutter،
  و`withValues` يتطلب Flutter ≥ 3.22، و`TabBar.dividerColor`).
- **اختبارات تبديل يدوية على جهاز: لم تُنفَّذ** لعدم توفر جهاز/محاكٍ.
  قائمة التحقق اليدوية عند أول تشغيل على SDK حقيقي:
  1. تبديل فاتح→داكن→نظام من الإعدادات وإعادة تشغيل التطبيق (الوضع
     الثلاثي يُستعاد بما فيه `system`).
  2. دوران نظام الجهاز بين فاتح/داكن أثناء وضع «نظام».
  3. كل الشاشات: الرئيسية (بطاقات/فلاتر/درج/شريط سفلي)، البحث،
     التفاصيل (صوت/فيديو/تعليقات)، الإنشاء (معاينة فيديو/ضغط)،
     الإشعارات، الملف، الأرشيف، المصادقة، التعليقات، السبلاش.
  4. حالات: تحميل (shimmer)، خطأ، فارغ، أوفلاين — في الوضعين.
  5. خطوط Cairo/Amiri وRTL سليمة؛ أيقونات الشريط العلوي للهاتف
     مقروءة فوق الخلفيات الجديدة في الوضعين.
  6. `flutter analyze` ثم إصلاح أي تحذيرات قبل الدمج للإنتاج.

## ملاحظات متبقية معروفة

- ألوان وسائل الإعلام (`mediaScrim` وأخواتها) داكنة قصدياً في الوضعين
  لأن سطح الفيديو/المعاينة داكن بطبيعته — لكنها الآن رموز مركزية
  قابلة للضبط من مكان واحد.
- `Colors.transparent` ما تزال في مواضع خلفية/ظل شفاف محايدة الوضعين.
- الخطوط القاهرة/أميري الصريحة (`fontFamily`) ما تزال في مواضع نصية
  متخصصة (عناوين أميري/متن) مع بقاء خط الثيم العام Cairo.
- مجلدات/ملفات Firebase المعزولة (I-01 في التدقيق) خارج نطاق الثيم
  ولم تُلمس.
