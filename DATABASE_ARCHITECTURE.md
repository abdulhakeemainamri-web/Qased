# بنية قاعدة البيانات — Qased

> الوثيقة المرجعية لمخطط قاعدة البيانات وطبقات الوصول إليها.
> المصدر المعياري للكود: `lib/core/database/` (Drift، `schemaVersion = 2`).
> مكملة بـ `SUPABASE_SETUP_GUIDE.md` (طبقة سحابية بنفس المخطط) و
> `DATABASE_MIGRATION_REPORT.md` (سجل نقل البيانات والمراحل).

---

## 1) الفلسفة: Local-First

1. **SQLite (Drift) هو قاعدة البيانات التشغيلية الوحيدة للتطبيق** — كل CRUD
   والبحث والأرشفة والمزامنة تعمل بلا إنترنت.
2. **الشاشات لا تلمس قاعدة البيانات ولا السحابة مباشرة** — تمر عبر طبقة
   `Repository` الموحدة فقط.
3. السحابة (Firebase حاليًا، Supabase لاحقًا) مخزن بعيد عبر واجهات
   `RemoteDataSource` مجرّدة — تُستبدل التنفيذات لا الواجهات.
4. **لا كلمة مرور واحدة تُخزَّن في أي قاعدة** — لا أعمدة اعتماد إطلاقًا.
5. المعرفات **UUID نصية** مشتركة بين SQLite وPostgreSQL (لا auto-increment
   كمفتاح مشترك)، والتوقيتات **epoch ms UTC** (`bigint`) في الطرفين.
6. الحذف **soft delete / tombstone** — الحذف الفيزيائي استثناء موثق.

---

## 2) الطبقات (اتجاه الاعتماد نزولي فقط)

```
┌─────────────────────────────────────────────────────────────┐
│ الشاشات (features/*) — لا imports لـdrift ولا Firebase       │
├─────────────────────────────────────────────────────────────┤
│ Providers (core/providers/*) — الحالة + منطق العرض           │
├─────────────────────────────────────────────────────────────┤
│ Repositories (core/data/repositories/*) — الواجهة الموحدة    │
│   Local-First: قراءة من محلي دائمًا + كتابة محلي فوري +      │
│   إدراج عملية في sync_queue + محاولة رفع عند الاتصال         │
├──────────────────────────┬──────────────────────────────────┤
│ LocalDataSource (drift)  │ RemoteDataSource (Firebase الآن، │
│ + sync/conflict wiring   │  Supabase لاحقًا — نفس الواجهة)  │
├──────────────────────────┴──────────────────────────────────┤
│ AppDatabase (Drift)  │  SyncManager / MediaUploadManager    │
│ 22 جدولاً + indexes  │  طابور + تعارضات + رفع وسائط         │
└─────────────────────────────────────────────────────────────┘
```

**قواعد انتقال صارمة:** لا استيراد `drift` أو `firebase` في `features/`؛
لا استدعاء مباشر لـ`AppDatabase` خارج `core/data` و`core/database`.

---

## 3) المخطط الكامل (22 جدولًا)

> الحالة: `schemaVersion = 2` (v1 = المخطط الأساسي، v2 = `sync_queue.last_attempt_at`
> للتأخير الأُسّي في Phase 5). القيم النصية للتواريخ epoch ms UTC.

### 3.1 المستخدمون والإعدادات

| الجدول | المفتاح | أهم الحقول | القيود/الفهارس |
|---|---|---|---|
| `users` | `id` (UUID) | `username` (UNIQUE، nullable)، `name/email/avatar`، `user_type` ∈ poet/reader، `bio/country`، `poetic_schools`/`awards` JSON، `joined_at`، عدّادات followers/following/poems ≥0، `is_active/is_guest`، `version`، `sync_status`، `is_deleted/deleted_at` (tombstone) | CHECK على enums؛ فهارس username + sync_status. **لا كلمة مرور إطلاقًا** |
| `user_settings` | (`user_id`, `key`) | `value` نص، `updated_at`، `sync_status` | FK → users (cascade) |
| `local_sessions` | `userId` | `auth_state` ∈ signed_in_cloud/signed_in_local/guest/session_expired/signed_out، `last_server_check_at` | **جدول محلي فقط — لا يُرفع للسحابة أبدًا. وجود صف ≠ إثبات دخول** |

### 3.2 القصائد والوسائط

| الجدول | المفتاح | أهم الحقول | القيود/الفهارس |
|---|---|---|---|
| `poems` | `id` (UUID) | `poet_id` **بلا FK** (الشاعر قد لا يكون محلياً — قرار موثق) + `poet_name/poet_image` denormalized، `title/content`، `poem_type` ∈ free/classical/prose، `visibility` ∈ public/private/followers، `media_type` ∈ none/audio/video، `audio_url/background_music/video_url`، `tags` JSON، عدّادات likes/comments/shares/views ≥0، `version`، `sync_status`، tombstone | فهارس: (poet_id, created_at)، created_at، type، title، sync_status، (title, content) للبحث |
| `poem_media` | `id` | `poem_id` FK cascade، `local_path` (مسار داخل التطبيق)، `remote_url` (بعد الرفع)، `media_type` ∈ image/audio/music/video/thumbnail، `file_size/duration`، `content_hash` SHA-256، `upload_status` ∈ pending/uploading/uploaded/failed، `retry_count` | **لا ثنائية في القاعدة** — ملفات في نظام الملفات/Storage فقط؛ فهارس poem + upload_status + hash |

### 3.3 الاجتماعي

| الجدول | المفتاح | أهم الحقول | القيود/الفهارس |
|---|---|---|---|
| `comments` | `id` | `poem_id` FK cascade، `user_id` **بلا FK**، `user_name/user_image` denormalized، `content`، `parent_comment_id` (ردود)، `likes_count` ≥0، tombstone، `version` | فهارس (poem_id, created_at)، user، parent |
| `comment_likes` | `id` | (`comment_id`, `user_id`) **UNIQUE** — دلالات المجموعة | FK comment cascade |
| `likes` | `id` | (`user_id`, `poem_id`) **UNIQUE** — إعجاب مكرر = no-op | FK poem cascade؛ فهارس poem/user/(user,poem) |
| `saved_poems` | `id` | (`user_id`, `poem_id`) UNIQUE | نفس النمط |
| `shares` | `id` | (`user_id`, `poem_id`) UNIQUE | نفس النمط |
| `views` | `id` | (`user_id`, `poem_id`) UNIQUE | نفس النمط |
| `follows` | `id` | (`follower_id`, `following_id`) UNIQUE — **بلا FK** (طرفان قد لا يكونان محليين) | فهارس follower/following/pair |
| `notifications` | `id` | `recipient_id` FK cascade (المستلم)، `sender_id` بلا FK، `notification_type` ∈ like/comment/follow/message/mention/share/system، `reference_id`، `is_read` | فهرس (recipient_id, is_read, created_at). **FCM يبقى منفصلًا — لا يُستبدل** |

### 3.4 الأرشيف والمسودات

| الجدول | المفتاح | أهم الحقول | القيود/الفهارس |
|---|---|---|---|
| `poetry_notes` | `id` | `user_id` FK، `title/content`، `note_type` ∈ draft/idea/quote/analysis/inspiration، `note_category` ∈ 7 قيم، `mood/inspiration`، `tags/related_poem_ids` JSON، `is_favorite/is_public`، tombstone، `version` | فهارس (user, updated_at)، type، category، (user, is_favorite) |
| `collections` | `id` | `user_id` FK، `title/description`، tombstone، `version` | فهرس (user_id, updated_at) |
| `collection_poems` | **(`collection_id`, `poem_id`)** مركب | `added_at` | FKs cascade للطرفين؛ يمنع تكرار القصيدة في المجموعة |
| `drafts` | `id` | `user_id` FK، `title/content`، `poem_type`، `media_path` (لا ثنائية) | فهرس (user_id, updated_at) |
| `search_history` | `id` | `user_id` FK cascade، `query`، `created_at` — **يستبدل `recent_searches` في SharedPreferences** | فهرس (user_id, created_at) |

### 3.5 المزامنة والترحيل

| الجدول | المفتاح | أهم الحقول | القيود/الفهارس |
|---|---|---|---|
| `sync_queue` | `id` (UUID = مفتاح idempotency) | `entity_type` ∈ 16 قيمة، `entity_id`، `operation` ∈ create/update/delete، `payload` JSON (الحالة النهائية → عملية idempotent)، `priority` (SyncPriority)، `retry_count` ≥0، `last_error`، `status` ∈ pending/running/done/failed/dead، `sent_at`، `last_attempt_at` (أساس التأخير الأُسّي)، `user_id` | فهارس (status, priority, created_at)، (entity_type, entity_id)، و**فريد جزئي** `idx_sync_queue_active WHERE status IN (pending, running)` لكل (entity_type, entity_id, operation) → دمج العمليات المتكررة |
| `sync_metadata` | `entity_type` | `last_synced_at`، `last_sync_cursor`، `last_sync_status` ∈ never/ok/error، `last_error_at` | مؤشرات سحب cursor-based |
| `sync_conflicts` | `id` | `entity_type/entity_id`، **نسختان كاملتان** `local_payload` + `remote_payload`، `detected_at`، `resolution` ∈ pending/local/remote/merged، `resolved_at` | **حفظ الخاسر — لا فقدان بيانات أبدًا** |
| `migration_log` | `id` identity **داخلي فقط** | `source` ∈ hive/firebase (hive = أي تخزين محلي قديم)، `entity_type` (مفتاح المصدر)، `entity_id` (لمنع التكرار)، `status` ∈ pending/migrated/failed/skipped، `error`، `migrated_at` | **ترحيل قابل للاستئناف** — إعادة التشغيل تكمل من حيث توقفت |

---

## 4) محرك المزامنة (Phase 5)

### 4.1 الطابور — قواعد التنفيذ

1. **الترتيب:** `priority` الأصغر أولًا (users=10 → poem_media=20 → poems=30 →
   comments=40 → interactions=50 → archive=60 → settings=70 → notifications=80)
   ثم `created_at`.
2. **Idempotency:** معرّف العملية UUID يُعاد استخدامه عند إعادة المحاولة؛
   `payload` يحمل الحالة النهائية فيعيد التطبيق نفسه نتيجة موحّدة؛ الفهرس
   الفريد الجزئي يمنع تضاعف العملية النشطة.
3. **التأخير الأُسّي:** المرشحات تُقرأ دفعةً، والفشل يضع `last_attempt_at`؛
   إعادة المحاولة الأولى فورية (استجابة سريعة لعودة الاتصال)، ثم
   `5s × 2^(retry−1)` بحد أقصى 5 دقائق؛ عند `retry_count ≥ 3` → `dead`
   (إعادة يدوية عبر `retryFailed(includeDead: true)`).
4. **تعافي الانهيارات:** صفوف `running` المعلّقة تعود `pending` في بداية كل
   drain — لا عملية تضيع بين الإغلاق والتشغيل.
5. **التنقية:** `done` الأقدم من 7 أيام تُحذف تلقائيًا؛ `dead` بانتظار قرار
   يدوي (`purgeDead`).
6. **بدون اتصال:** لا إرسال إطلاقًا (`IsOffline = queued فقط`) — الكتابة
   المحلية تبقى فورية في كل الأحوال.
7. **تشغيل تلقائي:** دوري كل 60 ثانية + فوري عند عودة الاتصال — يبدأ في
   `ServiceLocator.init()` فقط (أبدًا في وضع الاختبار).

### 4.2 التعارضات — لكل كيان استراتيجية (لا LWW أعمى)

- **السحب أثناء وجود تعديل محلي معلّق** → `recordConflict`: نسختان كاملتان في
  `sync_conflicts` (dedup: صف واحد pending لكل كيان)، و**تبقى النسخة المحلية
  مطبَّقة**.
- **نجاح الرفع** → تسوية التعارض `resolution = local` (ما رفعناه هو الحقيقة).
- **فشل الرفع** → التعارض يبقى `pending` (لا فقدان).
- الإصدار `version` على الكيانات يدعم المقارنة المتفائلة لاحقًا.

### 4.3 الوسائط (MediaUploadManager)

- مسارات الملفات في `poem_media.local_path` — **لا ثنائية في القاعدة**.
- الحالات: `pending → uploading → uploaded | failed` (حد 3 محاولات، إعادة
  يدوية بـ`retryAll`).
- **النشر دون اتصال:** القصيدة تُنشأ أولًا (FK سليم) ثم يُسجَّل الملف
  المحلي في `poem_media` كرفع مؤجل؛ عند الاتصال يُرفع، ويُحدَّث صف القصيدة
  بالرابط ويُرفع تحديثها عبر الطابور (payload محدث لا قديم).
- المُرفِع قابل للحقن (Firebase Storage افتراضيًا، وهمي في الاختبارات).

---

## 5) ترحيل التخزين القديم (Phase 6)

`LegacyDataMigrator` ينقل SharedPreferences + صندوق Hive إلى SQLite:

| مفتاح المصدر | الوجهة | الحالة |
|---|---|---|
| `cached_poems` (+ `cached_poems_by_poet_*`) | `poems` | `synced` (بيانات سحابية) |
| `cached_user_*` / `cached_users` | `users` | `synced` |
| `cached_comments_*` | `comments` | `synced` |
| `recent_searches` | `search_history` | يحتاج `currentUserId` — يُترك لجولة قادمة |
| `pending_likes` | صف `likes` + عملية like create/delete | `pending` (يرفعها المحرك) |
| `pending_saves` | صف `saved_poems` + عملية | `pending` |
| `pending_comments` | صف `comments` + عدّاد + عملية create | `pending` |
| `settings_sync_queue` | `user_settings` + عملية settings | `pending` |
| `cache_timestamp_*` + تفضيلات الجهاز (`dark_mode`…) | — | `skipped` (مكانها SP عن قصد) |

**ضوابط السلامة:** البيانات الموجودة في SQLite أصلًا لا تُستبدل أبدًا؛ كل صف
يُسجَّل مصيره في `migration_log` (إعادة التشغيل لا تكرر)؛ الإدخالات التالفة
`failed` مع الخطأ ولا توقف الجولة؛ **لا يُحذف أي شيء من المصدر**.

---

## 6) التوافق مع PostgreSQL / Supabase

- نفس أسماء الجداول والأعمدة (`snake_case`) ونفس القيود CHECK وال UNIQUE.
- UUID نصية في الطرفين — لا auto-increment كمفتاح مشترك (استثناء: `migration_log.id`
  ترقيم داخلي فقط).
- التوقيتات epoch ms في الطرفين — كتابة التطبيق تعمل دون تحويل.
- `local_sessions` مستبعد عن السحابة عمدًا (مخطط Phase 7: 21 جدولًا).
- RLS يفرض الملكية على مستوى الصف — راجع `SUPABASE_SETUP_GUIDE.md` القسم 7.

---

## 7) خصائص التكامل (integrity) المضمونة باختبارات

1. **Foreign keys مفعّلة** وسلّاقات cascade (قصيدة → وسائط/تعليقات/إعجابات…).
2. **قيود CHECK** على كل عمود حالة/enum؛ عدّادات ≥ 0.
3. **unique (set semantics):** إعجاب/حفظ/مشاركة/مشاهدة/متابعة/إضافة مجموعة
   لا تتكرر.
4. **الفهرس الفريد الجزئي** للطابور يمنع عملية نشطة مكررة.
5. **معاملات ذرية:** نشر قصيدة + إدراج عملية مزامنة = وحدة واحدة (نجاح أو
   فشل كامل).
6. **بدون أعمدة كلمات مرور/أسرار** في أي جدول (مُختبَر صراحة).

---

## 8) خريطة الفهارس السريعة

```
idx_poems_poet_created      idx_comments_poem_created   idx_likes_user_poem
idx_poems_created           idx_comments_user           idx_saved_user_poem
idx_poems_title             idx_comments_parent         idx_follows_pair
idx_poems_type              idx_notifications_recipient idx_search_history_user
idx_poems_content (بحث)     idx_notes_user_updated      idx_sync_queue_status_priority
idx_poems_sync_status       idx_collections_user        idx_sync_queue_active (فريد جزئي)
idx_users_username          idx_drafts_user_updated     idx_conflicts_entity
idx_poem_media_poem/upload/hash                          idx_migration_log_status
```
