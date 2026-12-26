# Comprehensive Project Technical Audit & Documentation

## تقرير التدقيق الهندسي والتقني الشامل — مشروع Qased (قاصد)

| البند | القيمة |
|------|--------|
| اسم المشروع | Qased — قاصد (يظهر في واجهة التطبيق باسم «اتحاد الشعراء») |
| نوع التدقيق | تدقيق ثابت (Static Audit) للكود والإعدادات والاعتماديات والاختبارات |
| نطاق الفحص | `lib/` كاملاً (122 ملف Dart شامل المولّد)، `test/`، `supabase/migrations/`، `pubspec.yaml/lock`، إعدادات المنصات، الأصول، قواعد Firestore/Storage الموجودة في الجذر |
| قيد بيئة | لا يوجد Flutter/Dart SDK في بيئة التدقيق؛ لم يُشغَّل أي بناء أو اختبار. كل الأعداد والاستنتاجات ثابتة من قراءة الكود وتتبع الاستيرادات والوصولية (Reachability) |
| تعديلات على الكود | لا شيء — هذا التقرير توثيقي فقط |
| تصنيفات الحالة | **مكتمل محلياً** / **مكتمل مشروطاً بالسحابة** / **جزئي** / **واجهة دون تنفيذ** / **ميت/معزول** / **غير موجود** |

---

## 1) الملخص التنفيذي (Executive Summary)

### 1.1 ما المشروع؟

**Qased (قاصد)** تطبيق Flutter لمنصة شعرية عربية اجتماعية، موجّه للشعراء والقرّاء العرب. يتيح نشر القصائد بثلاثة أنواع (شعر حر، شعر عمودي/كلاسيكي، نثر) كنصوص أو تسجيلات صوتية يقرأها الشاعر أو مقاطع فيديو، مع تفاعلات اجتماعية (إعجاب/حفظ/مشاركة/مشاهدة/تعليقات/متابعة) وأرشيف شعري خاص بالملاحظات والتحليلات، وبحث محلي/سحابي، وملفات شخصية، وإشعارات داخل التطبيق، وإعدادات وثيم فاتح/داكن.

الهدف المعلن في `pubspec.yaml` هو «منصة شعرية عربية تجمع الشعراء من مختلف الدول». المشكلة التي يعالجها عملياً هي تمكين الشعراء العرب من نشر أعمالهم وبناء جمهور، مع عمل محلي قوي دون إنترنت (قراءة/كتابة/بحث/أرشفة) ثم مزامنة لاحقة للسحابة عند التوفر. الفئة المستهدفة ظاهرة من التصميم: مستخدمون عرب للهواتف الذكية، بواجهة عربية RTL، وخطوط Cairo/Amiri، وتسميات «شاعر/قارئ».

### 1.2 أهم الوظائف كما هي في الكود فعلاً

- **الأساس المحلي (Local-First) منفّذ بعمق**: قاعدة SQLite عبر Drift بـ22 جدولاً (`lib/core/database/app_database.dart`، `schemaVersion = 2`)، ومستودعات (`PoemsRepository`, `SocialRepository`, `ArchiveRepository`, `UsersRepository`, `NotificationsRepository`, `MiscRepository`) تكتب محلياً فوراً داخل معاملات وتُسجّل عمليات المزامنة في `sync_queue`، ثم ترفع عبر `SyncManager` بأولويات وإعادة محاولة أسّية حتى 3 محاولات، ومدير رفع وسائط مستقل (`MediaUploadManager`).
- **طبقة سحابة Supabase مكتملة كودياً لكنها معطّلة افتراضياً**: `SupabaseConfig` يقرأ `SUPABASE_URL`/`SUPABASE_ANON_KEY` من `--dart-define` و`isConfigured=false` عند غيابهما؛ عندها يرمي كل نداء سحابي `SupabaseNotConfiguredException` ويكمل التطبيق محلياً. توجد هجرات SQL متسقة مع مخطط SQLite (`supabase/migrations/20261219000001_initial_schema.sql`، `...02_rls_policies.sql`، `...03_bump_counter.sql`) وسياسات RLS ودالة عدّادات `bump_counter`.
- **شاشات رئيسية موصولة ببيانات حقيقية** عبر `ServiceLocator` (تجميع يدوي) والمزوّدات: الرئيسية بتدفق `watchFeed`، التفاصيل، إنشاء القصيدة (نص/صوت/فيديو)، البحث، الأرشيف الشعري، الإعدادات، الإشعارات، الملف الشخصي (جزئياً — انظر أدناه).
- **مصادقة مزدوجة مقصودة التصميم**: سحابية عبر Supabase Auth (`lib/core/services/auth_service.dart`) وحسابات محلية صريحة على الجهاز (`signUpLocal`/`signInLocal` في `AuthProvider`) بحالة `localOnly` لا تُقدَّم كسحابية. لا تُخزَّن كلمات مرور محلياً في المسار النشط.

### 1.3 التقنيات المستخدمة

Flutter/Dart (بيئة Dart `^3.6.1`، و`pubspec.lock` يشترط Flutter `>=3.27.0`)، `provider` لإدارة الحالة، Drift/SQLite محلياً، Supabase (PostgreSQL + Auth + Storage) سحابياً خلف بوابة تهيئة، SharedPreferences+Hive كبيئة تخزين قديمة تُرحَّل إلى SQLite، `record`/`audioplayers` للصوت، `image_picker`/`video_player`/`video_compress` للوسائط والفيديو، `share_plus` لمشاركة الملاحظات، `google_fonts` (Cairo/Amiri) للخطوط. التفاصيل والإصدارات في القسم 10.

### 1.4 التقييم العام ونضج المشروع

المشروع في مرحلة **ما قبل إنتاج متقدمة تقنياً على مستوى طبقة البيانات المحلية، وغير جاهز للإطلاق** بحالته الحالية:

- نقاط قوته الحقيقية: تصميم Local-First متماسك (معاملات ذرية، Tombstones، Idempotency، طابور مزامنة بأولويات، تعارضات محفوظة لا تُفقد، مخططا SQLite/PostgreSQL متطابقان في 21 جدولاً مشتركاً + `local_sessions` محلية فقط، RLS مدروسة)، واختبارات ثابتة غزيرة لطبقتي البيانات والقاعدة (123 حالة `test()`/`testWidgets` مُحصاة ثابتاً في 16 ملف اختبار + ملفي قاعدة اختبار)، وانضباط جيد في عدم اختلاق السحابة عند غيابها.
- نقاط ضعفه الحاسمة: بقاء جزيرة Firebase قديمة تستورد حزماً محذوفة من `pubspec` فتكسر `flutter analyze` (12 ملفاً، 18 استيراداً) وإن كانت غير قابلة للوصول من نقطة دخول التطبيق؛ غياب تهيئة Supabase الفعلية وهجرة إنشاء دلو التخزين؛ واجهات غير موصولة (تبويبات قصائد/محفوظات/إعجابات الملف الشخصي فارغة دائماً، فلاتر الرئيسية لا ترشّح فعلياً، إعجاب/رد التعليقات بأزرار ميتة)؛ مخاطر أمنية عند التفعيل (دخول محلي بالبريد فقط إن أُبقي في الإنتاج، جلسة SharedPreferences مكشوفة، تنفيذ `bump_counter` لغير المسجلين، سياسات RLS متساهلة لجداول المزامنة، روابط وسائط موقعة لمدة 10 سنوات)؛ وغياب صلاحيات iOS/macOS الوسائطية وCI.

**التقييم التقني العام: 5/10 كمنتج قابل للإطلاق اليوم، مقابل 7/10 كأساس معماري لو اكتمل الانتقال إلى Supabase وحُذفت البقايا.** أنصح بعدم الإطلاق قبل إغلاق أولويات P0 في خطة الطريق (القسم 13).

---

## 2) تحليل البنية المعمارية (System Architecture)

### 2.1 النمط المعماري الفعلي

المعمارية **طبقية عملية (Pragmatic Layered) قريبة من Clean Architecture دون طبقة Domain منفصلة**:

1. **العرض**: شاشات `lib/features/*` (Scans Stateful) + مزودات Provider في `lib/core/providers/*` تحمل حالة الواجهة وتستدعي المستودعات.
2. **التنسيق/التجميع**: `ServiceLocator` (Singleton يدوي، `lib/core/data/di/service_locator.dart`) يبني القاعدة المحلية ومصادر البيانات المحلية/البعيدة (Supabase) والمستودعات ومديري المزامنة، ويبدأ المزامنة التلقائية وترحيل التخزين القديم عند الإقلاع.
3. **المستودعات**: `lib/core/data/repositories/*` — نقطة القرار Local-First: القراءة من SQLite دائماً، الكتابة محلياً + تسجيل عملية في طابور المزامنة، والسحب من السحابة كمحاولة أفضل جهد (Best-effort) لا تُسقط المحلي عند الفشل.
4. **مصادر البيانات**: واجهات `lib/core/data/datasources/remote/remote_data_sources.dart` بتنفيذ Supabase واحد نشط (`supabase_remote_data_sources.dart`)، وتنفيذات محلية فوق Drift في `datasources/local/*` فوق قاعدة مشتركة `BaseLocalDataSource` (تسجيل طابور + تعارضات).
5. **التخزين**: SQLite (Drift، WAL، ملف `qased.db`) هو المصدر التشغيلي؛ SharedPreferences/Hive طبقة قديمة متوازية تُرحَّل مرة واحدة إلى SQLite عبر `LegacyDataMigrator`؛ ملفات الوسائط على نظام الملفات وتُرفع إلى Supabase Storage عند التهيئة.
6. **المزامنة**: `SyncManager` (طابور) + `SyncHandlers` (معالجات per-entity) + `MediaUploadManager` (رفع ملفات) + `ConnectivityService` (فحص Socket إلى 8.8.8.8/1.1.1.1 كل 10 ثوانٍ).
7. **النماذج والمحوّلات**: نماذج تطبيق (`PoemModel`, `UserModel`, `CommentModel`, `PoetryNote`) تخدم العرض والمزامنة معاً، ومحوّلات (`entity_mappers.dart`, `supabase_row_mappers.dart`) بين الصفوف وJSON وصفوف PostgreSQL.

### 2.2 إدارة الحالة والاتصال بين الطبقات

- **الحالة**: Provider/ChangeNotifier لـ7 مزودات مسجلة في `main.dart` (`ThemeProvider`, `SettingsProvider`, `AuthProvider`, `InteractionsProvider`, `SearchProvider`, `ConnectivityProvider`, `PoetryArchiveProvider`) إضافة إلى `Provider<AuthService>`. بعض الشاشات تتجاوز المزودات وتقرأ المستودعات مباشرة عبر `ServiceLocator` مع `StreamBuilder` (الرئيسية والملف الشخصي).
- **قنوات البيانات**: تدفقات Drift (`watchFeed`, `watchComments`, `watchNotes`...) لحظية دون إنترنت؛ المستودعات تطلب `requestDrain()` بعد كل كتابة؛ السحب السحابي يحدث عند `refresh*` وعند البحث/التعليقات/الإشعارات كـbest-effort ثم يُعاد البث محلياً.
- **الاتجاهات**: الاعتماد الأساسي للداخل سليم (شاشات ← مزودات ← مستودعات ← مصادر بيانات)، لكن توجد انتهاكات عملية: مزودات تبني المستودعات من `ServiceLocator.instance` داخل منشئها افتراضياً، وشاشات تستورد `ServiceLocator` مباشرة، و`AuthProvider` يمزج `AuthService` و`SessionService` و`OfflineDataService` (ذاكرة قديمة) ومستودع SQLite معاً، و`NotificationService` Singleton يصل `ServiceLocator` مباشرة.

### 2.3 التوجيه والتنقل

`MaterialApp` بلا `go_router` رغم إعلانه في `pubspec.yaml` (غير مستورَد إطلاقاً). التنقل مختلط:

- مسارات مسماة في `main.dart`: `/splash`, `/auth`, `/home`, `/create-poem`, `/profile`, `/search`, `/notifications`, `/settings`.
- نقطة الدخول الفعلية `_RootPage` تختار بين `AuthScreen` و`EnhancedHomeScreen` حسب `AuthProvider.isAuthenticated` (وتشمل `localOnly` و`offlineAuthenticated`).
- أغلب التنقل الداخلي `MaterialPageRoute` مباشر (التفاصيل، التعليقات، الإنشاء، الأرشيف...) — لا يوجد حارس مسارات (Route Guard) ولا روابط عميقة ولا صفحة 404.
- شاشة البداية `SplashScreen` مسار مسجل لكنها **لا تقع في التدفق الطبيعي** (الإقلاع يذهب لـ`_RootPage`) ولو فُتحت تدفع `/auth` بعد 3 ثوانٍ دون فحص جلسة — بقايا قديمة.

### 2.4 الالتزام بـSOLID وClean Architecture

| المبدأ | الحكم | الدليل |
|-------|-------|--------|
| SRP | جيد في طبقة البيانات، ضعيف في العرض | مستودعات ومصادر بيانات أحادية المسؤولية؛ مقابل شاشات ضخمة (`create_poem_screen.dart` 1505 سطر، `home_screen.dart` 1501) و`AuthProvider` (493 سطر) يدير جلسات وسحابة ومحلية وتخزيناً قديماً معاً |
| OCP | جيد للمزامنة | خريطة معالجات `buildSyncHandlers` قابلة للإضافة دون تعديل المحرك |
| LSP | مقبول ظاهرياً | تنفيذ Supabase يطابق واجهات Remote؛ لا توجد مخالفات ظاهرة ثابتاً |
| ISP | جيد | واجهات Remote مقسمة حسب التجميع (قصائد/مستخدمون/تعليقات/تفاعلات/أرشيف/إشعارات/إعدادات) |
| DIP | جزئي | المستودعات تعتمد تجريدات وتُحقن عبر المنشئ والاختبارات تُحقن وهمياً؛ لكن المزودات والشاشات تعتمد `ServiceLocator` الخرساني افتراضياً |
| Clean Architecture | شبه تطبيق | لا توجد طبقة Domain/UseCases؛ النماذج نفسها كيانات عرض وقاعدة ومزامنة — مقبول عملياً لكنه يربط الواجهة بشكل الصفوف |

### 2.5 مخطط المعمارية

```mermaid
flowchart TB
    UI[شاشات lib/features]
    PR[مزودات Provider<br/>Auth / Interactions / Search<br/>Archive / Settings / Theme]
    SL[ServiceLocator<br/>تجميع يدوي Singleton]
    REPO[المستودعات<br/>Poems / Social / Archive<br/>Users / Notifications / Misc]
    LDS[مصادر محلية Drift]
    RDS[مصادر بعيدة Supabase]
    DB[(SQLite qased.db<br/>22 جدولاً - WAL)]
    SYNC[SyncManager + Handlers<br/>MediaUploadManager]
    PG[(PostgreSQL Supabase<br/>21 جدولاً + RLS + bump_counter)]
    ST[(Supabase Storage<br/>bucket poems-media)]
    AUTH[Supabase Auth]
    LEG[SharedPreferences + Hive<br/>قديم - يُرحَّل إلى SQLite]
    CONN[ConnectivityService<br/>Socket ping 8.8.8.8 / 1.1.1.1]
    MEDIA[تسجيل/صوت/فيديو<br/>record / image_picker / video_compress]

    UI --> PR --> SL --> REPO
    UI -.استدعاء مباشر عند الحاجة.-> SL
    REPO --> LDS --> DB
    REPO --> RDS --> PG
    REPO --> SYNC --> RDS
    SYNC --> ST
    RDS --> AUTH
    LEG -.ترحيل مرة واحدة.-> LDS
    CONN -.يبوّب المزامنة والسحب.-> SYNC
    MEDIA --> UI
    MEDIA --> SYNC
```

### 2.6 مخطط تدفق البيانات

```mermaid
flowchart LR
    subgraph ReadPath[مسار القراءة]
        S[شاشة] -->|Stream/Future| R1[مستودع]
        R1 --> LP[(SQLite)]
        R1 -.سحب best-effort عند الاتصال.-> RP[(PostgreSQL)]
        RP -.upsertFromPull<br/>دون علّ تعديلات معلّقة.-> LP
        LP --> S
    end
    subgraph WritePath[مسار الكتابة Local-First]
        S2[شاشة/مزود] -->|save/create/like...| R2[مستودع]
        R2 -->|معاملة ذرية| TX[(صف + sync_queue)]
        TX --> DRAIN{SyncManager<br/>متصل؟}
        DRAIN -->|نعم| H[Handler]
        H --> PUT[رفع Supabase<br/>idempotent]
        PUT -->|نجاح| DONE[سطر synced<br/>عملية done]
        DRAIN -->|لا/فشل| Q[يبقى pending/failed<br/>backoff ثم dead]
    end
    subgraph MediaPath[مسار الوسائط]
        CAP[اختيار/تسجيل ملف] --> FILE[(ملف محلي)]
        FILE --> PM[(poem_media<br/>مسار + حالة رفع)]
        PM --> MU[MediaUploadManager]
        MU -->|عند التهيئة فقط| BUCKET[(Storage)]
        BUCKET -->|رابط موقّع| POEM[تحديث صف القصيدة<br/>ثم طابور مزامنة]
    end
```

### 2.7 مخطط اعتماديات الوحدات

```mermaid
flowchart TB
    MAIN[main.dart]
    FEAT[features/*]
    PROV[core/providers]
    SL[core/data/di/service_locator]
    REPOS[core/data/repositories]
    LCL[core/data/datasources/local]
    REM[core/data/datasources/remote<br/>Supabase فقط في المسار النشط]
    DB[core/database<br/>Drift + G.dart]
    SYNC[core/data/sync]
    MAP[core/data/mappers]
    MOD[core/models]
    SUPASRV[services/supabase_service<br/>auth_service / storage_upload]
    LEGACY[خزائن قديمة<br/>LocalStorage / Session / Offline]
    FIRE[جزيرة Firebase<br/>firebase_* / firestore_* 12 ملفاً]
    PKG[(حزم Firebase<br/>محذوفة من pubspec)]

    MAIN --> FEAT & PROV & SL & SUPASRV & LEGACY
    FEAT --> PROV
    FEAT -.مباشر أحياناً.-> SL
    PROV --> SL
    SL --> REPOS & SYNC & LCL & REM
    REPOS --> LCL & REM & SYNC
    LCL --> DB & MAP
    REM --> MAP & MOD & SUPASRV
    SYNC --> REM & DB
    MAP --> MOD & DB
    FIRE -.تستورد فقط داخل الجزيرة.-> PKG
    FIRE -.غير قابلة للوصول من main.-> FIRE
```

---

## 3) تحليل هيكل المشروع والملفات

الحالة: **نشط** = في مسار التطبيق الفعلي من `main.dart`؛ **نشط مشروط** = يعمل فقط عند تهيئة Supabase؛ **قديم متوازٍ** = ما زال يُستخدم في مسارات محدودة رغم وجود بديل SQLite؛ **ميت/معزول** = غير قابل للوصول من نقطة الدخول؛ **مولّد** = لا يُعدَّل يدوياً.

| المسار | الوظيفة والمسؤوليات | يعتمد على | الحالة | ملاحظات تقنية |
|--------|---------------------|-----------|--------|---------------|
| `lib/main.dart` | إقلاع: تهيئة تخزين قديم، بوابة Supabase، طبقة Local-First، إشعارات؛ تسجيل المزودات ومسارات MaterialApp و`_RootPage` | ServiceLocator, SupabaseService, NotificationService | نشط | `home=_RootPage`؛ المسارات المسماة لا حارس لها؛ Splash خارج التدفق |
| `lib/core/config/supabase_config.dart` | قراءة `SUPABASE_URL`/`SUPABASE_ANON_KEY` من dart-define وحارس `isConfigured` | — | نشط مشروط | بلا مفاتيح = الوضع المحلي فقط |
| `lib/core/data/di/service_locator.dart` | تجميع يدوي Singleton: DB ومصادر محلية/بعيدة ومستودعات ومديرا مزامنة؛ ترحيل قديم عند الإقلاع وتفعيل المستخدم | Drift, Supabase remotes, Legacy migrator | نشط | يبدأ AutoSync (60ث) ورفع وسائط (90ث)؛ `initForTesting` لحقن وهمي |
| `lib/core/database/app_database.dart` | تعريف Drift بـ22 جدولاً، نسخة مخطط 2، WAL، فتح `qased.db` | جداول فرعية + `app_database.g.dart` | نشط | `AppDatabase.instance` الثابت لا يستخدمه المسار النشط (ينشئ Locator نسخة مباشرة) |
| `lib/core/database/app_database.g.dart` | كود Drift مولّد (~751KB) | build_runner/drift_dev | مولّد | يجب إعادة توليده في CI عند أي تغيير مخطط |
| `lib/core/database/database_constants.dart` | تحويلات Enum↔DB وحالات مزامنة/رؤية وأولويات طابور وأسماء جداول | — | نشط | أولويات: مستخدمون ثم قصائد فتعليقات فتفاعلات فإشعارات |
| `lib/core/database/database_tables/users_tables.dart` | جداول Users / LocalSessions / UserSettings (UUID، عدادات، Tombstone) | Drift | نشط جزئياً | `LocalSessions` معرّف ومختبَر لكن الجلسة الفعلية في SharedPreferences |
| `lib/core/database/database_tables/poems_tables.dart` | Poems + PoemMedia بفهارس وقيود CHECK وحالات رفع | Drift | نشط | `visibility` موجود هنا ولا يصل نموذج التطبيق (انظر القسم 5) |
| `lib/core/database/database_tables/social_tables.dart` | Comments, CommentLikes, Likes, SavedPoems, Shares, Views, Follows, Notifications | Drift | نشط | مفاتيح فريدة ثنائية تفرض Idempotency؛ بلا FK من الطرف غير المحلي عمداً |
| `lib/core/database/database_tables/archive_tables.dart` | PoetryNotes, Collections, CollectionPoems, Drafts, SearchHistory | Drift | نشط جزئياً | Collections/Drafts بلا واجهة (القسم 12) |
| `lib/core/database/database_tables/sync_tables.dart` | SyncQueue, SyncMetadata, SyncConflicts, MigrationLog | Drift | نشط جزئياً | `SyncMetadata` غير مستخدم فعلياً؛ فهرس نشط فريد جزئي يُنشأ في الترحيل |
| `lib/core/database/migrations/migration_strategy.dart` | `onCreate` + ترحيل v1→v2 (`lastAttemptAt`) + PRAGMAs سلامة | Drift | نشط | لا ترحيلات مستقبلية بعد؛ قاعدة «إضافة فقط» موثقة |
| `lib/core/data/datasources/local/base_local_data_source.dart` | تسجيل عمليات الطابور (دمج نشط) + حفظ/تسوية تعارضات | Drift, UUID | نشط | الكتابة والطابور في المعاملة نفسها |
| `lib/core/data/datasources/local/poems_local_data_source.dart` | تغذية/بحث/تفاصيل/حفظ/حذف ناعم + أعلام liked/saved بدفعة واحدة + سحب دون علّ معلّق | Drift, mappers | نشط | بحث بـ`LIKE %q%` بلا FTS؛ لا ترشيح حسب `visibility` محلياً |
| `lib/core/data/datasources/local/social_local_data_source.dart` | تعليقات وإعجاباتها وتفاعلات ومتابعة بعدّادات ذرية | Drift | نشط | إعجاب التعليق موجود هنا وRemote، لكن أزرار الواجهة ميتة |
| `lib/core/data/datasources/local/users_local_data_source.dart` | مستخدمون، حساب محلي `local_only`، بحث محلي، حذف محلي/سحابي | Drift | نشط | الدخول المحلي بالبريد فقط (بلا كلمة مرور) — مخاطرة إنتاج |
| `lib/core/data/datasources/local/archive_local_data_source.dart` | ملاحظات + مجموعات محلية | Drift | نشط جزئياً | المجموعات بلا صف مزامنة (localOnly موثق ومختبَر) |
| `lib/core/data/datasources/local/notifications_local_data_source.dart` | إشعارات محلية CRUD + عدّ غير المقروء | Drift | نشط | تعليقات قديمة تذكر FCM رغم حذفه |
| `lib/core/data/datasources/local/settings_local_data_source.dart` | إعدادات لكل مستخدم كمفاتيح/قيم + بث + طابور | Drift | نشط | مصدر SQLite للإعدادات بجانب Bootstrap في SharedPreferences |
| `lib/core/data/datasources/local/drafts_local_data_source.dart` | مسودات + سجل بحث | Drift | نشط جزئياً | سجل البحث موصول؛ المسودات بلا واجهة |
| `lib/core/data/datasources/remote/remote_data_sources.dart` | 7 واجهات بعيدة مجردة (`Poems/Users/Comments/Interactions/Archive/Notifications/Settings`) | models | نشط | فصل نظيف يسمح بالوهمي في الاختبارات |
| `lib/core/data/datasources/remote/supabase_remote_data_sources.dart` | تنفيذ Supabase: PostgREST + RPC عدّادات + Tombstone عند الحذف | SupabaseService, mappers | نشط مشروط | العدّاد يُرفع فقط عند إدراج فعلي (upsert ignore-duplicates) |
| `lib/core/data/datasources/remote/firebase_remote_data_sources.dart` | تنفيذ Firebase قديم للواجهات نفسها | خدمات Firebase | ميت/معزول | لا يستورده أي ملف نشط؛ يستورد حزماً محذوفة |
| `lib/core/data/mappers/entity_mappers.dart` | نماذج ↔ صفوف Drift ↔ JSON مزامنة | Drift, models | نشط | `PoemModel.toCompanion` يفرض `visibility='public'` دائماً |
| `lib/core/data/mappers/supabase_row_mappers.dart` | صفوف PostgreSQL ↔ نماذج + `sanitizeSearchQuery` + معرّفات صفوف حتمية | models | نشط مشروط | التنقية تزيل `,()\%_` من استعلامات `or()` |
| `lib/core/data/repositories/base_repository.dart` | قاعدة: DB + SyncManager + `currentUserId` قابل للضبط + `requestDrain` | Drift, Init | نشط | `currentUserId` حالة عالمية قابلة للتسرب بين حسابات |
| `lib/core/data/repositories/poems_repository.dart` | قراءة بث محلي + سحب best-effort + كتابة Local-First | local/remote/connectivity | نشط | أخطاء السحابة تُلتقط صامتاً في السحوبات |
| `lib/core/data/repositories/social_repository.dart` | تعليقات/تفاعلات/متابعة | local/remote/connectivity | نشط | يعتمد `currentUserId` المربوط بـ`AuthProvider._activateUser` |
| `lib/core/data/repositories/archive_repository.dart` | ملاحظات ومجموعات محلية | local/remote | نشط جزئياً | لا واجهة للمجموعات |
| `lib/core/data/repositories/users_repository.dart` | مستخدمون وإعدادات وحسابات محلية وبحث مستخدمين | local/settings/remote | نشط | بحث المستخدمين عند خطأ سحابة يعيد `[]` بدل بديل محلي |
| `lib/core/data/repositories/notifications_repository.dart` | سحب إشعارات + قراءة محلية؛ بلا طابور رفع | local/remote | نشط جزئياً | لا منتج داخلي للإشعارات |
| `lib/core/data/repositories/misc_repository.dart` | مسودات وسجل بحث | local | نشط جزئياً | مسودات بلا واجهة/مزامنة |
| `lib/core/data/sync/sync_manager.dart` | محرك طابور: أولوية، استرداد running، Backoff، حد 50/دفعة، تنقية done، بث حالة | Drift, Connectivity | نشط | أحد أنضج ملفات المشروع؛ بلا واجهة حالة مخصصة ظاهرة للمستخدم |
| `lib/core/data/sync/sync_handlers.dart` | 10 معالجات: poem/user/comment/like/saved/share/view/follow/note/settings | remote interfaces | نشط مشروط | تحديث تعليق بلا تنفيذ بعيد (يُعلَّم synced دون رفع) |
| `lib/core/data/sync/media_upload_manager.dart` | طابور ملفات: حجز، رفع، إرفاق رابط، إعادة محاولة | Drift, StorageUpload عبر Locator | نشط مشروط | إرفاق الرابط يدرج عملية update جديدة دائماً (لا دمج) |
| `lib/core/data/migration/legacy_data_migrator.dart` + `legacy_store.dart` | ترحيل SP+Hive إلى SQLite قابل للاستئناف عبر `migration_log` | LocalStorage, Drift | نشط | سليم التصميم؛ لا يحذف المصدر القديم |
| `lib/core/models/*.dart` | Poem/User/Comment/PoetryNote + `PoemSource` بواجهة عرض | — | نشط | `PoemModel.legacy` ميت ويحتوي روابط وهمية؛ الصور البديلة من pravatar |
| `lib/core/providers/auth_provider.dart` | حالات مصادقة صريحة + سحابة/محلية + ربط مستودعات | Auth/Session/Offline/Locator | نشط | يجمع 4 مصادر حالة؛ `localOnly` يمر عبر `isAuthenticated` |
| `lib/core/providers/interactions_provider.dart` | حالة تفاعلات متفائلة فوق المستودعات | Social/Poems repos | نشط | اشتراك اتصال غير محفوظ للإلغاء |
| `lib/core/providers/search_provider.dart` | بحث قصائد بتدفق SQLite + شعراء + سجل، Debounce ‏300ms | Poems/Users/Misc | نشط | `loadMorePoems` Stub (لا ترقيم) |
| `lib/core/providers/poetry_archive_provider.dart` | ملاحظات: CRUD/بحث/فلاتر/مفضلة/تصدير/رابط مشاركة | Archive repo | نشط | رابط المشاركة `qased.app` غير موصول براوتينج |
| `lib/core/providers/settings_provider.dart` | إعدادات: Bootstrap SP ← SQLite ← سحابة؛ كتابة مزدوجة | LocalStorage/Users repo | قديم متوازٍ + نشط | `resetSettings` (غير موصولة بواجهة) تمسح كل SP |
| `lib/core/providers/theme_provider.dart` | وضع فاتح/داكن/تلقائي من SP | LocalStorage, LoggerService | قديم متوازٍ | مفتاح `dark_mode` نفسه الذي يكتبه SettingsProvider |
| `lib/core/providers/connectivity_provider.dart` | غلاف واجهة حول ConnectivityService | ConnectivityService | نشط | حالة متكررة مع الخدمة الأصلية |
| `lib/core/services/supabase_service.dart` | بوابة عميل Supabase: تهيئة مشروطة واستثناء صريح | supabase_config | نشط مشروط | تصميم ممتاز «لا اتصال صامت» |
| `lib/core/services/auth_service.dart` | Supabase Auth + صف users + حذف ناعم | Supabase, mappers | نشط مشروط | حذف Auth الفعلي يحتاج Edge Function (موثق) |
| `lib/core/services/session_service.dart` | جلسة ملف المستخدم في SharedPreferences + انتهاء 24 ساعة زمني | SharedPreferences | قديم متوازٍ | لا تحقق خادمي؛ الأسماء/البريد مكشوفة بالتخزين |
| `lib/core/services/offline_data_service.dart` | ذاكرة SP قديمة: مستخدمون/قصائد/معلّقات قوائم | LocalStorageService | قديم متوازٍ | ما زال `AuthProvider` يكتب/يقرأ منه بجانب SQLite |
| `lib/core/services/local_storage_service.dart` | غلاف SP+Hive (قيم وكائنات وترحيل) | shared_preferences, hive_flutter | قديم متوازٍ | `clearAll` يمسح مخزن SP كاملاً |
| `lib/core/services/connectivity_service.dart` | Socket ping إلى DNS عام كل 10 ثوانٍ + بث حالة | dart:io | نشط | غير متوافق مع Web؛ اشتراكات عدة مستمعين |
| `lib/core/services/notification_service.dart` | إشعارات داخل التطبيق فوق SQLite (بلا FCM) | Notifications repo/Locator | نشط جزئياً | `initialize` بلا دفع خارجي؛ التحديث عند فتح الشاشة فقط |
| `lib/core/services/storage_upload_service.dart` | رفع إلى bucket `poems-media` تحت مجلد uid + رابط موقّع 10 سنوات | SupabaseService | نشط مشروط | لا هجرة SQL تنشئ الدلو/سياساته في المستودع |
| `lib/core/services/audio_recording_service.dart` / `audio_upload_service.dart` | تسجيل m4a محلي / تحقق صيغة وحجم ورفع | record, audioplayers, StorageUpload | نشط مشروط | الرفع يحتاج جلسة سحابية؛ المحلي يبقى ملفاً |
| `lib/core/services/video_selection_service.dart` / `video_service.dart` / `video_compression_service.dart` | اختيار فيديو (≤10 دقائق) + تحقق (≤500MB) + ضغط حقيقي + رفع | image_picker, video_player, video_compress | نشط مشروط | الضغط فعلي عبر `VideoCompress`؛ المؤجل يرفع الأصلي لا المضغوط |
| `lib/core/services/image_upload_service.dart` / `image_cache_service.dart` | رفع صور Firebase / كاش صور | firebase_storage / cache_manager | ميت/معزول | صفر مراجع نشطة؛ أحدهما يستورد Firebase محذوفاً |
| `lib/core/services/app_logger.dart` / `logger_service.dart` | سجلان متوازيان بـ`print` | — | نشط/قديم | طباعة دائمة حتى في Release وتسريب بريد في السجلات |
| `lib/core/services/error_handler.dart`, `firebase_*.dart`, `firestore_*.dart`, `interactions_service.dart`, `poetry_archive_service.dart`, `storage_service.dart`, `sync_service.dart`, `mock_auth_service.dart` | جزيرة Firebase/المحاكاة القديمة (خدمات ومفاتيح نائبة وبيانات تجريبية) | حزم Firebase محذوفة | ميت/معزول | 12 ملفاً؛ لا يصلها `main.dart` (تحليل وصولية) لكنها تكسر التحليل الثابت |
| `lib/core/theme/app_theme.dart` + `app_colors.dart` | ثيما Material3 فاتح/داكن ولوحة ألوان وخطوط Cairo/Amiri عبر GoogleFonts | google_fonts | نشط | القسم الأول من الملف كود معلّق مكرر؛ التهيئة تعتمد شبكة/كاش خطوط |
| `lib/core/widgets/*.dart` | عناصر مشتركة: شعار مستخدم فعلياً، مؤشر أوفلاين مستخدم؛ البقية شبه مهجورة | theme extensions | جزئي | `PoemCardWidget` غير مستخدم؛ `index.dart` التجميعي بلا مستورد |
| `lib/core/utils/image_helper.dart` | صور شبكة بكاش مع Fallback | cached_network_image | نشط جزئياً | يقبل http فقط؛ الافتراضي `default_poem_image.png` غير موجود |
| `lib/features/splash/splash_screen.dart` | شعار + تأخير 3 ثوانٍ ثم `/auth` | animate_do | ميت عملياً | مسجل كمسار فقط؛ بلا فحص جلسة |
| `lib/features/auth/auth_screen.dart` | دخول/إنشاء (سحابي + حوارات محلية صريحة بعد الفشل) + استعادة كلمة مرور | AuthProvider | نشط مشروط/محلي | تحقق كلمة مرور غير متناسق (دخول ≥6 مقابل إنشاء ≥8) |
| `lib/features/home/home_screen.dart` | هيكل تبويبات (رئيسية/بحث/إشعارات/ملف) + درج + زر إنشاء + بث تغذية/قديم مزدوج | Poems repo مباشرة | نشط جزئياً | الفلاتر لا ترشّح؛ حدود 20 ثابتة بلا ترقيم |
| `lib/features/home/widgets/enhanced_poem_card.dart` / `poem_card.dart` | بطاقتا قصيدة متوازيتان بتفاعلات مدمجة | InteractionsProvider | نشط | تكرار سلوك/تصميم؛ القائمة (⋮) في الثانية ميتة |
| `lib/features/home/widgets/video_player_widget.dart` / `video_preview_dialog.dart` / `audio_player_widget.dart` | مشغلات فيديو وصوت | video_player/audioplayers | نشط | مشغل الصوت يحمّل بتأخير وهمي 800ms ثم يشغّل URL فقط |
| `lib/features/poem_details/poem_details_screen.dart` | تفاصيل من نسخة مُمررة + عدّادات/تعليقات/إعجاب/حفظ/مشاركة (حافظة) | InteractionsProvider | نشط جزئياً | زر عدّاد التعليقات وردّ/إعجاب التعليق بلا أفعال؛ لا تحرير/حذف قصيدة للمالك |
| `lib/features/comments/comments_screen.dart` | قائمة تعليقات + إضافة | InteractionsProvider | نشط جزئياً | إعجاب وردّ TODO ميتان؛ لا حذف تعليق في الواجهة رغم جاهزية الطبقة |
| `lib/features/create_poem/create_poem_screen.dart` + حوارات الفيديو | إنشاء قصيدة: عنوان/نص/نوع/وسوم + تسجيل صوت + اختيار/ضغط/رفع فيديو + مفتاح موسيقى | Poems repo, MediaUploadManager, خدمات وسائط | نشط جزئياً | الموسيقى الخلفية تُحفظ كـ`music_placeholder_url` — رابط وهمي فعلي |
| `lib/features/search/search_screen.dart` | نتائج قصائد/شعراء وسجل أخير | SearchProvider | نشط | حدّ نتائج وبلا ترقيم حقيقي |
| `lib/features/profile/profile_screen.dart` | رأس ملف + متابعة + 3 تبويبات | Users repo stream + Offline قديم | جزئي مختل | قوائم التبويبات لا تُحمَّل أبداً؛ حالة المتابعة لا تُستعلَم عند الفتح |
| `lib/features/profile/edit_profile_screen.dart` | تحرير اسم/بلد/نبذة/مدارس/صورة | AuthProvider + StorageUpload | نشط جزئياً | صورة الحساب المحلي لا تُحفظ محلياً (تُبقى القديمة) |
| `lib/features/notifications/notifications_screen.dart` | قائمة وتعليم كمقروء | NotificationService | نشط جزئياً | لا تحديث لحظي/دفع؛ يعتمد صفوفاً لا منتج لها في المستودع |
| `lib/features/settings/settings_screen.dart` | ثيم/إشعارات/خصوصية/خروج | Theme+Settings providers | نشط جزئياً | مفاتيح الخصوصية/الإشعارات تُحفظ ولا تُفرض في أي استعلام |
| `lib/features/poetry_archive/*.dart` | أرشيف ملاحظات: قائمة/تفاصيل/إضافة-تحرير/بحث/فلاتر/إحصاءات/ربط قصائد | ArchiveProvider | نشط | رابط المشاركة وهمي؛ الإحصاءات من الذاكرة المحلية الحالية |
| `supabase/migrations/*.sql` | مخطط PostgreSQL + RLS + `bump_counter` | — | نشط مشروط | بلا هجرة Storage bucket؛ سياسات جداول مزامنة متساهلة |
| `firestore.rules` / `storage.rules` | قواعد مصدر Firebase السابق | — | ميتة مرجعية | لا مصدر Firebase مهيأ؛ تضلل المراجع إن بقيت دون فهرسة كأرشيف |

---

## 4) تحليل الوظائف والميزات (Feature Analysis)

| الميزة | الهدف | الواجهات والملفات المسؤولة | الخدمات ومصدر البيانات | طريقة التنفيذ | الحالة | المشكلات والقيود |
|-------|-------|------------------------------|------------------------|---------------|--------|------------------|
| بوابة الدخول والإقلاع | اختيار الرئيسية أو المصادقة حسب الجلسة | `main.dart:_RootPage` | `AuthProvider` + `SessionService` (SP) | تفحص الجلسة المحفوظة وحالة الاتصال ثم تعرض الشاشة | مكتملة محلياً | `isAuthenticated` يشمل المحلي؛ Splash خارج التدفق |
| إنشاء/دخول سحابي | حساب حقيقي على Supabase Auth + صف User | `auth_screen`, `auth_service`, `auth_provider` | Supabase Auth + جدول users | `signInWithPassword`/`signUp` ثم قراءة/إنشاء صف المستخدم؛ بلا Fallback وهمي | مكتملة مشروطاً بالسحابة | معطلة افتراضياً بلا مفاتيح؛ البريد التأكيدي يحتاج إعداد خادم |
| استعادة كلمة المرور | إرسال بريد إعادة التعيين | `auth_screen` حوار + `AuthService.resetPassword` | Supabase Auth | `resetPasswordForEmail` برسائل عربية مفصلة | مكتملة مشروطاً بالسحابة | تعتمد قوالب/روابط Supabase الخارجية؛ بلا صفحة إعادة تعيين داخل التطبيق (لا توجد) |
| حساب محلي على الجهاز | تجربة/تطوير دون سحابة بموافقة صريحة | حوارات `auth_screen`, `signUpLocal/signInLocal`, `UsersLocalDataSource` | SQLite بحالة `local_only` | إنشاء UUID محلي `local_...` وحفظ بلا طابور؛ الدخول بالبريد فقط | مكتملة محلياً (وضع تطوير) | **خطرة إنتاجياً**: بلا كلمة مرور — من يملك الجهاز يدخل بأي بريد موجود |
| التغذية الرئيسية | أحدث القصائد مع سحب سحابي عند التوفر | `home_screen` (StreamBuilder + Legacy Future) | `PoemsRepository.watchFeed/refresh` ← SQLite/PostgreSQL | بث محلي حي + `refresh(limit:20)` عند التحميل | مكتملة محلياً/مشروطاً | حدّ 20 بلا ترقيم؛ مساران Stream/Legacy متوازيان؛ الفلاتر لا تعمل |
| فلاتر الرئيسية (نوع/مفضلة) | ترشيح التغذية حسب النوع | `HomeFilters` + `_onFilterSelected` | لا مصدر — حالة اختيار فقط | تحدّث `_filterSelection` بصرياً فقط والبث يبقى `watchFeed` غير المرشّح | **واجهة دون تنفيذ** | الاختيار لا يغيّر أي استعلام؛ `getByType` في المستودع غير مستخدم من الشاشة |
| تفاصيل قصيدة وعدّادات | عرض كامل + إعجاب/تعليقات/حفظ/مشاركة/مشاهدة | `poem_details_screen` | `InteractionsProvider` ← `SocialRepository` ← SQLite | نسخة مُمررة للعرض الأولي ثم تحميل عدّادات وتعليقات محلياً وتسجيل مشاهدة | جزئية | البيانات الأولية نسخة لا تُحدَّث بث حي؛ زر عدّاد التعليقات بلا فعل؛ لا أفعال مالك (تحرير/حذف) |
| إعجاب/إلغاء قصيدة | تفاعل أساسي بعدّاد دقيق | بطاقتا القصيدة + التفاصيل | `SocialLocalDataSource` + Remote + RPC | صف فريد (user,poem) + تحديث متفائل في المزود + رفع Idempotent | مكتملة محلياً/مشروطاً | — |
| حفظ/إلغاء حفظ | مكتبة شخصية للمستخدم | البطاقتان + التفاصيل | `saved_poems` محلي/سحابي | تبديل متفائل وصف فريد | مكتملة في الطبقة، **جزئية في العرض** | تبويب «المحفوظات» في الملف الشخصي لا يعرض المحفوظات |
| مشاركة قصيدة | نشر خارجي + تسجيل مشاركة | البطاقتان + التفاصيل | حافظة نصية + صف `shares` | التعليقات/التفاصيل: نسخ نص للحافظة وتسجيل عدّاد؛ لا نية مشاركة نظامية للقصائد | جزئية | لا روابط قصيدة قابلة للفتح؛ المشاركة النظامية (`share_plus`) مستخدمة للملاحظات فقط |
| تعليقات: عرض وإضافة وحذف | نقاش على القصيدة | `comments_screen` + قسم التفاصيل | `SocialRepository` + SQLite/Remote | إضافة محلية فورية بعدّاد ورفع؛ حذف Tombstone جاهز في الطبقات | جزئية | واجهة الحذف غير موجودة رغم جاهزية Provider/Repo؛ الإضافة تعمل |
| إعجاب/رد على تعليق | تفاعل متداخل | أزرار داخل `comments_screen`/التفاصيل | `likeComment` موجود؛ الردود غير منفذة نموذجاً | أزرار `onTap` فارغة أو `TODO` صريح | **واجهة دون تنفيذ** | DB فيه `parent_comment_id` لكن `CommentModel` بلا والد والردود تُفقد في المزامنة |
| متابعة شاعر | بناء جمهور | `profile_screen._toggleFollow` | `SocialRepository.follow/unfollow` | صف متابعة + طابور + عدّادات؛ زر يعرض «متابعة/إلغاء» | جزئية | الحالة الأولية `isFollowing=false` دائماً عند الفتح — إن كان متابَعاً أصلاً ينعكس السلوك عند أول نقرة |
| بحث قصائد وشعراء وسجل | اكتشاف محتوى | `search_screen`, `SearchProvider` | SQLite (`watchSearch`) + سحابة best-effort + `search_history` | تنقّص 300ms؛ قصائد ببث محلي؛ شعراء سحابة/محلي؛ سجل في SQLite | مكتملة محلياً/مشروطاً | بحث `LIKE %q%` بلا FTS ولا تطبيع عربي؛ «تحميل المزيد» Stub؛ شعراء الأوفلاين يعتمدون المخزّن فقط |
| إنشاء قصيدة نصية | نشر بعنوان/نص/نوع/وسوم | `create_poem_screen` | `PoemsRepository.createPoem` | حفظ محلي فوري + طابور رفع؛ تُعرض في التغذية فوراً محلياً | مكتملة محلياً/مشروطاً | لا اختيار رؤية (كل شيء public) ولا تحرير لاحق من الواجهة |
| تسجيل وقراءة صوتية | قصيدة صوتية بصوت الشاعر | إنشاء: `AudioRecordingService`؛ عرض: `AudioPlayerWidget` | ملف محلي ← رفع Storage ← URL في `audioUrl` | تسجيل m4a، تحقق ≤100MB، رفع فوري أو مؤجل عبر `poem_media` | جزئية مشروطة | التشغيل في البطاقة من URL سحابي فقط؛ قبل اكتمال الرفع لا يظهر المشغل؛ تأخير تحميل وهمي 800ms |
| فيديو قصيدة | اختيار/ضغط/رفع/تشغيل فيديو | حوارات إنشاء + `VideoPlayerWidget` | `image_picker`, `video_compress`, Storage | اختيار ≤10د، تحقق ≤500MB، ضغط حقيقي، رفع فوري/مؤجل، مشغل مدمج وملء شاشة | جزئية مشروطة | المؤجل عند فشل الرفع يرسل الأصلي لا المضغوط؛ بلا مصغّرات/مدة محفوظة من الإنشاء |
| موسيقى خلفية | مرافقة موسيقية للقصيدة | مفتاح تبديل في الإنشاء | لا مصدر | عند التفعيل يُحفظ حرفياً `'music_placeholder_url'` | **واجهة برابط وهمي محفوظ** | يُفسد معنى `hasMusic` وقد يصل للسحابة كقيمة حقيقية؛ لا اختيار ولا رفع ولا تشغيل منفصل |
| ملف شخصي وعرض عام | هوية شاعر وقصائده وإحصاءات | `profile_screen` | بث Users repo + Offline قديم عند الخطأ | `refreshUser` ثم بث SQLite؛ رأس وإحصاءات ومتابعة تعمل | جزئية مختلة | تبويبات القصائد/المحفوظات/الإعجابات: الأولى قائمة فارغة دائماً (لا تُحمَّل)، والأخريان حالتا فراغ ثابتتان |
| تحرير ملف شخصي وصورة | اسم/بلد/نبذة/مدارس/صورة | `edit_profile_screen`, `AuthProvider.updateProfile` | SQLite + Users repo + Storage للصورة | حفظ محلي فوري ثم محاولة خادم؛ الصورة ترفع سحابياً عند الاتصال والجلسة السحابية | جزئية مشروطة | الحساب المحلي: اختيار صورة جديدة يُتجاهل ويُحتفظ بالقديمة برسالة؛ بلا حفظ محلي للملف |
| إعدادات وثيم | مظهر وإشعارات وخصوصية | `settings_screen`, `SettingsProvider`, `ThemeProvider` | SP Bootstrap + SQLite `user_settings` + سحابة | حفظ مزدوج محلي/طابور؛ ثيم يقرأ SP عند الإقلاع | جزئية | مفاتيح `profile_public`/`showEmail`/تنبيهات المؤلفين تُحفظ ولا تُفرض في أي قراءة/إرسال لعدم وجود منتج إشعارات |
| خروج وحذف حساب وخروج محلي | إنهاء جلسة وحذف منطقي | إعدادات/ملف + `AuthProvider` | Supabase/Auth + SQLite | سحابي: Soft-delete صف users + SignOut؛ محلي: حذف محلي كامل | جزئية مشروطة | حذف مستخدم Auth الفعلي غير منفذ (يحتاج Edge Function/service_role موثقاً) |
| إشعارات داخل التطبيق | قائمة أحداث للمستخدم | `notifications_screen`, `NotificationService` | سحب من جدول notifications ← SQLite | تحميل عند فتح الشاشة + تعليم مقروء محلي؛ لا Realtime | جزئية تعتمد خدمة غير موجودة | لا كود ينتج الإشعارات عند إعجاب/تعليق/متابعة، ولا دفع FCM/APNs؛ التعليقات القديمة تذكر FCM خلافاً للقرار الموثق |
| أرشيف شعري (ملاحظات) | دفتر شاعر: مسودات أفكار/اقتباسات/تحليلات | `poetry_archive_screen`, `add_poetry_note_screen`, `statistics_screen` | `ArchiveRepository` ← SQLite + سحابة | CRUD كامل محلياً مع بحث/فلاتر/مفضلة/وسوم/مزاج/إلهام/ربط قصائد (منتقي حقيقي) | مكتملة محلياً/مشروطاً | رابط المشاركة `https://qased.app/...` وهمي بلا راوتينج؛ المشاركة تحمل نصاً لا فتحاً فعلياً |
| إحصاءات الأرشيف | ملخص نشاط الملاحظات | `statistics_screen` | `PoetryArchiveProvider` من الذاكرة الحالية | عدّ حسب نوع/فئة وأحدث ملاحظات من قائمة محمّلة | جزئية | تعتمد قائمة Provider المحمّلة لا استعلاماً مستقلاً |
| مجموعات ومسودات قصائد | تنظيم أرشيف وحفظ مسودات | لا شاشات | جداول + مصادر محلية + مستودعات + اختبارات | Collections محلية بلا مزامنة؛ Drafts محلية بلا مزامنة | **Backend-only / بلا واجهة** | لا يمكن الوصول إليها من التطبيق؛ جداول سحابية موجودة بلا منتج |
| وضع عدم الاتصال والترحيل | عمل كامل دون إنترنت + نقل بيانات قديمة | ServiceLocator + Migrator | SQLite + SP/Hive مصدر | طوابير تنتظر؛ ترحيل قابل للاستئناف بـ`migration_log` دون حذف المصدر | مكتملة محلياً | مخازن قديمة تبقى متوازية بعد الترحيل (Service الجلسة/الأوفلاين) |
| روابط عميقة/مشاركة قصيدة برابط | فتح قصيدة/ملاحظة من رابط خارجي | لا يوجد | — | لا `go_router` فعلي ولا Universal Links | غير موجودة | روابط الملاحظات المولّدة شكلية |
| إشراف/إبلاغ/حظر | سلامة مجتمع | لا يوجد | — | لا جداول ولا شاشات | غير موجودة | ضرورية قبل أي إطلاق اجتماعي |

### رحلة المستخدم الفعلية

```mermaid
flowchart TD
    A[إقلاع التطبيق] --> B[_RootPage يفحص AuthProvider]
    B -->|بلا جلسة| C[شاشة المصادقة]
    B -->|جلسة سحابية/محلية/أوفلاين| H[الرئيسية]
    C -->|دخول أو إنشاء سحابي| H
    C -->|فشل السحابة ثم موافقة صريحة| L[حساب محلي على الجهاز] --> H
    C -->|نسيت كلمة المرور| R[بريد إعادة تعيين Supabase]
    H --> F[التغذية watchFeed]
    H --> S[البحث]
    H --> N[الإشعارات]
    H --> P[الملف الشخصي]
    F -->|نقر قصيدة| D[التفاصيل: إعجاب/حفظ/مشاركة حافظة/تعليقات/مشاهدة]
    H -->|زر الإنشاء| CP[إنشاء قصيدة نص/صوت/فيديو]
    CP -->|نشر| F
    H -->|الدرج| AR[الأرشيف الشعري]
    AR --> AN[ملاحظة + ربط قصائد + تصدير/مشاركة نصية]
    P -->|تعديل| EP[تحرير الملف]
    H -->|الدرج| ST[الإعدادات والثيم والخروج]
```

> ملاحظة صدق: `SplashScreen` ليست خطوة في هذه الرحلة الطبيعية رغم تسجيل مسارها.

---

## 5) تحليل قاعدة البيانات وتخزين المعلومات

### 5.1 قواعد البيانات والمخازن المستخدمة فعلياً

| المخزن | أين | دوره | حالة التهيئة |
|--------|-----|------|---------------|
| SQLite عبر Drift (`qased.db`، WAL) | `lib/core/database/app_database.dart` | المصدر التشغيلي المحلي لكل الوظائف | يعمل افتراضياً دون مفاتيح |
| PostgreSQL عبر Supabase | `supabase/migrations/*.sql` | سحابة اختيارية: جداول محتوى/تفاعلات + Auth + RPC عدّادات | كود وهجرات موجودان، التفعيل يحتاج مفاتيح وبيئة Supabase — افتراضياً **غير مهيأة** |
| Supabase Storage (bucket `poems-media`) | `storage_upload_service.dart` | ملفات صوت/فيديو وصور شخصية وروابط موقعة | الكود يفترض الدلو؛ لا هجرة SQL في المستودع تنشئه أو سياساته |
| SharedPreferences + Hive | `local_storage_service.dart` | مخزن قديم: جلسة ملف، كاش أوفلاين، Bootstrap ثيم/إعدادات | نشط متوازٍ ويُرحَّل إلى SQLite |
| نظام الملفات | مسارات `poem_media.local_path` وملفات التسجيل/الفيديو | ثنائيات الوسائط (لا ثنائيات في القاعدة) | نشط |

لا يوجد أي مصدر Firebase مهيأ: حزم Firebase محذوفة من الاعتماديات وبقيت قواعد `firestore.rules`/`storage.rules` وخدماتها كأرشيف معزول.

### 5.2 الجداول والعلاقات (SQLite: 22 — PostgreSQL: 21)

القاعدة المحلية والسحابية متطابقتان في 21 جدولاً بأسماء وحقول وقيود متناسقة؛ الفرق الوحيد `local_sessions` موجودة محلياً فقط لأن الجلسات المحلية لا تُرفع. التواريخ `BIGINT epoch ms UTC`، والمعرّفات `TEXT UUID` مشتركة، والحذف Tombstone (`is_deleted`/`deleted_at`)، وإصدارات تفاؤلية `version` للتعارضات.

| الجدول | المفتاح والحقول الجوهرية | العلاقات/القيود | ملاحظات |
|-------|--------------------------|------------------|---------|
| `users` | PK `id`؛ `username` فريد قابل للنull؛ name/email/avatar/profile_image؛ `user_type∈{poet,reader}`؛ bio/country؛ poetic_schools/awards JSON نصي؛ joined/created/updated_ms؛ عدّادات followers/following/poems ≥0؛ is_active/is_guest؛ version؛ sync_status؛ tombstone | لا FK واردة عليه من poems.poet_id عمداً | البريد بلا UNIQUE لجواز الضيف؛ صفوف تُسحب للعرض الديموغرافي فقط |
| `local_sessions` | PK=`user_id` FK→users cascade؛ نسخة عرض + `auth_state∈{signed_in_cloud,signed_in_local,guest,session_expired,signed_out}`؛ `last_server_check_at` | FK cascade | **غير مستخدم برمجياً**: الجلسة الفعلية في SharedPreferences، والجدول مختبَر مخططاً فقط |
| `user_settings` | PK مركب `(user_id,key)`؛ value نصي؛ updated/sync | FK→users cascade | إعدادات المستخدم؛ بجانبها Bootstrap SP للثيم |
| `poems` | PK id؛ poet_id بلا FK؛ poet_name/image مدعومة للعرض؛ title/content؛ poem_type/visibility/media_type مقيدة؛ description؛ audio/background_music/video URLs؛ tags JSON؛ عدّادات ≥0؛ tombstone؛ version؛ sync_status | فهارس poet/created/type/title/sync + بحث (title,content) | `visibility` لا يصل النموذج: المحوّل يفرض public دائماً |
| `poem_media` | PK id؛ poem_id FK cascade؛ local_path/remote_url؛ نوع مقيد؛ size/duration/hash؛ upload_status؛ retry | فهارس poem/status/hash | الوسائط النصية تبقى في `poems` URLs، وهذا الجدول لرفع مؤجل |
| `comments` | PK id؛ poem FK cascade؛ user_id بلا FK؛ user_name/image؛ content؛ `parent_comment_id`؛ likes_count؛ tombstone/version/sync | فهارس poem/user/parent | النموذج يفقد `parent` والردود المتعددة المستويات فعلياً |
| `comment_likes` | PK id؛ comment FK؛ user_id؛ فريد `(comment,user)` | Unique + cascade | التكرار مستحيل بنيوياً |
| `likes` / `saved_poems` / `shares` / `views` | PK id + user_id + poem_id FK cascade + created/sync | فريد `(user,poem)` لكل منها | دلالات Set؛ المشاهدة/المشاركة تحدث لكل مستخدم مرة واحدة |
| `follows` | PK id؛ follower/following بلا FK؛ created/sync | فريد الزوج + فهارس طرفين | العدّادات تُحدَّث محلياً وRPC سحابياً |
| `notifications` | PK id؛ recipient FK؛ sender nullable؛ نوع مقيد (like/comment/follow/message/mention/share/system)؛ reference_id؛ title/body/content؛ is_read | فهرس `(recipient,is_read,created)` | Server-authored بلا منتج داخل المستودع |
| `poetry_notes` | PK id؛ user FK؛ title/content؛ type/category مقيدة؛ mood/inspiration؛ tags/related JSON؛ مفضلة/عام؛ عدّادات؛ tombstone/version/sync | فهارس user/type/category/favorite | الأرشيف أنضج ميزات البيانات |
| `collections` / `collection_poems` | مالك FK؛ عنوان/وصف؛ PK مركب (collection,poem) يمنع التكرار | FK cascade | بلا واجهة ومزامنة المجموعات محلية فقط |
| `drafts` | PK id؛ user FK؛ title/content/type؛ media_path | فهرس user/updated | بلا واجهة ولا مزامنة |
| `search_history` | PK id؛ user FK؛ query؛ created | فهرس user/created | بديل SQLite لسجل SP القديم — موصول فعلياً |
| `sync_queue` | PK id العملية؛ entity_type مقيد؛ entity_id؛ operation؛ payload JSON؛ priority؛ retry/last_error؛ status (`pending/running/done/failed/dead`)؛ user_id | فهرس فريد جزئي نشط واحد لكل (entity,operation) | قلب المزامنة؛ الدمج عند enqueue |
| `sync_metadata` | PK entity_type؛ last_synced/cursor/status/error | — | **غير مستخدم**: لا أثر له في المستودعات رغم وجوده سحابياً ومحلياً |
| `sync_conflicts` | PK id؛ entity؛ local/remote payloads كاملة؛ resolution (`pending/local/remote/merged`) | فهارس entity/resolution | حفظ الخاسر ممتاز؛ تُسوّى تلقائياً كـlocal عند نجاح الرفع |
| `migration_log` | ترقيم داخلي؛ source (`hive/firebase`)؛ entity/status/error | فهرس source/status | جعل ترحيل SP/Hive قابلاً للاستئناف |

### 5.3 مخطط ERD

```mermaid
erDiagram
    USERS ||--o{ LOCAL_SESSIONS : "جلسة محلية (غير مستخدمة برمجياً)"
    USERS ||--o{ USER_SETTINGS : "إعدادات"
    USERS ||--o{ POETRY_NOTES : "ملاحظات"
    USERS ||--o{ COLLECTIONS : "مجموعات"
    USERS ||--o{ DRAFTS : "مسودات"
    USERS ||--o{ SEARCH_HISTORY : "سجل بحث"
    USERS ||--o{ NOTIFICATIONS : "يستلم (recipient)"
    POEMS ||--o{ POEM_MEDIA : "وسائط"
    POEMS ||--o{ COMMENTS : "تعليقات"
    POEMS ||--o{ LIKES : "إعجابات (user_id بلا FK)"
    POEMS ||--o{ SAVED_POEMS : "محفوظات"
    POEMS ||--o{ SHARES : "مشاركات"
    POEMS ||--o{ VIEWS : "مشاهدات"
    COMMENTS ||--o{ COMMENT_LIKES : "إعجابات تعليق"
    COMMENTS ||--o{ COMMENTS : "ردود (parent_comment_id)"
    COLLECTIONS ||--o{ COLLECTION_POEMS : "عناصر"
    POEMS ||--o{ COLLECTION_POEMS : "عضوية مجموعة"
    USERS ||--o{ FOLLOWS_FOLLOWER : "follower_id"
    USERS ||--o{ FOLLOWS_FOLLOWING : "following_id"
    FOLLOWS_FOLLOWER ||--|| FOLLOWS : "صف متابعة"
    FOLLOWS_FOLLOWING ||--|| FOLLOWS : "صف متابعة"
    SYNC_QUEUE }o--o{ POEMS : "عمليات (entity_id نصي)"
    SYNC_QUEUE }o--o{ USERS : "عمليات (entity_id نصي)"
    SYNC_CONFLICTS }o--o{ POEMS : "تعارض محفوظ"
```

> العلاقات غير المرسومة بـFK مقصودة: `poems.poet_id` وتعليقات/تفاعلات `user_id` وطرفا `follows` بلا FK لأن الطرف قد يكون غير محلي (محتوى Feed)؛ التكامل محفوظ بالفهارس والعدّادات المدعومة.

### 5.4 عمليات CRUD والمالكية والصلاحيات

- **محلياً**: كل كتابة في `db.transaction` تشمل الصف + عدّاداً + عملية طابور؛ الحذف التطبيقي Tombstone فقط. الحذف الفيزيائي مقصور على Cascade عند حذف أصل محلي فعلي (قصيدة/مستخدم) وعمليات الاختبار/الترحيل.
- **سحابياً (عند التفعيل)**: RLS مفعّلة على الجداول الـ21 مع سياسات مالك: الكتابة `auth.uid()=owner`، والمحتوى العام مقروء (`visibility='public' AND is_deleted=false`) أو المملوك للقراءة، والوسائط تُقرأ مع قصيدتها. العدّادات لا يرفعها العميل مباشرة على صفوف غيره بل عبر RPC `bump_counter` (SECURITY DEFINER بقائمة بيضاء) — تصميم سليم في الفكرة، وثغراته في القسم 8.
- **التحقق**: قيود CHECK على الأنواع والحالات وعدم سالبية العدّادات، مفاتيح فريدة تمنع التكرار، وفهارس على مسارات الاستعلام الأساسية. بحث سحابي بـ`ilike` بعد تنقية رموز PostgREST؛ بحث محلي بـ`LIKE %q%`.
- **تكرار/اتساق**: لا تكرار بنيوياً في التفاعلات بفضل الفريدة الثنائية؛ العدّادات نسخ مدعومة قد تنحرف محلياً/سحابياً عند فشل جزئي (الرفع المنفصل عن RPC) ولا توجد إعادة حساب دورية (Recount Job).
- **التخزين السحابي للملفات**: الدلو المتوقع `poems-media` بمسارات `{uid}/{folder}/...` وروابط موقعة طويلة الأمد — بلا هجرة إنشاء/سياسات في المستودع، أي أن رفع الوسائط **لا يمكن أن يعمل من المستودع وحده** مهما توفرت مفاتيح Supabase.

---

## 6) تحليل الخدمات وواجهات API والتكاملات

### 6.1 الخدمات الداخلية والخارجية

| الخدمة | النوع | آلية الاتصال | المعالجة/الأخطاء | الاعتماد على الإنترنت | الحالة |
|--------|-------|---------------|-------------------|------------------------|--------|
| `AuthService` | سحابي | Supabase Auth (`signInWithPassword`, `signUp`, `signOut`, `resetPasswordForEmail`) + صف `users` | `AuthException` تُترجم برسائل عربية؛ بلا أي Fallback وهمي | مطلوب للسحابي؛ بلا إنترنت تظهر رسالة واضحة وخيار محلي صريح لاحق | مكتملة مشروطاً |
| `SupabaseService` | بوابة داخلية | Singleton + `Supabase.initialize(publishableKey)` عند التهيئة | يرمي `SupabaseNotConfiguredException` صريحاً قبل التفعيل | — | ممتازة التصميم |
| مصادر Supabase البعيدة (7) | سحابي | PostgREST: `from/select/eq/order/limit/or-ilike` + `upsert(ignoreDuplicates)` + حذف Tombstone | المستودعات تلتقط أخطاء السحب وتبقي المحلي؛ الكتابات تبقى في الطابور | اختياري للقراءة؛ مطلوب للسحب/الرفع | مكتملة مشروطاً |
| RPC `bump_counter` | سحابي | `rpc('bump_counter', p_kind/p_id/p_delta)` فقط عند إدراج/حذف فعلي | إعادة المحاولة لا تضاعف العدّاد؛ `greatest(0,...)` يمنع السالب | مطلوب مع كل رفع تفاعل | مكتملة مشروطاً مع ثغرة صلاحيات (قسم 8) |
| `StorageUploadService` + مدير الوسائط | سحابي | رفع ملفات + `createSignedUrl(10 سنوات)`؛ واجهة `MediaUploader` قابلة للحقن | فشل/غياب ملف/نفاد محاولات موثّقاً في `poem_media`؛ تقدم 0/1 فقط صادقاً | مطلوب للرفع؛ المحلي يبقى `pending/failed` | مكتملة مشروطاً دون هجرة دلو |
| `SyncManager` + Handlers | داخلي | طابور SQLite ← معالج per-entity ← Remote | Backoff أسّي، `dead` بعد 3، استرداد `running`، بث حالة، تنقية done بعد 7 أيام | تتوقف عند الأوفلاين | مكتملة محلياً |
| `ConnectivityService` | داخلي/شبكة | `Socket.connect` إلى 8.8.8.8:53 و1.1.1.1:53 كل 10 ثوانٍ | يحدّث `isOnline` افتراضي `true` قبل أول فحص | يقيس وصولية DNS عام لا نطاق التطبيق | جزئية (هشة) |
| `SessionService` / `OfflineDataService` / `LocalStorageService` | داخلي قديم | SharedPreferences + Hive | انتهاء زمني 24 ساعة للجلسة غير المحلية | يعمل محلياً | قديمة متوازية |
| `NotificationService` | داخلي فقط | تحميل من المستودع وتعليم مقروء | ابتلاع أخطاء عند التحميل؛ بلا دفع | السحب عند التهيئة فقط | جزئية |
| التسجيل/الوسائط (Record/ImagePicker/VideoCompress) | نظام التشغيل | Plugins محلية ثم رفع | تحقق حجم/صيغة/مدة؛ فشل ضغط = استخدام الأصلي | لا إنترنت للالتقاط، مطلوب للرفع | مكتملة مشروطاً |
| مشاركة نظامية (`share_plus`) | نظام التشغيل | حزمة النص والرابط | — | لا | مستخدمة للملاحظات فقط |
| Firebase (Auth/Firestore/Storage/AppCheck) | خارجي قديم | حزم محذوفة من الاعتماديات | — | — | **ميتة كودياً** |
| HTTP/Dio/`go_router` | مكتبات معلنة | لا استيراد في `lib` | — | — | غير مستخدمة |

لا توجد أي Edge Functions أو Realtime Channels أو Webhooks في المستودع؛ الإشعارات وحذف مستخدم Auth الفعلي وبريد التأكيد كلها تعتمد إعدادات/كود خادم خارج المستودع.

### 6.2 مخطط تدفق المصادقة

```mermaid
flowchart TD
    A[إقلاع: SessionService من SharedPreferences] --> B{جلسة محلية صريحة؟}
    B -->|نعم| C[localOnly<br/>دون أي مطالبة سحابة]
    B -->|لا، جلسة محفوظة| D{متصل؟}
    D -->|نعم| E{isSessionValid؟<br/>طابع زمني أقل من 24 ساعة فقط}
    E -->|نعم| F[authenticated<br/>تُربط المستودعات بالمستخدم]
    E -->|لا| G[يمسح الجلسة: expired]
    D -->|لا| H[offlineAuthenticated<br/>بلا تحقق خادمي]
    B -->|لا جلسة| I[unauthenticated]
    I --> J[دخول/إنشاء سحابي]
    J -->|Supabase غير مهيأ أو فشل| K[حوارات صريحة: حساب محلي بالبريد فقط]
    J -->|حساب سحابي ناجح| F
    K --> C
    C --> L[كتابة SQLite local_only<br/>بلا طابور رفع]
    F -->|خروج| M[مسح SP + SignOut سحابي إن أمكن]
    C -->|خروج| M
```

> نقطة تدقيقية: «التحقق» عند الاتصال هنا زمني (24 ساعة) لا خادمي عبر Supabase؛ والجلسة المكشوفة في SharedPreferences هي مرجع `getUserSession` قبل أي تحقق.

### 6.3 مخطط تدفق المزامنة

```mermaid
flowchart TD
    A[كتابة محلية في معاملة] --> B[صف + enqueue في sync_queue<br/>أولوية حسب الكيان]
    B --> C[requestDrain]
    C --> D{ConnectivityService<br/>isOnline؟}
    D -->|لا| E[يبقى pending<br/>دورية كل 60 ثانية تنتظر]
    D -->|نعم| F[استرداد running المعلّق<br/>تنقية done الأقدم من 7 أيام]
    F --> G[اختيار بالترتيب priority ثم created_at<br/>حد 50 عملية/تفريغ]
    G --> H[Handler حسب entity_type]
    H -->|نجاح| I[delete/update Remote<br/>صف → synced + عملية → done<br/>تسوية تعارضات كـlocal]
    H -->|فشل| J[failed + retryCount + lastError<br/>Backoff 5s×2^n بحد 5 دقائق]
    J -->|3 محاولات| K[dead<br/>إعادة يدوية فقط]
    J -->|عودة اتصال/دورية| F
    L[إنشاء قصيدة بوسائط] --> M[عرض نصي فوراً + poem_media pending]
    M --> N[MediaUploadManager كل 90 ثانية]
    N -->|رفع ناجح| O[remote_url + حقن URL في القصيدة<br/>عملية update جديدة]
    O --> B
    N -->|فشل/بلا جلسة سحابية| M
```

### 6.4 سلوك الأوفلاين باختصار

القراءة والكتابة والبحث والأرشفة والتفاعلات والتعليقات والإعدادات تعمل فوق SQLite دون إنترنت؛ عند غياب Supabase أو الاتصال تتراكم الطوابير بأمان، وتُسحب البيانات عند التوفر دون علّ التعديلات المعلّقة (تُحفظ التعارضات). الاستثناءات: المصادقة السحابية، رفع أي ملف، سحب شعراء/محتوى غير مخزّن، وبريد استعادة كلمة المرور — وكلها تظهر كفشل صريح لا كنجاح وهمي.

---

## 7) تحليل الواجهات وتجربة المستخدم UI/UX

### 7.1 الشاشات ومسارات التنقل

| الشاشة | الوظيفة | تنقّل إليها | تفاعل/بيانات | الحالة |
|--------|---------|-------------|---------------|--------|
| Splash | شعار وانتظار | مسار `/splash` فقط | بلا بيانات، تدفع `/auth` بعد 3ث | خارج التدفق الطبيعي |
| Auth | دخول/إنشاء/محلي/استعادة | `_RootPage` أو مسار | فورمات + حوارات تأكيد محلية | نشيطة |
| Home (Enhanced) | تبويبات رئيسية/بحث/إشعارات/ملف + درج + FAB إنشاء | `_RootPage` أو `/home` | بث تغذية + فلاتر شكلية | نشيطة جزئياً |
| PoemDetails | تفاصيل وتفاعلات قصيدة | دفع مُمرّر من البطاقات/الملف/البحث | عدادات/تعليقات/إعجاب/حفظ/مشاركة | نشيطة جزئياً |
| Comments | تعليقات قصيدة وإضافتها | `PoemCard._handleComment` | إضافة تعمل | جزئية |
| CreatePoem | نشر نص/صوت/فيديو | FAB/درج/Home | خدمات وسائط + نشر محلي | نشيطة جزئياً |
| Search | قصائد وشعراء وسجل | تبويب الرئيسية أو `/search` | SearchProvider | نشيطة |
| Profile | هوية وتبويبات ومتابعة | تبويب أو `/profile` | بث مستخدم؛ قوائم ميتة | جزئية مختلة |
| EditProfile | تحرير هوية وصورة | زر الملف الحالي | AuthProvider/Storage | جزئية |
| Notifications | قائمة وتعليم مقروء | تبويب أو `/notifications` | NotificationService | جزئية |
| Settings | ثيم وتنبيهات وخصوصية وخروج | درج أو `/settings` | Settings/Theme providers | نشيطة جزئياً |
| PoetryArchive + Detail | ملاحظات بحثاً وفلترة وعرضاً | درج الرئيسية | ArchiveProvider | نشيطة |
| AddPoetryNote + SelectPoem + Statistics | كتابة ملاحظة وربط قصائد وإحصاءات | الأرشيف | ArchiveProvider/Poems repo | نشيطة |

### 7.2 تقييم UX

- **نقاط قوة**: عربية أصلية باتجاه RTL كامل (فرض `Directionality` في الجذر ومعظم الشاشات)، ثيم فاتح/داكن Material 3 بخطوط Cairo للنصوص وAmiri للعناوين الشعرية، ألوان ذهبية/كريمية متماسكة عبر `AppColors`، حالات تحميل/فراغ/خطأ موجودة في الرئيسية والبحث والتفاصيل والأرشيف والملف، شريط أوفلاين، اهتزازات خفيفة، حركة دخول للبطاقات، ومؤشرات نجاح/خطأ فورية (SnackBar).
- **تناسق**: متوسط؛ بطاقتا قصيدتين متوازيتان بتصميمين مختلفين (`EnhancedPoemCard` للتغذية، `PoemCard` للملف/البحث) وويدجت ثالث مهجور في `core/widgets`، وعناصر مشتركة كثيرة (`AppButton`, `AppCard`, `AppTextField`, `UnifiedAppBar`, `UserCard`) بلا استخدام فعلي فتتفرق الأنماط في الشاشات.
- **الاستجابة**: قائمة/شبكات مرنة بـ`Expanded`/`CustomScrollView` عموماً، لكن بلا نقاط توقف (Breakpoints) للوحي/التابلت، مع قفل اتجاه عمودي فقط من `main.dart`، وأحجام خط ثابتة كثيرة (الاسحقات ~737 موضع حجم/خط ثابت في مجلدات العرض)، وارتفاع تبويبات الملف الشخصي مرتبط بـ60% من الشاشة.
- **إمكانية الوصول**: ضعيفة؛ لا `Semantics`/`semanticLabel` مقصودة تقريباً، أيقونات كثيرة بلا تسميات، أهداف نقر صغيرة في أزرار التفاعل، أحجام خط 10–12 شائعة، واعتماد على اللون وحده أحياناً لحالة التفاعل.
- **اللغة**: واجهات عربية مُصلبة في الكود، مع `supportedLocales` عربية وإنجليزية لكن بلا ملفات ترجمة (لا ARB) وبفرض RTL حتى عند اختيار الإنجليزية — الإنجليزية إعداد اسمي فقط.
- **بيانات تجريبية**: لا قوائم قصائد مرمّزة في المسار النشط (القوائم الفارغة تُملأ من المستودعات)، لكن الصور البديلة الخارجية (pravatar) قد تظهر كشخص حقيقي، ورابط مشاركة الملاحظات شكلي، وموسيقى الإنشاء وهمية محفوظة.
- **هوية بصرية**: تناقض تسمية «اتحاد الشعراء» في عنوان التطبيق وشاشة البداية مقابل اسم مشروع Qased/قاصد، ووصف ويب افتراضي «A new Flutter project».

---

## 8) تحليل الأمان والحماية

### 8.1 نقاط القوة الموثقة

- لا أسرار حقيقية في الكود النشط: Supabase عبر dart-define، ومفتاح Firebase الوحيد الظاهر قيمة نائبة في ملف ميت (`AIzaSyDOCAbC...`).
- لا كلمات مرور في SQLite إطلاقاً؛ جدول الجلسات بلا أعمدة سرية؛ والحسابات المحلية بلا كلمة مرور أصلاً (وهي نقطة خطرها أدناه لا ميزة أمنية تشغيلية).
- RLS على كل جداول PostgreSQL مع مالكية كتابة؛ العدّادات عبر RPC بقائمة بيضاء؛ روابط Storage موقعة لا عامة.
- التزام الرفع بالجلسة السحابية: `StorageUploadService._uid` يرمي بلا مستخدم سحابي، والحساب المحلي لا يُرفع أبداً.

### 8.2 المخاطر والثغرات

| الخطر | الدليل | السيناريو | الخطورة |
|------|--------|-----------|---------|
| دخول محلي بالبريد فقط | `signInLocal` يبحث بالبريد ويفتح `localOnly` بلا أي سر | أي شخص يمسك جهازاً مفتوحاً/بيئة تطوير يدخل حساباً محلياً باسم صاحبه | **عالية إن أُبقي في الإصدار** |
| جلسة ملف مكشوفة وموثوقة محلياً | `SessionService` يحفظ الاسم/البريد/النبذة في SharedPreferences ويبني الجلسة منها؛ انتهاء 24 ساعة زمني | تعديل التخزين المحلي يغيّر الهوية المعروضة (وإن حمى RLS البيانات السحابية) | متوسطة/عالية |
| تنفيذ عدّادات لغير المسجلين | `GRANT EXECUTE ... TO anon` على `bump_counter` وقبول `p_delta` بقيمة حرة | أي حامل للمفتاح العام يضخّم/يصفّر عدّادات أي صف إن فُعّلت السحابة | عالية عند التفعيل |
| سياسات RLS متساهلة لجداول تشغيلية | `sync_metadata/sync_conflicts/migration_log`: `USING(true)` للمصادقين | قراءة/عبث بنسخ متعارضة ومؤشرات مستخدمين آخرين حال مزامنتها سحابياً | متوسطة/عالية |
| كشف بريد المستخدمين | `users_select_public USING(true)` + بحث سحابي بالبريد | أي حساب مسجل يجمع عناوين البريد عبر API رغم مفتاح `show_email` غير المفروض | متوسطة (خصوصية) |
| روابط وسائط موقعة 10 سنوات محفوظة في الصفوف | `signedUrlTtlSeconds = 3650 يوم` وتخزين URL في `poems` | تسريب صف = وصول عقد كامل؛ لا إلغاء قبل 10 سنوات | متوسطة |
| سجلات `print` دائمة وتسريب بريد | `AppLogger` يطبع دائماً و`AuthProvider` يسجل البريد | تسرب PII في سجلات المنصة/الدعم واحتمال إبطاء | متوسطة |
| حذف حساب غير مكتمل | Soft-delete لصف `users` + SignOut فقط | يبقى مستخدم Auth والبريد قابلاً لإعادة الاستخدام جزئياً ويبقى الأثر الامتثالي | متوسطة |
| صور بديلة خارجية | pravatar في النماذج | طلبات خارجية تكشف IP/وقت الاستخدام وتعرض شخصاً وهمياً كهوية | منخفضة/متوسطة |
| قواعد Firebase قديمة واسعة | `storage.rules` يسمح قراءة عامة لمسارات كثيرة و`firestore.rules` إنشاء قصائد لأي مسجل | إن فُعّل مشروع Firebase قديماً بنفس القواعد تصبح ثغرة | عالية مشروطة (غير مهيأ حالياً) |
| لا تشفير على مستوى التطبيق | SQLite وSP/Hive بصيغة واضحة | فقدان/Root الجهاز يكشف المحتوى المحلي كاملاً | متوسطة حسب نموذج التهديد |

### 8.3 المصادقة والتفويض والجلسات

- التفويض السحابي فعلي عبر JWT Supabase وRLS عند التفعيل — وهو التصميم الصحيح وحده ما يحمي البيانات متعددة المستخدمين.
- التفويض المحلي أحادي المستخدم بطبيعته داخل جهاز واحد؛ لا توجد أدوار (مشرف/مستخدم) ولا حظر ولا ترشيح محتوى.
- إدارة الرموز مفوّضة لحزمة Supabase، بينما تتبعها طبقة `SessionService` زمنية متوازية (24 ساعة) قد تتعارض مع انتهاء/تحديث JWT الحقيقي فتطرد مستخدمين صالحين أو تبقي expired أطول من اللازم أوفلاين.

---

## 9) تحليل الأداء والجودة

### 9.1 مؤشرات ثابتة مقاسة

- `lib/` يحتوي 122 ملف Dart (121 غير مولّد + `app_database.g.dart`) بحوالي **34,237 سطراً** غير مولّد. أكبر الملفات: `create_poem_screen.dart` (1505 سطر)، `home_screen.dart` (1501)، `auth_screen.dart` (1305)، `app_theme.dart` (1044)، `poem_details_screen.dart` (1006)، `poetry_archive_screen.dart` (906).
- تعقيد تقريبي مرتفع في شاشات العرض (مئات الشروط/التفرعات لكل ملف شاشة) مقابل طبقة بيانات منضبطة نسبياً.
- الاختبارات: **123 حالة** `test/testWidgets` في 16 ملفاً (عدّ ثابت) — تغطية قوية للمستودعات (Local-First/Offline/Failure/Recovery)، المزامنة (Backoff/Dead/Running recovery/Purge)، رفع الوسائط، الترحيل، مخطط/قيود/معاملات SQLite، بوابة Supabase والمحوّلات، والمصادقة المحلية. في المقابل اختبار واجهة دخان واحد فقط باسم مضلل («splash») وهو يبني `QasedApp` ولا يعرض شاشة البداية. لا اختبارات تكامل/منصة/صور ذهبية ولا تشغيل هنا للتحقق من النجاح الفعلي.
- `analysis_options.yaml` افتراضي (`flutter_lints` فقط) دون قواعد مشددة إضافية.

### 9.2 جودة الكود والصيانة

- **نقاط قوة**: فصل المستودعات والمصادر والمحوّلات، اختبارات غنية بالسلوك لا بالتنفيذ، تعليقات عربية توثّق قرارات (Local-First، Tombstones، Idempotency)، وعدم ادعاء اتصال عند غيابه.
- **تكرار**: بطاقتا قصيدة، سجلّا Logger، مخزنا SP/SQLite للجلسات والإعدادات بصورة متوازية، مسارا تغذية (Stream/Legacy) في الشاشة الرئيسية، نصف `app_theme.dart` الأول كود معلّق مكرر للثيمين، وخدمات Firebase/محاكاة ميتة كاملة.
- **معالجة أخطاء**: نمط «ابتلاع أخطاء السحب» (catch (_) {}) واسع في المستودعات — مبرر لاستمرارية المحلي لكنه يخفي أعطال التهيئة والشبكة عن القياس؛ لا Crash Reporting ولا تتبع عن بعد.
- **إدارة موارد**: مؤقتات مزامنة مدى الحياة مقصودة، لكن اشتراكات `ConnectivityService.startListening` في المزودات غير محفوظة للإلغاء؛ و`VideoCompress.compressProgress$` اشتراك بلا إلغاء صريح؛ وعمليات قصيرة بـ`Future.delayed` وهمية في مشغل الصوت وSplash.

### 9.3 الأداء والاستجابة وقابلية التوسع

- **إيجابيات**: WAL، فهارس على poet/created/type/title وحالات مزامنة، أعلام تفاعل بدفعة واحدة (لا N+1)، دفعات مزامنة محدودة (10 قراءة/50 تفريغاً)، ضغط طوابير، وبحث محلي كامل دون شبكة.
- **عنق الزجاجة عند النمو**: لا ترقيم بمؤشر (Cursor) في التغذية (20) والبحث (50) والتعليقات (كاملة) والملف الشخصي؛ بحث `LIKE '%q%'` لا يستخدم فهرس (title,content) بكفاءة ولا يدعم تطبيعاً عربياً/FTS؛ `sync_metadata` (المؤشرات) غير مستخدم؛ عدّادات مدعومة بلا Recount؛ وسحب تغذية بلا نوافذ زمنية.
- **ذاكرة وبطارية**: فحص Socket كل 10 ثوانٍ على مدار الساعة، بثوث SQLite عريضة على الشاشات، وبقاء ملفات فيديو أصلية كبيرة بعد الضغط/المؤجل.
- **قابلية توسع سحابية**: مخطط Postgres وRLS وRPC العدّادات صالحة للبداية، لكن السحب بـlimit ثابت وبحث `ilike` على نصوص كبيرة سيحتاج فهرساً نصياً (pg_trgm/FTS) وترقيماً عند آلاف المستخدمين.

---

## 10) تحليل الاعتماديات وبيئة التشغيل

### 10.1 اللغات والأطر والإصدارات

| البند | المعلن في المشروع | ملاحظة |
|-------|--------------------|--------|
| Dart SDK | `^3.6.1` في `pubspec.yaml`؛ القفل يسمح Dart `>=3.6.1 <4.0.0` | لا قيد Flutter صريح في pubspec نفسه |
| Flutter | `pubspec.lock` يشترط `>=3.27.0` | لم تُثبّت نسخة Flutter مرجعية (لا FVM/CI) |
| Android | namespace/applicationId `com.qased.app`؛ compile/targetSdk 35؛ minSdk 23؛ Java 17؛ Kotlin 2.2.20؛ NDK مذكور | توقيع الإصدار = Debug حالياً — غير صالح للنشر |
| iOS | Bundle `com.example.qased`؛ Deployment Target 12.0؛ عائلة iPhone+iPad | قالب افتراضي — يحتاج هوية ونشراً حقيقيين |
| منصات أخرى | مجلدات macOS/Linux/Windows/Web مولّدة | كود `dart:io`/Socket/ملفات يجعل Web غير مدعوم فعلياً؛ سطح المكتب غير مختبَر |
| Supabase | `supabase_flutter ^2.15.4` (قفل 2.15.4) | يُهيَّأ فقط بمفاتيح dart-define |
| Drift | `^2.24.0` معلناً (القفل 2.28.2) + `drift_dev/build_runner` | `app_database.g.dart` ملتزم في المستودع |

### 10.2 جدول الاعتماديات: معلنة مقابل مستخدمة فعلياً (استيراد ثابت)

| الحزمة | الإصدار المعلن/المقفل | مستخدمة في `lib`؟ | الحكم |
|--------|------------------------|-------------------|-------|
| provider | ^6.1.2 / 6.1.5+1 | نعم بكثافة | أساسية |
| drift (+sqlite3_flutter_libs) | ^2.24.0 / 2.28.2 | Drift نعم؛ sqlite3_flutter_libs لا استيراد مباشر | أساسية (الآخر تبعي منصة) |
| supabase_flutter | ^2.15.4 | نعم (5 ملفات نشطة + بوابة) | أساسية مشروطة |
| firebase_* (5 حزم) | **غير موجودة في pubspec/lock** | 12 ملفاً معزولاً تستوردها | **مكسورة التحليل الثابت** |
| go_router | ^14.6.2 / 14.8.1 | لا | غير مستخدمة — التنقل يدوي |
| http / dio | ^1.2.2 / ^5.7.0 | لا | غير مستخدمة — Supabase SDK فقط |
| lottie | ^3.1.3 | لا | غير مستخدمة (ولا أصول في assets/animations) |
| flutter_svg | ^2.0.10 | لا | غير مستخدمة |
| cupertino_icons | ^1.0.8 | لا | غير مستخدمة |
| google_fonts | ^6.2.1 | نعم (الثيم) | نشطة — خطوط شبكية/كاش |
| cached_network_image / flutter_cache_manager | نعم | نشطة للصور | — |
| shared_preferences / hive / hive_flutter | نعم الثلاث | SP وhive_flutter نعم؛ hive المباشر لا | قديمة متوازية |
| image_picker | ^1.1.2 (قفل 1.2.0) | نعم | وسائط |
| record / audioplayers | نعم | صوت | — |
| video_player / video_compress | نعم | فيديو | — |
| share_plus | ^12.0.1 | نعم (ملاحظات فقط) | جزئية الاستخدام |
| animate_do / shimmer / timeago / intl / uuid / path / path_provider / meta | نعم | عرض/أدوات | — |
| flutter_launcher_icons / drift_dev / build_runner / flutter_lints (dev) | نعم | أدوات توليد/تحليل | طبيعية |

### 10.3 المتغيرات البيئية والإعدادات الخارجية المطلوبة تشغيلياً

1. `--dart-define=SUPABASE_URL=...` و`--dart-define=SUPABASE_ANON_KEY=...` وإلا فالوضع محلي فقط.
2. مشروع Supabase: تطبيق الهجرات الثلاث، إنشاء دلو `poems-media` وسياساته (غير الموجودة كافي المستودع)، إعدادات Auth (تأكيد البريد، قوالب الرسائل، Redirect URLs)، وتفعيل RLS.
3. صلاحيات منصات: Android (تحقق من المانيفست المدمج للإنترنت/كاميرا/ميكروفون/صور)، iOS (أوصاف استعمال الكاميرا/الميكروفون/الصور غير موجودة حالياً)، macOS (Entitlements شبكة/كاميرا/ميكروفون غير مهيأة).
4. أصول معلنة في pubspec: `assets/images|icons|brand` موجودة جزئياً؛ و`assets/animations` و`assets/audio` **غير موجودة في الشجرة** رغم إعلانها — يجب إنشاؤها أو إزالة الإعلان قبل حكم البناء (تحقق تشغيلي لازم).
5. توقيع Android للإصدار هو Debug Config حالياً؛ لا CI ولا أوامر بناء موثقة داخل المستودع (توجد سكربتات إصلاح وملفات تحليل نصية قديمة في الجذر — أرشيف لا مصدر حقيقة).

---

## 11) سجل المشكلات والعيوب (Issues & Bugs)

الأولوية: **Critical** حرجة تمنع التحليل/الإطلاق أو تهدد أمناً جوهرياً؛ **High** وظيفة رئيسية مكسورة أو خطر عند التفعيل؛ **Medium** تدهور منتج/صيانة؛ **Low** تجميل/بقايا.

| # | المشكلة | الموقع | السبب المحتمل | التأثير | الأولوية | الحل المقترح |
|---|---------|--------|---------------|---------|----------|-------------|
| I-01 | جزيرة Firebase تستورد حزماً محذوفة | 12 ملفاً في `core/services/firebase_*` و`firestore_*` و`error_handler.dart` و`image_upload_service.dart` و`remote/firebase_remote_data_sources.dart` | حُذفت الحزم من pubspec/lock وبقي الكود | `flutter analyze` أحمر دائماً؛ أي استيراد مستقبلي يكسر البناء؛ تضليل الصيانة. (تحليل الوصولية: غير قابلة للوصول من `main.dart` فلا تكسر بناء نقطة الدخول حتماً) | **Critical** | حذف الجزيرة كاملة أو نقلها لأرشيف خارج `lib`؛ إعادة `analyze` نظيفاً في CI |
| I-02 | السحابة معطلة افتراضياً وبلا تهيئة جاهزة | `supabase_config.dart`, `supabase_service.dart` | مفاتيح dart-define غير موجودة في المستودع | لا حسابات سحابية ولا مزامنة ولا رفع خارج الصندوق؛ المنتج محلي فقط | **Critical** للإطلاق | تزويد مفاتيح عبر CI/متغيرات بيئة آمنة، تطبيق الهجرات، واختبار دخان سحابي end-to-end |
| I-03 | دلو التخزين وسياساته غير موجودة ككود | `storage_upload_service.dart` يفترض `poems-media`؛ لا هجرة في `supabase/migrations` | فجوة توثيق/هجرة | رفع الوسائط والصور يفشل حتى مع مفاتيح صالحة | **Critical** للوسائط السحابية | هجرة SQL تنشئ الدلو وسياسات `{uid}/...` أو توثيق إنشاء يدوي + اختبار رفع |
| I-04 | دخول محلي بالبريد فقط | `auth_provider.signInLocal` + `users_local_data_source.findLocalByEmail` + حوارات Auth | وضع تطوير صُمم بلا سر محلي | انتحال محلي كامل إن شُحن للإنتاج | **High** | حصره خلف `kDebugMode`/Build Flavor تطويري أو إضافة PIN/بيومتري؛ إزالته من إصدار المتجر |
| I-05 | صلاحية جلسة زمنية لا خادمية | `session_service.isSessionValid` (24 ساعة) + `auth_provider.initializeAuth` | فصل طبقة SP القديمة عن JWT Supabase | طرد صالحين أو قبول منتهين؛ حالة Offline بلا انتهاء | **High** | تحقق عبر `Supabase.auth.currentUser`/refresh فعلي؛ مصدر واحد للحقيقة |
| I-06 | `bump_counter` متاح لغير المسجلين بقيمة حرة | `20261219000003_bump_counter.sql` (`GRANT ... TO anon`، `p_delta` غير مقيد) | تيسير استدعاء العميل | تضخيم/تصفير عدّادات أي صف بالمفتاح العام عند التفعيل | **High** | سحب `anon`، قصر `p_delta∈{-1,0,1}`، واشتراط عضوية/علاقة بالصف |
| I-07 | صلاحيات iOS/macOS ناقصة وهوية قالبية | `ios/Runner/Info.plist` بلا أوصاف كاميرا/ميكروفون/صور؛ Bundle `com.example.qased`؛ macOS Entitlements بلا شبكة/كاميرا | إعدادات منصات لم تُستكمل بعد الإنشاء | أعطال/رفض متجر عند الصوت والصور والشبكة على Apple | **High** | إضافة‎ Usage Descriptions وEntitlements، توحيد Bundle ID، واختبار أجهزة حقيقية |
| I-08 | مجلدا أصول معلنان وغير موجودين | `pubspec.yaml`: `assets/animations/`, `assets/audio/` غير موجودة في الشجرة | بقي إعلان pubspec دون محتوى | خطر فشل/تحذير بناء أصول حسب الأداة؛ إعدادات ميتة | **High** (تحقق بنائي) | إنشاء المجلدين بأصول حقيقية أو حذف الإعلانين |
| I-09 | تبويبات الملف الشخصي فارغة دائماً | `profile_screen.dart`: `userPoems/savedPoems/likedPoems` لا تُحمَّل؛ المحفوظات/الإعجابات حالتا فراغ ثابتتان | لم تُوصَل القوائم بالمستودعات رغم جاهزيتها | قصائد الشاعر ومحفوظاته وإعجاباته لا تظهر من ملفه | **High** | تحميل عبر `watchPoetPoems` وحالتي liked/saved أو استعلامات مخصصة وربط التبويبات |
| I-10 | فلاتر الرئيسية بلا أثر | `home_screen._onFilterSelected` يبدّل الاختيار فقط؛ البث `watchFeed` دائماً | لم يُبنَ ربط الفلتر بالمصدر | واجهة مضللة؛ «مفضلة» لا تعمل إطلاقاً | **High** | عند النوع استخدام `getByType`/بث مرشح؛ للمفضلة استعلام liked/saved للمالك |
| I-11 | أزرار إعجاب/رد التعليقات ميتة | `comments_screen` (TODO صريح) وتفاصيل القصيدة (`onTap: () {}`) | لم تُوصَل الواجهة رغم جاهزية like في الطبقات | تفاعل معروض لا يعمل؛ الردود لا تُحفظ كنموذج | **High** | وصل إعجاب بـ`likeComment/unlikeComment`؛ إضافة `parentId` للنموذج والمزامنة للردود |
| I-12 | حالة المتابعة لا تُستعلَم عند فتح الملف | `profile_screen.isFollowing=false` ثابتاً، `_toggleFollow` يقلب محلياً فقط | غياب تهيئة من `SocialRepository.isFollowing` | أول نقرة على متابَع أصلاً تعيد تنفيذ follow عكسي المعنى | **High** | استعلام الحالة عند فتح الملف وتبديل فعلي من المصدر |
| I-13 | رابط موسيقى وهمي يُحفظ كبيانات حقيقية | `create_poem_screen.dart:464` + `PoemModel.legacy` | زر تبديل بلا منتج خلفي | `hasMusic=true` بنص غير قابل للتشغيل وقد يُرفع سحابياً | **High** | تعطيل/إزالة المفتاح حتى يوجد اختيار/رفع فعلي؛ منع القيم الوهمية بقيم ثابتة |
| I-14 | إشعارات بلا منتج ولا وصول لحظي | لا كود إنشاء في التفاعلات؛ لا Realtime/Push؛ بقايا تعليقات FCM | قرار حذف FCM دون بديل إنتاجي | الشاشة تعمل فقط على صفوف يدوية/خارجية؛ تنبيهات المستخدمين لا تصل | **High** | توليد عبر Triggers/Edge Function + Realtime أو مزود Push؛ تنظيف تعليقات FCM القديمة |
| I-15 | سياسات RLS متساهلة لجداول المزامنة وكشف البريد | `*_rls_policies.sql`: جداول sync بـ`USING(true)`؛ `users_select USING(true)` | تبسيط هجرات أولى | قراءة عبر المستخدمين لتعارضات/بريد عند التفعيل | **High** عند التفعيل | سياسات مالك للجداول التشغيلية أو إخراجها من السحابة؛ View عام بلا بريد للمحات العامة |
| I-16 | الرؤية غير منمذجة ولا مفروضة محلياً | DB/RLS فيها `visibility`؛ النموذج والمحوّل يفرضان public؛ التغذية المحلية بلا ترشيح | بقي حقل قاعدة دون تدفق تطبيق | قصيدة «خاصة/متابعين» غير قابلة للتعبير أو للحماية محلياً | **Medium-High** | إضافة الحقل للنموذج والمحوّلات والمنشئ وترشيحات القراءة المحلية |
| I-17 | اتصال هش ومكلف | `connectivity_service` Socket إلى 8.8.8.8/1.1.1.1 كل 10 ثوانٍ؛ اشتراكات مزدوجة | حل يدوي بدل Plugin منصة | بطارية/تأخر كشف وانقطاعات كاذبة في شبكات مقيّدة؛ وWeb لا يعمل أصلاً لاعتماده على `dart:io` | **Medium** | `connectivity_plus` + فحص reachability لنطاق التطبيق وتخفيض الوتيرة والاشتراكات |
| I-18 | لا ترقيم حقيقي في القراءات | حدود fix (20/50) و`loadMore*` Stubs | MVP ثابت الحدود | فشل اكتشاف المحتوى القديم وتكلفة تعليقات ضخمة | **Medium** | ترقيم بمؤشر (created_at,id) وإعادة استخدام `sync_metadata` للسحوبات |
| I-19 | بحث نصي ضعيف عربياً | `LIKE %q%` محلياً و`ilike` سحابياً | بلا FTS5/pg_trgm وتطبيع | نتائج ناقصة مع الهمزات/التشكيل وكلفة عند الحجم | **Medium** | FTS5 محلي بـtokenizer عربي + pg_trgm/FTS سحابي وفهارس مناسبة |
| I-20 | ازدواج مخازن الجلسة والإعدادات | `SessionService`/`OfflineDataService` SP بجانب SQLite؛ `local_sessions` غير مستخدم؛ Theme/Settings يشاركان مفاتيح SP | انتقال ناقص من SP/Hive إلى SQLite | تباعد هوية/صورة/ثيم وإعادة كتابة مهدرة | **Medium** | مصدر وحيد SQLite؛ استخدام `local_sessions` أو حذفها؛ إبقاء SP لثيم الإقلاع فقط بتوثيق |
| I-21 | `resetSettings` الخاملة تمسح كل SharedPreferences | `settings_provider` تستدعي `LocalStorageService.clearAll()` وتشمل مفاتيح الجلسة (غير موصولة بواجهة حالياً) | إعادة استخدام مدمّر عام | أي تفعيل مستقبلي يمسح الجلسة والكاش لا الإعدادات فقط | **Medium** | حذف مفاتيح الإعدادات حصراً عبر `remove` |
| I-22 | مشغلات/صور محلية لا تُعرض من مسار ملف | `ImageHelper` يقبل http فقط؛ صورة المنشئ المحلية تبقى قديمة في الحساب المحلي؛ fallback صورة غير موجود | افتراض سحابي دائم | صور شخصية محلية لا تظهر وبعض الـfallbacks فارغة | **Medium** | دعم FileImage/مسارات محلية وحفظ صورة محلية؛ إضافة أصل افتراضي حقيقي |
| I-23 | أفاتار وهمي من خدمة خارجية | النماذج تعيد رابط pravatar عند غياب/فساد الصورة | إرجاع placeholder أجنبي كقيمة نموذج | هوية بصرية خاطئة وتسرب طلب خارجي | **Medium** | أصل محلي/أحرف أولية؛ إرجاع null بدل شخص وهمي |
| I-24 | روابط موقعة بعشر سنوات مخزنة | `storage_upload_service` + حفظ URL في `poems` | تبسيط تشغيل | لا إلغاء/تدوير؛ تسريب طويل الأمد | **Medium** | توقيع قصير عند التشغيل أو سياسات دلو بمسارات غير قابلة للتوقع وتدوير مفاتيح |
| I-25 | تحديث تعليق يُعلَّم مزامَناً دون رفع | `sync_handlers.commentHandler` عند `update` لا ينادي Remote | غياب `updateComment` من الواجهة | فقدان صامت لأي تعديل لاحق | **Medium** | إضافة رفع تحديث أو منع enqueue من نوع update حالياً |
| I-26 | إرفاق وسائط يكرر عمليات تحديث | `media_upload_manager._attachUrlToPoem` تدرج update بـUUID جديد دائماً | تجاوز `BaseLocalDataSource.enqueue` المدمج | طابور متضخم واحتمال سباق create/update | **Medium** | دمج عبر enqueue داخل معاملة وتحديث payload الإنشاء المعلق |
| I-27 | بحث شعراء عند خطأ سحابة يعيد فارغاً | `users_repository.searchUsers` catch → `[]` | ابتلاع خطأ دون بديل محلي عند الاتصال | أوفلاين جزئي/فشل بوابة = لا شعراء رغم مخزون محلي | **Medium** | بديل محلي عند أي فشل سحابي |
| I-28 | روابط ملاحظات شكلية | `generateShareableLink` يعيد `qased.app/...` بلا راوتينج خادم/تطبيق | واجهة مشاركة قبل بنية روابط | مستلم الرابط لا يصل للملاحظة | **Medium** | روابط عميقة موثقة (`qased://notes/:id` + HTTPS) أو حذف الادعاء |
| I-29 | سجلّان وطباعة دائمة | `AppLogger`/`LoggerService` بـprint وتسجيل بريد | أدوات قديمة متوازية | ضجيج Release واحتمال PII في السجلات | **Low-Medium** | مسجّل واحد مشروط بـ`kDebugMode` وحجب PII |
| I-30 | بقايا هوية/وثائق مضللة | عنوان «اتحاد الشعراء» مقابل Qased؛ وصف ويب قالب؛ قواعد Firebase ووثائق وسكربتات تحليل قديمة بالجذر | بقاء آثار تاريخية | إرباك مطوّرين وقرارات خاطئة | **Low** | توحيد الهوية وأرشفة القديم خارج مسارات التطبيق والوثائق المعمارية الحاكمة |

---

## 12) تحليل الوظائف غير المكتملة والفجوات

| الفجوة | الوضع الحالي بالدليل | المطلوب لنسخة إنتاجية | الخطر إن بقيت |
|--------|-----------------------|------------------------|---------------|
| جزيرة Firebase | 12 ملفاً ميتاً تستورد حزماً محذوفة؛ قواعد وأسرار نائبة | الحذف/الأرشفة وإعادة التهيئة النظيفة | تحليل أحمر دائم وحوادث (استيراد عرضي يكسر البناء) |
| تهيئة Supabase | كود وهجرات دون مفاتيح/دلو/قوالب Auth | مشروع مفعل ومختبَر + هجرة دلو + إعدادات بريد/روابط | منتج محلي فقط؛ لا نمو متعدد الأجهزة |
| حذف حساب Auth فعلي | Soft-delete صف فقط؛ موثق أن Edge Function لازمة | Edge Function بـservice_role خادمياً + مسح/تصدير امتثالي | بقاء هوية بريدية وبقايا امتثال خصوصية |
| صلاحيات المنصات والتوقيع | iOS بلا Usage Descriptions وهوية قالب؛ Android توقيع Debug | إعدادات نشر حقيقية لكل منصة ومانيفست مدمج موثّق | أعطال وسائط ورفض متاجر |
| تبويبات الملف الشخصي | قوائم لا تُحمَّل وفلاتر وهمية | وصل التبويبات والفلاتر ببيانات حقيقية | شاشات ميتة في أهم سطح اجتماعي |
| تعليقات متقدمة | إضافة فقط؛ إعجاب/رد/حذف واجهة مفقودة والردود تُفقد نموذجاً | Like/Reply/Delete موصولة مع `parentId` طرفاً-لطرف | نقاش ناقص رغم بنية جاهزة جزئياً |
| إنتاج الإشعارات والوصول | استقبال قراءة فقط عند الطلب؛ لا منتج/دفع/لحظي | توليد خادمي (Triggers/Functions) + Realtime/Push وقنوات موافقة | ميزة اسمية؛ لا عودة مستخدمين |
| الرؤية والخصوصية المفروضة | حقول تخزين بلا فرض (visibility/profile_public/show_email/تنبيهات) | نموذج وراوتينج وقيود قراءة من الطرف للطرف | محتوى/بريد مكشوف خلافاً لإعدادات المستخدم |
| الموسيقى الخلفية الحقيقية | قيمة وهمية محفوظة | مكتبة موسيقى مرخصة/رفع مالك + تشغيل مدمج أو إزالة الميزة | بيانات فاسدة وتجربة مضللة |
| مجموعات ومسودات | Backend محلي بلا واجهة/مزامنة | شاشات + قرار مزامنة أو حذف صريح من المخطط | سطح ميت يضلل التخطيط والاختبارات |
| ترقيم وبحث عربي قوي | حدود ثابتة وLIKE خام | Cursor pagination + FTS5/pg_trgm وتطبيع عربي | أداء واكتشاف ينكسران مع الحجم |
| روابط قابلة للمشاركة | روابط ملاحظات شكلية؛ لا روابط قصائد | Deep/Universal Links وحوكمة فتحها حسب الحالة | مشاركة خارجية لا تُغلق حلقة النمو |
| إشراف مجتمع | غياب إبلاغ/حظر/تصفية | جداول وشاشات وسياسات إشراف قبل الإطلاق الاجتماعي | مخاطر محتوى وسلامة ورقابة متاجر |
| قابلية مراقبة وCI | لا CI ولا Crash Reporting؛ أخطاء سحب مبتلعة؛ سجلات طباعة | CI (analyze/test/build)، Sentry/Crashlytics بديل، تنبيهات طابور/أخطاء | أعطال صامتة وصعوبة تتبع إنتاج |
| اختبار منصات النهائي | اختبارات بيانات قوية العدد بلا تشغيل هنا ولا واجهة/تكامل | تشغيل كامل في CI واختبارات أجهزة Synced/Offline | مفاجآت منصة/Plugins عند الإطلاق |

تناقضات صريحة تستحق التسجيل:
- تعليقات «FCM» في طبقتين محليتين رغم قرار موثّق بحذف FCM نهائياً في `NotificationService`.
- جدول `local_sessions` و`sync_metadata` في المخططين دون استعمال برمجي.
- `purpose` إعلان `collections/drafts` سحابياً مع مزامنة محلية موثقة بلا صفوف — ثلاث طبقات غير متسقة الاستعمال.
- اسم المنتج بين «قاصد» و«اتحاد الشعراء» ووصف ويب قالب — يجب حسم هوية واحدة قبل النشر.

---

## 13) خارطة طريق التطوير (Development Roadmap)

| المرحلة | المهمة | الملفات المتأثرة | المتطلبات السابقة | الأولوية | معيار الاكتمال |
|---------|--------|-------------------|--------------------|----------|---------------|
| 1 — حرجة | حذف/أرشفة جزيرة Firebase وبقايا المحاكاة والمفاتيح النائبة وقواعد Firebase من مسار البناء | `core/services/firebase_*`, `firestore_*`, `error_handler.dart`, `image_upload_service.dart`, `remote/firebase_remote_data_sources.dart`, `firestore.rules`, `storage.rules` | قرار أرشفة موثّق | P0 | `flutter analyze` بلا أخطاء imports؛ لا ملف في `lib` يستورد حزمة غير معلنة |
| 1 — حرجة | إصلاح حزمة الأصول والمنصات والتحقق البنائي | `pubspec.yaml`, `assets/*`, `ios/Runner/Info.plist`, `macos/...entitlements`, `android/app/build.gradle`, متغيرات CI | حسابات مطوّر/شهادات | P0 | بناء Android Release/iOS ناجح في CI من checkout نظيف |
| 1 — حرجة | تهيئة Supabase فعلياً (مشروع + مفاتيح + هجرات + دلو Storage وسياساته + إعدادات Auth) | `supabase/migrations` (هجرة دلو جديدة)، `supabase_config` عبر CI، `SUPABASE_SETUP_GUIDE.md` | مشروع Supabase ومالياته | P0 | دخول/إنشاء/قراءة/رفع فعلي عبر بيئة تجريبية موثقة |
| 1 — حرجة | إصلاح ثغرات التفعيل: `bump_counter` (منع anon وتقييد delta)، RLS جداول المزامنة، كشف بريد users | `20261219000002/03_*.sql` + هجرات تكميلية | قاعدة تجريبية للاختبار | P0 | اختبارات RLS/RPC سلبية وإيجابية موثّقة |
| 1 — حرجة | حصر/إزالة الدخول المحلي بالبريد من إصدار الإنتاج (أو تأمينه) | `auth_provider`, `auth_screen`, `users_repository/local` | قرار منتج: هل توجد حسابات جهاز رسمية؟ | P0 | لا دخول بلا سر في Release؛ أو PIN/بيومتري مختبَر |
| 2 — أساسية | وصل تبويبات الملف الشخصي (قصائد/محفوظات/إعجابات) وحالة المتابعة الأولية وقائمة متابعين/متابَعين | `profile_screen`, `poems/social` repos | — | P1 | تبويبات تعرض بيانات حقيقية محلياً وسحابياً؛ حالة متابعة صحيحة عند الفتح |
| 2 — أساسية | تفعيل فلاتر الرئيسية بالنوع والمفضلة وإزالة المسار Legacy الميت من الشاشة | `home_screen`, `home_filters`, `poems_local/repo` | — | P1 | كل فلتر يغيّر النتائج فعلياً أونلاين وأوفلاين |
| 2 — أساسية | إكمال التعليقات: إعجاب/رد/حذف في الواجهتين وحفظ `parentId` من النموذج للسحابة | `comments_screen`, `poem_details`, `comment_model`, mappers, sync handler | — | P1 | رد متداخل يبقى بعد إعادة تشغيل ومزامنة؛ إعجاب موصول |
| 2 — أساسية | إزالة/استبدال الموسيقى الوهمية بقيمة null أو منتج حقيقي، وإصلاح رفع الفيديو المضغوط المؤجل | `create_poem_screen`, `poem_model.legacy`, `media_upload_manager` | قرار منتج للموسيقى | P1 | لا قيم وهمية في DB؛ الوسائط المؤجلة ترفع الملف المقصود |
| 3 — بيانات | فرض الرؤية والخصوصية طرفاً-لطرف وإخفاء البريد من الواجهات العامة | النماذج والمحوّلات ومستودعات محلية وRLS/Views | قرار سياسات منتج | P1 | اختبارات تبين عدم تسرب الخاص/البريد خلافاً للإعدادات |
| 3 — بيانات | حسم Collections/Drafts: إما واجهة ومزامنة أو إزالة موثّقة | archive/misc repos، جداول، شاشات جديدة | قرار منتج | P1 | إما قابلة للاستخدام الكامل أو محذوفة من المخطط والواجهات |
| 3 — بيانات | ترقيم بمؤشر وبحث عربي (FTS5/pg_trgm) وإعادة حساب عدّادات | repos/local DS، migrations، SearchProvider | — | P2 | تجول كامل في المحتوى بلا حدود صلبة؛ نتائج عربية مستقرة |
| 3 — تكاملات | منتج إشعارات خادمي + Realtime/Push وفرض تفضيلاتها | خادم Supabase (Functions/Triggers)، notification layers | تهيئة سحابة مرحلة 1 | P2 | إعجاب/تعليق/متابعة يصل كإشعار للمستلم دون فتح الشاشة يدوياً |
| 4 — أمان/أداء | توحيد الجلسة (تحقق خادمي) ومصدر إعدادات واحد ومسجّل واحد بلا PII وتدوير روابط الوسائط | Auth/Session/Settings/Logger/Storage | P0 سحابة | P1/P2 | لا جلسة موثوقة من SP وحده؛ لا طباعة Release؛ روابط قصيرة الأجل عند التشغيل |
| 4 — أمان/أداء | استبدال فحص Socket الدوري بـConnectivity منصة واشتراكات قابلة للإلغاء | ConnectivityService/Provider والمزودات المستمعة | — | P2 | كشف اتصال فوري موثّق بأجهزة/شبكات متنوعة وبطارية مقبولة |
| 5 — تجربة | توحيد بطاقة القصيدة والعناصر المشتركة، Semantics وأهداف نقر، Splash في التدفق أو حذفه، هوية منتج واحدة | Widgets والشاشات والثيم | — | P2 | مكوّن قصيدة واحد؛ تدقيق وصولية أساسي؛ هوية موحدة في كل الأسطح |
| 5 — تجربة | إصلاح صور محلية وبدائل أصلية بدل pravatar وروابط مشاركة عميقة حقيقية | ImageHelper والنماذج والشاشات/Router | — | P2 | صورة ملف محلية تظهر؛ لا طلبات pravatar؛ رابط قصيدة/ملاحظة تُفتح فعلياً |
| 6 — اختبار/إطلاق | CI كامل (pub get/build_runner/analyze/test/builds أعلاف منصات)، اختبارات تكامل/عند الأجهزة، مراقبة أعطال، توقيع/شهادات، تجربة إصدار مغلقة | `.github/workflows` (جديد)، `test/`، إعدادات منصات | مراحل 1–5 | P1 | بوابات خضراء وبناء موقع موقّع وإصدار تجريبي مجتاز فحص أوفلاين/أونلاين |

---

## 14) التقييم النهائي للمشروع (Final Evaluation)

| المحور | الدرجة /10 | الأدلة والمبررات |
|--------|-----------|------------------|
| جودة المعمارية | **6** | طبقات Local-First واضحة بواجهات ومستودعات ومزامنة ناضجة؛ يُخصم لتوازي مخازن قديمة، اعتماديات ServiceLocator من المزودات والشاشات مباشرة، وبقاء جزيرة Firebase معزولة |
| جودة الكود | **5** | بيانات Trustworthy نسبياً ومختبَرة تصميماً؛ شاشات عملاقة وازدواج بطاقات/مسجلات وتحليل افتراضي السخاء وطباعة دائمة تخفض الدرجة |
| اكتمال الوظائف | **6** | قلب المنصة (نشر/تغذية/تفاعل/بحث/أرشيف/إعدادات) موصول فعلياً محلياً؛ فلاتر وتبويبات ملف وتعليقات متقدمة وموسيقى وإشعارات منتَجة ناقصة أو وهمية |
| جودة قاعدة البيانات | **8** | مخططا SQLite/PostgreSQL متطابقان بقيود وفهارس وTombstones وIdempotency وتعارضات وRLS وRPC عدّادات؛ يُخصم لجدولين خاملين وvisibility غير المنفذة نموذجاً وبحث/ترقيم بدائي عند الحجم |
| الأمان | **4** | لا أسرار حقيقية، بوابة Supabase صارمة، RLS أساسية جيدة؛ لكن دخول محلي بلا سر إن شُحن، جلسة SP موثوقة، `bump_counter` لغير المسجلين، RLS متساهلة لبعض الجداول، كشف بريد، وروابط عشر سنوات |
| الأداء | **6** | WAL وفهارس ودفعات وحدود تشغيل جيدة اليوم؛ حدود ثابتة، بحث LIKE، Socket كل 10ث، وكتابات/بث أحادي الحجم تحد عند النمو |
| تجربة المستخدم | **6** | عربي متماسك وRTL وثيم وحالات عرض غنية؛ فلاتر/تبويبات ميتة، بطاقتان متوازيتان، Splash يتيم، وصولية ضعيفة، وهویتان لاسم المنتج |
| قابلية التوسع | **5** | نواة مزامنة ومخطط سحابي قابلان للنمو الأولي؛ يفتقران لترقيم مؤشري وبحث نصي وإشعارات خادمية ومراقبة وCI |
| جاهزية الإنتاج | **3** | تحليل ثابت مكسور ببقايا Firebase، سحابة غير مهيأة وبلا دلو، أصول/صلاحيات/توقيع ناقصة، ولا تشغيل موثّق للاختبارات في هذه البيئة |

### الحكم النهائي

**المشروع أساس تقني واعد ومتقدم في أصعب جزء (طبقة البيانات المحلية والمزامنة)، لكنه ليس منتجاً قابلاً للإطلاق بعد.** القرار السليم هندسياً هو: إغلاق P0 (تنظيف الجزيرة، تهيئة سحابة فعلية بدلوها، إصلاح الأصول والصلاحيات والتوقيع، تأمين/إزالة محلي الإنتاج تقييداً، سد ثغرات RLS/RPC)، ثم إغلاق وصلة الواجهات الميتة الأساسية، عندها تصبح قاعدة البيانات والمزامنة الحالية أصلاً حقيقياً لا عبئاً.

---

## ملحق أ) منهج التدقيق وحدوده

- تم فحص كل ملفات `lib` و`test` وSupabase SQL وإعدادات pubspec والمنصات والأصول — إما بالقراءة المباشرة للملفات المحورية أو بتحليل آلي للاستيرادات والفئات والطرق والوصولية من `main.dart`.
- لم يتم تشغيل Kotlin/Gradle/Flutter لأن SDK غير متوفر؛ لذلك لم تُختلق نتائج `analyze/test/build`. أعداد الاختبارات إحصاء ثابت للنصوص، ووصولية المسار النشط إثبات ثابت بالرسم البياني للإستيرادات.
- الوثائق التاريخية في الجذر (ملفات `analyze*.txt`، `TRANSFORM_PLAN.md`، سكربتات الإصلاح) عوملت كآثار لا كسلطة؛ كل الاستنتاجات هنا من الكود الحالي النهائي.

## ملحق ب) أوامر التحقق التشغيلي اللازمة (لمن لديه SDK)

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --release   # مع dart-define عند توفر السحابة
flutter build ios --release   # على macOS بمفاتيح وشهادات المنصة
```

لا يجب اعتبار أي بند «يعمل» قبل نجاح هذه البوابات على checkout نظيف واختبار يدوي أوفلاين/أونلاين على أجهزة Android/iOS.

## ملحق ج) قائمة الملفات الميتة/القابلة للحذف بعد قرار الحذف

1. `lib/core/services/firebase_service.dart`
2. `lib/core/services/firebase_options.dart`
3. `lib/core/services/firebase_config_validator.dart`
4. `lib/core/services/firestore_service.dart`
5. `lib/core/services/firestore_streams.dart`
6. `lib/core/services/firestore_initialization_service.dart`
7. `lib/core/services/interactions_service.dart`
8. `lib/core/services/poetry_archive_service.dart`
9. `lib/core/services/storage_service.dart`
10. `lib/core/services/sync_service.dart`
11. `lib/core/services/error_handler.dart`
12. `lib/core/services/image_upload_service.dart`
13. `lib/core/data/datasources/remote/firebase_remote_data_sources.dart`
14. `lib/core/services/mock_auth_service.dart` (ميت — المسار النشط يرفض أي محاكاة صراحة)
15. `lib/core/services/image_cache_service.dart` (بلا مراجع نشطة)
16. `lib/core/widgets/poem_card.dart` (`PoemCardWidget` غير المستخدم) و`index.dart` التجميعي إن لم يُعتمد
17. `PoemModel.legacy` (مصنّع ميت بروابط وهمية)
18. `firestore.rules` و`storage.rules` (نقلهما إلى أرشيف موثّق خارج جذر التطبيق إن بقيتا مرجعاً تاريخياً)








