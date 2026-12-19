# Qased — خطة التحويل الدقيقة إلى Local-First Architecture
**المرجع:** AUDIT_DATA_MAP.md (Phase 1) | **الهدف النهائي:** Qased — Production-Ready Local-First Flutter App with SQLite + Future Supabase PostgreSQL

---

## 0. المبادئ الثابتة (مأخوذة من القيود)

1. لا إعادة بناء من الصفر — تحويل تدريجي مع بقاء التطبيق قابلًا للتشغيل في كل خطوة.
2. لا حذف ميزة أو بيانات؛ لا حذف Firebase قبل توفّر البديل والتحقق منه.
3. لا بيانات وهمية/مفاتيح وهمية — Supabase معطّل حتى تُضاف إعدادات حقيقية.
4. SQLite هي **المرجع التشغيلي** (Local-First حقيقي: كتابة وقراءة وبحث وأرشفة دون إنترنت).
5. الشاشات لا تلمس قاعدة البيانات ولا السحاب — عبر Repository فقط.
6. لا فقدان بيانات مستخدم أبدًا: كل عملية مُعلَّمة ومُتحقَّق منها، والحذف Tombstone.
7. معرفات UUID مشتركة بين SQLite وPostgreSQL (بدون auto-increment كمعرف مشترك).
8. التواريخ UTC دائمًا، والمعاملات (Transactions) للعمليات المترابطة.
9. Flutter/Dart على إصدار المشروع (^3.6.1) — لا تحديث اعتماديات عشوائي.

---

## 1. المعمارية المستهدفة

```
┌──────────────────────────── UI (features/* — بلا تغيير بصري) ───────────────────────────┐
│  Screens  →  Providers (ChangeNotifier)  →  Repository Interfaces (abstract)           │
└──────────────────────────────────────┬─────────────────────────────────────────────────┘
                                       │
        ┌──────────────────────────────┴───────────────────────────────┐
        ▼                                                              ▼
┌── Repositories (منطق العمل + معاملات + قواعد التعارض) ──┐   ┌── Sync Engine ──────────────┐
│ Auth · Users · Poems · Comments · Interactions ·         │   │ sync_queue (جدول)           │
│ Archive · Search · Notifications · Settings · Drafts     │◄──│ SyncManager · Scheduler ·    │
└───────┬───────────────────────────────┬─────────────────┘   │ ConflictResolver · Idempotency│
        ▼                               ▼                     └──────────┬──────────────────┘
┌── LocalDataSource (Drift/SQLite) ──┐  ┌── RemoteDataSource (interface) ┐          │
│ app_database + tables + migrations │  │ FirebaseRemote* (مفعّل حاليًا) │◄─────────┘
│ Streams تفاعلية عبر drift watch() │  │ SupabaseRemote* (جاهز معطّل)  │   (الإرسال عند عودة الإنترنت)
└────────────────────────────────────┘  └────────────────────────────────┘
```

**قاعدة البيانات المحلية (Drift فوق SQLite)** — الصندوق الوحيد للمصدر التشغيلي للقراءة والكتابة.

---

## 2. مخطط SQLite (الجداول) — مشتق من Models الفعلية + متطلبات المشروع

> جميع المعرفات `TEXT` UUID، التواريخ `INTEGER` (epoch ms UTC)، الأعلام `sync_status` ∈ (`synced`,`pending`,`failed`,`conflict`)، الحذف `is_deleted` + `deleted_at` (Tombstone)، والتعديلات `version` (int) + `updated_at`.

| الجدول | الحقول (من المشروع الفعلي + المطلوب) | ملاحظات |
|---|---|---|
| **users** | id, username, name, email, avatar, profile_image, user_type(poet/reader), bio, country, poetic_schools(JSON), awards(JSON), joined_at, followers_count, following_count, poems_count, is_active, is_guest, created_at, updated_at, version, sync_status, deleted_at | كامل حقول UserModel بلا حذف |
| **poems** | id, poet_id, poet_name, poet_image, title, content, poem_type(free/classical/prose), description, visibility, media_type(none/audio/video), audio_url, background_music, video_url, tags(JSON), likes_count, comments_count, shares_count, views_count, is_deleted, created_at, updated_at, version, sync_status, deleted_at | العدّادات تُعاد حسابها من الجداول الفرعية محليًا |
| **poem_media** | id, poem_id, local_path, remote_url, media_type(image/audio/music/video/thumb), file_size, duration, thumbnail_path, content_hash(SHA-256), upload_status(pending/uploading/uploaded/failed), created_at, updated_at, sync_status | لا ثنائيات في القاعدة — مسارات فقط |
| **comments** | id, poem_id, user_id, user_name, user_image, content, parent_comment_id, likes_count, is_deleted, created_at, updated_at, version, sync_status, deleted_at | تغطي CommentModel (likes كعدّاد) |
| **likes** | id, user_id, poem_id, created_at, sync_status | فريد (user_id, poem_id) |
| **saved_poems** | id, user_id, poem_id, created_at, sync_status | فريد (user_id, poem_id) |
| **shares** / **views** | id, user_id, poem_id, created_at, sync_status | أحداث idempotent لكل مستخدم |
| **follows** | id, follower_id, following_id, created_at, sync_status | فريد (follower_id, following_id) — يحل محل المصفوفات |
| **notifications** | id, recipient_id, sender_id, notification_type, reference_id, content, is_read, created_at, updated_at, sync_status | طبقة محلية + FCM |
| **poetry_notes** | id, user_id, title, content, note_type, note_category, mood, inspiration, tags(JSON), related_poem_ids(JSON), is_favorite, is_public, views_count, shares_count, created_at, updated_at, version, sync_status, deleted_at | كامل حقول PoetryNote |
| **collections** | id, user_id, title, description, created_at, updated_at, version, sync_status, deleted_at | ميزة جديدة المطلوبة في المواصفة |
| **collection_poems** | collection_id, poem_id, added_at | PK مركب + CASCADE |
| **drafts** | id, user_id, title, content, poem_type, media_path, created_at, updated_at, sync_status | ميزة جديدة (لا يوجد في الحالي) |
| **search_history** | id, user_id, query, created_at | يحل محل `recent_searches` في SharedPreferences |
| **user_settings** | user_id, key, value, updated_at, sync_status | يحل محل `users/{id}/settings` |
| **local_sessions** | user_id, display fields..., auth_state, is_guest, last_server_check_at, created_at | جلسة محلية ≠ إثبات مصادقة سحابية — **بدون كلمات مرور إطلاقًا** |
| **sync_queue** | id(op UUID = idempotency key), entity_type, entity_id, operation(create/update/delete/like/…), payload(JSON), created_at, retry_count, last_error, status(pending/running/done/failed/dead), depends_on?, sent_at | فهارس: (status, created_at), (entity_type, entity_id) |
| **sync_metadata** | entity_type(PK), last_synced_at, last_sync_cursor, last_sync_status | لـ delta pulls مستقبلية |
| **sync_conflicts** | id, entity_type, entity_id, local_payload, remote_payload, resolved_at, resolution | **حفظ نسخة الخاسر — لا فقدان بيانات** |
| **migration_log** | id, source, entity_type, entity_id, status, error, migrated_at | ترحيل Hive قابل للاستئناف |

**الفهارس الأساسية:** poems(poet_id, created_at DESC) · poems(created_at DESC) · poems(title/content للفحص النصي) · comments(poem_id, created_at) · likes/saved_poems/shares/views(user_id) + (poem_id) · follows(follower_id)/(following_id) · notifications(recipient_id, is_read, created_at) · poetry_notes(user_id, updated_at) · sync_queue(status, created_at) · search_history(user_id, created_at DESC).
**القيود:** UNIQUE لعلاقات الفرد · CHECK على enums · FK مع `ON DELETE CASCADE` للعناصر الفرعية و`ON DELETE SET NULL`/`RESTRICT` لبقية العلاقات · معاملات داخل `transaction()` لكل عملية متعددة الجداول (نشر قصيدة + وسائط + طابور مزامنة = معاملة واحدة).

**الـ ERD:** يُولَّد ويُوثَّق في `DATABASE_ARCHITECTURE.md` (مخطط نصي + Mermaid) عند التنفيذ.

---

## 3. طبقة Repository — الهيكل والواجهات

```
lib/core/database/
  app_database.dart            # Drift DB + schemaVersion + migrations
  database_tables/             # جداول Drift (ملف لكل جدول/مجموعة)
  migrations/                  # migration_strategy.dart (v1→vN)
  database_constants.dart      # enums, table names, sync_status values
  sync/ sync_manager.dart · sync_queue.dart · sync_scheduler.dart · conflict_resolver.dart
  network/ connectivity_service.dart   # تكييف ConnectivityService الحالي
lib/core/data/
  datasources/local/           # PoemsLocalDataSource, UsersLocalDataSource… (Drift)
  datasources/remote/          # abstract RemoteDataSource + firebase/ (الحالي) + supabase/ (جاهز معطّل)
  repositories/                # auth_repository, users_repository, poems_repository,
                               # comments_repository, interactions_repository,
                               # archive_repository, search_repository,
                               # notifications_repository, settings_repository, drafts_repository
lib/features/<feature>/data/   # (اختياري) نماذج تحويل feature-specific عند الحاجة
```

**العقد:** كل Repository واجهة مجرّدة (`abstract class PoemsRepository`) + تنفيذ واحد يركّب Local + Remote. Providers تعتمد على الواجهة فقط → إضافة `SupabaseRemoteDataSource` لاحقًا = استبدال توصيل واحد في `ServiceLocator` دون تغيير Providers أو شاشات.

**إلغاء الاتصال المباشر:** الشاشات الخمس المكتشفة في Audit (create_poem, home, select_poem, edit_profile, profile) تُحوَّل إلى Providers/Repositories.

---

## 4. إعادة تصميم المصادقة (Auth State Machine)

```
                    ┌──────────────► [notRegistered] ── signUp (أونلاين) ──► [signedInCloud]
                    │                      │ signUp (أوفلاين: يُحفظ محليًا + طابور)
                    │                      ▼
[boot] ── فحص local_sessions ──► [signedInLocalOnly]  (سابقة جلسة + بلا إنترنت → يعمل محليًا)
                    │                      │ عودة الإنترنت → تحقق من الجلسة السحابية
                    │                      ├── صالحة ► [signedInCloud]
                    │                      └── منتهية ► [sessionExpired] → إعادة دخول
                    ▼
             [guestLocal] (وضع ضيف محلي صريح، is_guest=1، بلا مزامنة سحابية، يُرقى لحساب عند التسجيل)
```

- **القواعد:** لا Mock fallback أبدًا (تعطيل `_useMockAuthInDevelopment` + توثيق) · كلمة المرور لا تُخزن أبدًا محليًا · وجود صف في `local_sessions` ليس إثبات مصادقة للخادم (تُخزَّن فقط مؤشرات الجلسة وبذورها تُتحقق عند الاتصال) · فشل الاتصال = حالة واضحة في UI (ليست جلسة وهمية) · `SessionService` الحالي يُدمج في `local_sessions`.
- Firebase Auth يبقى الـ Remote الحالي؛ `AuthRepository` يوفّر `RemoteAuthDataSource` واجهة لـ Supabase Auth لاحقًا.

---

## 5. محرك المزامنة (Sync Engine)

**التدفق:**
1. أي كتابة محلية → `transaction()`: تحديث SQLite + إدراج صف في `sync_queue` (payload = الحالة النهائية للصف + `idempotency_key` UUID) + تحديث `sync_status=pending`.
2. الاستجابة لـ `ConnectivityService` (أونلاين) + `SyncScheduler` (فترة + عند فتح التطبيق) → `SyncManager.drain()`:
   - فحص الجلسة أولًا (يُتخطى بوضوح بحالة `sessionExpired`)
   - ترتيب: users → poems → poem_media → comments → interactions(likes/saves/follows/shares/views) → archive → settings → notifications(read)
   - لكل عملية: إرسال idempotent → نجاح = `status=done` + `sync_status=synced` · فشل = `retry_count++` مع backoff أسّي (حدود قصوى) · بعد N محاولات = `dead` مع `last_error` وواجهة إعادة محاولة يدوية
   - **منع التكرار:** فهرس فريد على `sync_queue.idempotency_key` + المنطق remote-side = upsert بالمعرف نفسه.
3. سحب التغييرات (pull): عند أول اتصال/دورة — من `sync_metadata.last_sync_cursor` (Firestore: `startAfter` timestamp/docId) → دمج عبر ConflictResolver.

**استراتيجيات معالجة التعارضات (لكل كيان — لا LWW أعمى):**

| الكيان | الاستراتيجية | السبب |
|---|---|---|
| **poems (محتوى)** | Optimistic concurrency بـ `version`: النسخة الأحدث تُطبَّق، و**خاسر التعارض يُحفَظ كاملًا في `sync_conflicts`** (لا حذف) | فقدان بيت شعر = كارثة؛ الحفظ يمنع الفقدان دون تعقيد merge النصوص |
| **users (ملف شخصي)** | Field-level merge (كل حقل وله `updated_at` ضمن payload) — القيم غير المتعارضة تُدمج، المتعارضة: الأحدث + نسخة في sync_conflicts | ملفات شخصية تعدّل حقولًا متفرقة |
| **comments** | الإنشاء = Aditive (idempotent بالـ UUID) · التعديل = field LWW + نسخة خاسرة · الحذف = Tombstone (الأحدث ينتصر — الحذف نية صريحة) | التفاعلات متزايدة بطبعها |
| **likes/saves/follows/shares/views** | **Set semantics**: عملية "اضمن وجود X" upsert فريد + "latest intent wins" لكل مستخدم/قصيدة بزمن العملية · ترتيب غير مهم (commutative) | تكرار الإعجاب من جهازين لا ينتج تعارضًا |
| **notifications** | الإنشاء من الخادم = server wins · `is_read` = OR-merge (قراءة من أي جهاز تبقى مقروءة) | الإشعار ملك الخادم، الحالة محلية |
| **poetry_notes / collections** | كـ poems (version + conflict copy) | محتوى المستخدم |
| **عدّادات (likes_count…)** | **تُعاد حسابها محليًا** من الجداول الفرعية (COUNT) — لا تُزامَن كـ scalars أبدًا · remote counters تُصحَّح عند pull | يُزيل انحراف العدّادات نهائيًا |
| **user_settings** | Field-level LWW | إعدادات تافهة |

**Tombstones:** `is_deleted + deleted_at` — تُرحَّل للخادم كحذف، وتُحذف محليًا بعد نافذة تمييز (مثلاً 30 يومًا وبعدد محدود لكل دورة — لا حذف جماعي دفعة واحدة).

---

## 6. إدارة الوسائط

- **محليًا:** `getApplicationSupportDirectory()/media/{poem_id}/{uuid}.{ext}` — الملفات في نظام الملفات، وSQLite تحفظ `local_path` فقط (لا BLOBs) + `content_hash` لمنع الرفع المكرر + `upload_status` + دعم الملفات المؤقتة (`*.tmp` تُنظَّف عند الإقلاع) + تنظيف ذاكرة غير حتمي (`LRU` لـ cache الصور عبر flutter_cache_manager كما هو).
- **الدورة:** إنشاء قصيدة صوتية/فيديو دون إنترنت → ملف محلي + صف `poem_media(upload_status=pending)` + صف في sync_queue → عند الاتصال: رفع → تحديث `remote_url + uploaded` → ثم إرسال صف القصيدة (الترتيب: الملف قبل القصيدة التي تشير إليه، أو القصيدة تُقبل بـ media pending ثم تُحدَّث — نعتمد: **رفع الوسائط أولًا ثم صف القصيدة** لضمان عرض سليم عند أول مزامنة).
- **الحذف:** لا يُحذف ملف محلي قبل نجاح الحذف السحابي وتحديث الصف (غير المعتمد يبقى محليًا).
- **سحابيًا:** واجهة `RemoteStorageDataSource` + جدول `poem_media` جاهز لـ Supabase Storage buckets (`poem-media`, `avatars`) بسياسات الملكية (RLS) — التنفيذ في Phase 7.

---

## 7. ترحيل Hive وFirebase (خطة آمنة قابلة للاستئناف)

**Hive → SQLite:**
1. **نسخة احتياطية أولًا:** تصدير محتوى `qased_storage` كاملًا إلى JSON في `documents/qased_backup_{timestamp}.json` (قبل أي حذف).
2. اكتشاف المفاتيح: `cached_poems*`, `cached_user*`, `cached_users`, `cached_comments_*`, `pending_*`, `settings_sync_queue`, `recent_searches`, بيانات الجلسة، الثيم/الإعدادات.
3. تحويل لكل مجموعة عبر `HiveToSqliteMigrator` مع `migration_log` (resumable: كل صف يُسجَّل status — إعادة التشغيل تكمل من حيث توقفت).
4. تحقق: counts قبل/بعد + sample integrity (id/title…) — فشل صف = يُسجَّل ولا يوقف الترحيل.
5. المعرفات: الحفاظ على IDs الحالية (Firebase UIDs/Firebase doc IDs تُستخدَم كـ UUID كما هي — لا إعادة تسمية).
6. الطوابير `pending_*` → تُنقل إلى `sync_queue` بنفس ترتيب الأولوية (تُنفَّذ عبر المحرك الجديد).
7. **لا حذف Hive** في هذه المرحلة: يبقى مسجّلًا كـ legacy-read-only حتى التحقق الكامل ثم تعطيله في مرحلة لاحقة موثقة.

**Firebase — خدمة بخدمة:**

| الخدمة | القرار | شرط الإزالة |
|---|---|---|
| Firestore (poems/users/comments/notes/…) | تبقى `FirebaseRemoteDataSource` خلف الواجهة — Local أولًا الآن | استبدال بـ SupabaseRemote + نجاح المزامنة |
| Firebase Auth | يبقى (مع إلغاء Mock) | Supabase Auth جاهز ومختبر |
| Firebase Storage | يبقى (خلف RemoteStorageDataSource) | Supabase Storage جاهز ومختبر |
| FCM | **يُستبَق دائمًا** (لا بديل محلي لدفع الإشعارات) — طبقة الإشعارات المحلية تقرأ SQLite | — |
| FirestoreInitializationService (sample data) | يُعطَّل عن التشغيل التلقائي (يُنقل خلف flag صريح) | لا يُحذف الملف |
| firebase_options | يبقى حتى flutterfire/Supabase configure | إعدادات حقيقية |

**التطبيق يعمل بكامل وظائفه خلال كل مرحلة** (الشرط: كل commit يمرّ `flutter analyze` + `flutter test`).

---

## 8. جاهزية Supabase (لا اتصال حقيقي الآن)

- `supabase/migrations/0001_init.sql` … : جداول مطابقة منطقيًا (uuid pk, timestamptz, check constraints, triggers `updated_at`, عدّادات عبر trigger/count)، فهارس، **RLS على كل جدول**: `auth.uid() = owner_id` للقراءة/الكتابة، القصائد العامة `select` للمسجّلين، منع كامل لتعديل بيانات الغير على مستوى القاعدة (لا إخفاء أزرار).
- Storage buckets + policies (avatars: ملكية الفرد · poem-media: كتابة المالك/قراءة عامة).
- `SupabaseRemoteDataSource` / `SupabaseStorage` / `SupabaseAuth` : تنفيذات فعلية تُبنى خلف نفس الواجهات، مع **`AppConfig` يقرأ من متغيرات البيئة**: المفتاح غير موجود = الطبقة معطّلة وتسجّل "Supabase not configured" — **لا مفاتيح وهمية داخل الكود**.
- Edge Functions: تصميم مذكور فقط (عكس عدّادات/metadata) — لا تنفيذ.
- `SUPABASE_SETUP_GUIDE.md`: خطوات التفعيل الحقيقية خطوة بخطوة.

---

## 9. مراحل التنفيذ ومعايير القبول

| المرحلة | المحتوى | معيار القبول (لا انتقال قبله) |
|---|---|---|
| **1 Audit** ✅ | خريطة البيانات + المخاطر + هذه الخطة + git baseline | الملفان AUDIT + PLAN + commit أولي |
| **2 Database Foundation** | تثبيت Flutter 3.27.x (Dart 3.6.x) · إضافة drift/drift_dev/sqlite3_flutter_libs/build_runner · الجداول والفهارس/القيود · schemaVersion 1 · اختبارات DB | `flutter test` لاختبارات الجداول والعلاقات والقيود والمعاملات ناجحة + `flutter analyze` بلا أخطاء جديدة |
| **3 Repository Layer** | LocalDataSources · واجهات Remote (Firebase تنفيذ) · Repositories · ServiceLocator · تحويل الـ 5 شاشات | كل CRUD يمر عبر Repository في اختبارات وحدة مع FakeLocal/FakeRemote |
| **4 Feature Migration** | auth/users → poems → comments/interactions → profile → archive → search → notifications/drafts/settings | كل ميزة: قراءة Drift Streams + كتابة SQLite + صف طابور · اختبار لكل ميزة |
| **5 Offline Engine** | sync_queue/manager/scheduler/conflict_resolver · State machine للمصادقة · إدارة الوسائط | اختبارات: offline كامل · عودة اتصال · retry · dedup · 6 سيناريوهات تعارض · انقطاع أثناء المزامنة |
| **6 Data Migration** | نسخة احتياطية Hive → مهاجر قابل للاستئناف + migration_log · تعطيل Mock/sample-data | اختبار نقل بيانات افتراضية معقّدة: counts + integrity + إعادة تشغيل آمنة + لا فقدان |
| **7 Supabase Readiness** | SQL migrations + RLS + buckets + تنفيذات معطّلة خلف AppConfig + الدليل | مطابقة المخطط منطقيًا (SQLite↔PG) + `flutter analyze/test` + لا مفاتيح في الكود |
| **8 Validation** | analyze · test شامل · قائمة فحص يدوية (أجهزة حقيقية) · تقرير | صفر أخطاء جديدة · نتائج اختبارات موثقة · التقارير الثلاثة النهائية |

**التقارير النهائية:** `DATABASE_ARCHITECTURE.md` (معمارية قديمة/جديدة + ERD + جداول + ملفات) · `DATABASE_MIGRATION_REPORT.md` (استبدالات + نتائج اختبارات + متبقٍّ + جاهزية Supabase) · `SUPABASE_SETUP_GUIDE.md`.

---

## 10. مخاطر التنفيذ المعروفة ومعالجاتها

- **بيئة تنفيذ بلا Flutter SDK** → تثبيت Flutter 3.27.x stable (يطابق ^3.6.1) قبل المرحلة 2؛ بناء الكود عبر build_runner داخل الذاكرة المتاحة (1.9GB) — سيُدار بتشغيلات مجزّأة إن لزم.
- **لا محاكي أجهزة هنا** → الاختبار = unit/widget/integration على Dart + قائمة فحص يدوية للمستخدم على جهازه.
- **حجم الشاشات (1500 سطر)** → لا تقسيم وقائي؛ التعديل الأدنى (تبديل مصدر البيانات) فقط — لا تغيير بصري.
- **أخطاء analyze سابقة** → تُوثَّق ولا تُعدّ "جديدة"؛ ما يعترض البناء يُصلَح ضمن مرحلته.
