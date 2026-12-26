# التوثيق المعماري — Qased (قاصد)

هذا المستند مستخلص معماري مركّز من التقرير الشامل (القسم 2 و6). كل العلاقات هنا من الكود الفعلي وتتبع الاستيرادات.

## النمط العام

**طبقية عملية Local-First** قريبة من Clean Architecture دون طبقة Domain مستقلة:

```mermaid
flowchart TB
    UI[العرض: features + widgets]
    PR[ال-state: Provider ChangeNotifier]
    SL[ServiceLocator: تجميع يدوي Singleton]
    RP[المستودعات: قرار Local-First]
    LD[مصادر محلية Drift]
    RD[واجهات بعيدة]
    SB[تنفيذ Supabase]
    DB[(SQLite 22 جدولاً)]
    PG[(PostgreSQL 21 جدولاً + RLS)]
    ST[(Storage poems-media)]
    AU[Supabase Auth]
    SY[SyncManager / MediaUploadManager]
    LG[مخازن قديمة SP+Hive]

    UI --> PR --> SL --> RP
    UI -.بعض الشاشات مباشرة.-> SL
    RP --> LD --> DB
    RP --> RD
    SB --> PG
    RD -.التنفيذ النشط.-> SB
    SY --> SB
    SY --> ST
    SB --> AU
    LG -.ترحيل إلى SQLite.-> LD
```

## الطبقات والمسؤوليات

| الطبقة | الموضع | المسؤولية | ملاحظة معمارية |
|--------|--------|-----------|----------------|
| العرض | `lib/features/*` | شاشات وحالات محلية وبث مباشر أحياناً | شاشات ضخمة؛ بعضها يستورد ServiceLocator مباشرة |
| المزودات | `lib/core/providers/*` | حالة واجهة (Auth/تفاعلات/بحث/أرشيف/إعدادات/ثيم/اتصال) | تعتمد Locator افتراضياً داخل المنشئ |
| التجميع | `ServiceLocator` | بناء كل الخدمات وبدء المزامنة والترحيل | Singleton يدوي — عملي لكنه Service Locator كلاسيكي |
| المستودعات | `core/data/repositories` | قراءة محلية دائماً، كتابة Local-First، سحب best-effort | قلب القرار المعماري وأقوى طبقاته |
| المصادر المحلية | `datasources/local` | معاملات Drift + تسجيل طابور + تعارضات | `BaseLocalDataSource` موحّدة للطابور |
| المصادر البعيدة | `datasources/remote` | واجهات + تنفيذ Supabase واحد نشط | تنفيذ Firebase ميت معزول |
| التخزين التشغيلي | Drift/SQLite WAL | مصدر بيانات التطبيق | SharedPreferences/Hive متوازية قديمة |
| المزامنة | `core/data/sync` | طابور أولويات + رفع ملفات + Backoff | ناضجة التصميم |
| النماذج/المحولات | `core/models`, `core/data/mappers` | تمثيل موحد ومحولات صفوف/JSON | لا كيانات Domain منفصلة |

## إدارة الحالة والاتصال

- **Provider + Streams**: المزودات (ChangeNotifier) طبقة حالة واجهة، بينما Streams من Drift مصدر الحقيقة الحي للقراءات.
- **التفاعلات المتفائلة**: `InteractionsProvider` يحدّث الواجهة فوراً ثم يكتب محلياً؛ عند الفشل يتراجع في الذاكرة. لكنه يحتفظ بنسخ ذاكرة موازية قد تتباعد عن البث (تكرار مصدر).
- **ربط المستخدم بالمستودعات**: `AuthProvider._activateUser` يضبط `currentUserId` القابل للتغيير في المستودعات الستة — آلية عملية لكنها حالة عالمية قابلة للتسرب عند تبديل الحسابات.
- **الاتصال**: `ConnectivityService` Singleton يفحص Socket إلى 8.8.8.8/1.1.1.1 كل 10 ثوانٍ ويبث `isOnline` (افتراضياً true قبل أول فحص)؛ المزودات والمديران يستمعون له.

## التوجيه

- لا `go_router` فعلياً رغم إعلانه في الاعتماديات.
- `MaterialApp` بمسارات مسماة ثمانية + `_RootPage` كبوابة حالة، وأغلب التنقل `MaterialPageRoute` مباشر.
- لا حراس مسارات ولا روابط عميقة ولا `404`؛ و`SplashScreen` مسجلة لكن خارج تدفق الإقلاع الطبيعي.

## قرارات معمارية بارزة (موثقة في الكود)

1. **السحابة اختيارية صراحة**: بلا مفاتيح يرمي أي نداء سحابي استثناءً واضحاً ويستمر العمل محلياً — ضد أنماط الاتصال الصامت الشائعة.
2. **Idempotency طرفاً-لطرف**: معرّفات حتمية للصفوف التفاعلية، `upsert(ignoreDuplicates)`، ورفع عدّاد فقط عند إدراج فعلي.
3. **التعارضات محفوظة لا مهملة**: نسختا المحلي والسحابي في `sync_conflicts`، والتسوية التلقائية `local` عند نجاح الرفع.
4. **المحلي صريح لا متنكر**: حسابات الجهاز موسومة `local_only` وحالة واجهة `localOnly` منفصلة عن `authenticated` (وإن مرت عبر `isAuthenticated` للتوجيه).
5. **فصل الوسائط عن الصفوف**: المسارات والحالات في SQLite والثنائيات على القرص/Storage، والقصيدة تُنشر نصاً ثم تُلخص لاحقاً برابط المرفق.

## مخطط اعتماديات الوحدات

```mermaid
flowchart LR
    MAIN[main] --> FEAT[features]
    MAIN --> PROV[providers]
    MAIN --> SL[ServiceLocator]
    FEAT --> PROV
    FEAT -.مباشر.-> SL
    PROV --> SL
    SL --> REPO[repositories]
    REPO --> LDS[local DS]
    REPO --> RDS[remote DS]
    REPO --> SYNC[sync]
    LDS --> DB[(Drift)]
    RDS --> SB[Supabase impl]
    SYNC --> RDS
    MAP[mappers] --> MOD[models]
    LDS --> MAP
    RDS --> MAP
    FIRE[جزيرة Firebase الميتة] -.حزم محذوفة.-> GONE[(غير موجودة في pubspec)]
```

## التزام SOLID (مختصر)

SRP جيد في البيانات وضعيف في الشاشات الضخمة؛ OCP جيد في خريطة معالجات المزامنة؛ ISP جيد بتقسيم واجهات Remote؛ DIP جزئي (حقن في المستودعات والاختبارات، لكن Locator خرساني في المزودات/الشاشات)؛ ولا توجد طبقة Domain فتبقى النماذج مشتركة بين العرض والقاعدة والمزامنة.
