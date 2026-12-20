-- ============================================================================
-- Qased — Supabase (PostgreSQL) Initial Schema
-- مطابق لمخطط SQLite (Drift) في التطبيق: نفس الأسماء، نفس القيود، UUID نصية
-- مشتركة (لا auto-increment كمفتاح مشترك)، والتوقيتات epoch ms UTC (bigint)
-- لتطابق كتابة التطبيق دون تحويل.
--
-- المصدر المعياري: lib/core/database/database_tables/*.dart  (schemaVersion 2)
-- الملاحظات:
--   * local_sessions مستبعد — جلسات محلية على الجهاز فقط (لا تُرفع).
--   * migration_log.id ترقيم داخلي فقط (identity) — لا يُستخدم كمفتاح مشترك.
--   * لا يوجد FK على users.id في: poems.poet_id, comments.user_id,
--     likes.user_id, follows.* — الطرفان قد يكونان من تطبيقات/حسابات أخرى
--     (نفس قرار SQLite الموثق).
-- ============================================================================

-- ============================ المستخدمون ============================

CREATE TABLE users (
  id               text PRIMARY KEY,
  username         text UNIQUE,                       -- nullable: حسابات قديمة
  name             text NOT NULL DEFAULT '',
  email            text NOT NULL DEFAULT '',          -- قد يكون '' للضيف (بلا UNIQUE إلزامي)
  avatar           text NOT NULL DEFAULT '',
  profile_image    text,
  user_type        text NOT NULL DEFAULT 'reader'
                   CHECK (user_type IN ('poet', 'reader')),
  bio              text NOT NULL DEFAULT '',
  country          text NOT NULL DEFAULT '',
  poetic_schools   text NOT NULL DEFAULT '[]',        -- JSON array
  awards           text,                              -- JSON array (nullable)
  joined_at        bigint,                            -- epoch ms UTC
  followers_count  integer NOT NULL DEFAULT 0 CHECK (followers_count >= 0),
  following_count  integer NOT NULL DEFAULT 0 CHECK (following_count >= 0),
  poems_count      integer NOT NULL DEFAULT 0 CHECK (poems_count >= 0),
  is_active        boolean NOT NULL DEFAULT true,
  is_guest         boolean NOT NULL DEFAULT false,
  created_at       bigint NOT NULL,
  updated_at       bigint NOT NULL,
  version          integer NOT NULL DEFAULT 1,
  sync_status      text NOT NULL DEFAULT 'pending'
                   CHECK (sync_status IN
                     ('pending','syncing','synced','failed','conflict','local_only')),
  is_deleted       boolean NOT NULL DEFAULT false,    -- soft delete / tombstone
  deleted_at       bigint
);
CREATE INDEX idx_users_username ON users (username);
CREATE INDEX idx_users_sync_status ON users (sync_status);

-- ============================ إعدادات المستخدم ============================

CREATE TABLE user_settings (
  user_id     text NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  key         text NOT NULL,
  value       text NOT NULL,
  updated_at  bigint NOT NULL,
  sync_status text NOT NULL DEFAULT 'pending'
              CHECK (sync_status IN
                ('pending','syncing','synced','failed','conflict','local_only')),
  PRIMARY KEY (user_id, key)
);

-- ============================ القصائد ============================

CREATE TABLE poems (
  id              text PRIMARY KEY,
  poet_id         text NOT NULL,                      -- بلا FK (انظر الترويسة)
  poet_name       text NOT NULL DEFAULT '',
  poet_image      text,
  title           text NOT NULL,
  content         text NOT NULL,
  poem_type       text NOT NULL DEFAULT 'free'
                  CHECK (poem_type IN ('free', 'classical', 'prose')),
  description     text,
  visibility      text NOT NULL DEFAULT 'public'
                  CHECK (visibility IN ('public', 'private', 'followers')),
  media_type      text NOT NULL DEFAULT 'none'
                  CHECK (media_type IN ('none', 'audio', 'video')),
  audio_url       text,
  background_music text,
  video_url       text,
  tags            text NOT NULL DEFAULT '[]',         -- JSON array
  likes_count     integer NOT NULL DEFAULT 0 CHECK (likes_count >= 0),
  comments_count  integer NOT NULL DEFAULT 0 CHECK (comments_count >= 0),
  shares_count    integer NOT NULL DEFAULT 0 CHECK (shares_count >= 0),
  views_count     integer NOT NULL DEFAULT 0 CHECK (views_count >= 0),
  is_deleted      boolean NOT NULL DEFAULT false,     -- soft delete / tombstone
  deleted_at      bigint,
  created_at      bigint NOT NULL,
  updated_at      bigint NOT NULL,
  version         integer NOT NULL DEFAULT 1,
  sync_status     text NOT NULL DEFAULT 'pending'
                  CHECK (sync_status IN
                    ('pending','syncing','synced','failed','conflict','local_only'))
);
CREATE INDEX idx_poems_poet_created ON poems (poet_id, created_at);
CREATE INDEX idx_poems_created ON poems (created_at);
CREATE INDEX idx_poems_type ON poems (poem_type);
CREATE INDEX idx_poems_title ON poems (title);
CREATE INDEX idx_poems_sync_status ON poems (sync_status);
CREATE INDEX idx_poems_content ON poems (title, content);  -- بحث نصي أساسي

-- ============================ وسائط القصائد ============================
-- لا ثنائية في القاعدة: مسارات محلية + روابط سحابية فقط.

CREATE TABLE poem_media (
  id             text PRIMARY KEY,
  poem_id        text NOT NULL REFERENCES poems (id) ON DELETE CASCADE,
  local_path     text,                                -- مسار داخل التطبيق
  remote_url     text,                                -- بعد الرفع (Supabase Storage)
  media_type     text NOT NULL
                 CHECK (media_type IN
                   ('image', 'audio', 'music', 'video', 'thumbnail')),
  file_size      bigint,
  duration       bigint,                              -- ms
  thumbnail_path text,
  content_hash   text,                                -- SHA-256 — منع رفع مكرر
  upload_status  text NOT NULL DEFAULT 'pending'
                 CHECK (upload_status IN
                   ('pending', 'uploading', 'uploaded', 'failed')),
  retry_count    integer NOT NULL DEFAULT 0,
  created_at     bigint NOT NULL,
  updated_at     bigint NOT NULL,
  sync_status    text NOT NULL DEFAULT 'pending'
                 CHECK (sync_status IN
                   ('pending','syncing','synced','failed','conflict','local_only'))
);
CREATE INDEX idx_poem_media_poem ON poem_media (poem_id);
CREATE INDEX idx_poem_media_upload ON poem_media (upload_status);
CREATE INDEX idx_poem_media_hash ON poem_media (content_hash);

-- ============================ التعليقات ============================

CREATE TABLE comments (
  id                text PRIMARY KEY,
  poem_id           text NOT NULL REFERENCES poems (id) ON DELETE CASCADE,
  user_id           text NOT NULL,                    -- بلا FK (مؤلف قد لا يكون محليًا)
  user_name         text NOT NULL DEFAULT '',         -- denormalized للعرض
  user_image        text,
  content           text NOT NULL,
  parent_comment_id text,                             -- null = رئيسي
  likes_count       integer NOT NULL DEFAULT 0 CHECK (likes_count >= 0),
  is_deleted        boolean NOT NULL DEFAULT false,
  deleted_at        bigint,
  created_at        bigint NOT NULL,
  updated_at        bigint NOT NULL,
  version           integer NOT NULL DEFAULT 1,
  sync_status       text NOT NULL DEFAULT 'pending'
                    CHECK (sync_status IN
                      ('pending','syncing','synced','failed','conflict','local_only'))
);
CREATE INDEX idx_comments_poem_created ON comments (poem_id, created_at);
CREATE INDEX idx_comments_user ON comments (user_id);
CREATE INDEX idx_comments_parent ON comments (parent_comment_id);

-- ============================ إعجابات التعليقات ============================

CREATE TABLE comment_likes (
  id          text PRIMARY KEY,
  comment_id  text NOT NULL REFERENCES comments (id) ON DELETE CASCADE,
  user_id     text NOT NULL,                          -- بلا FK (كما في likes)
  created_at  bigint NOT NULL,
  sync_status text NOT NULL DEFAULT 'pending'
              CHECK (sync_status IN
                ('pending','syncing','synced','failed','conflict','local_only')),
  UNIQUE (comment_id, user_id)                        -- set semantics
);
CREATE INDEX idx_comment_likes_comment ON comment_likes (comment_id);

-- ============================ الإعجابات / المحفوظات / المشاركات / المشاهدات ============================
-- set semantics: فريد (user_id, poem_id) — التكرار no-op idempotent.

CREATE TABLE likes (
  id          text PRIMARY KEY,
  user_id     text NOT NULL,
  poem_id     text NOT NULL REFERENCES poems (id) ON DELETE CASCADE,
  created_at  bigint NOT NULL,
  sync_status text NOT NULL DEFAULT 'pending'
              CHECK (sync_status IN
                ('pending','syncing','synced','failed','conflict','local_only')),
  UNIQUE (user_id, poem_id)
);
CREATE INDEX idx_likes_poem ON likes (poem_id);
CREATE INDEX idx_likes_user ON likes (user_id);
CREATE INDEX idx_likes_user_poem ON likes (user_id, poem_id);

CREATE TABLE saved_poems (
  id          text PRIMARY KEY,
  user_id     text NOT NULL,
  poem_id     text NOT NULL REFERENCES poems (id) ON DELETE CASCADE,
  created_at  bigint NOT NULL,
  sync_status text NOT NULL DEFAULT 'pending'
              CHECK (sync_status IN
                ('pending','syncing','synced','failed','conflict','local_only')),
  UNIQUE (user_id, poem_id)
);
CREATE INDEX idx_saved_user ON saved_poems (user_id);
CREATE INDEX idx_saved_poem ON saved_poems (poem_id);
CREATE INDEX idx_saved_user_poem ON saved_poems (user_id, poem_id);

CREATE TABLE shares (
  id          text PRIMARY KEY,
  user_id     text NOT NULL,
  poem_id     text NOT NULL REFERENCES poems (id) ON DELETE CASCADE,
  created_at  bigint NOT NULL,
  sync_status text NOT NULL DEFAULT 'pending'
              CHECK (sync_status IN
                ('pending','syncing','synced','failed','conflict','local_only')),
  UNIQUE (user_id, poem_id)
);
CREATE INDEX idx_shares_poem ON shares (poem_id);
CREATE INDEX idx_shares_user_poem ON shares (user_id, poem_id);

CREATE TABLE views (
  id          text PRIMARY KEY,
  user_id     text NOT NULL,
  poem_id     text NOT NULL REFERENCES poems (id) ON DELETE CASCADE,
  created_at  bigint NOT NULL,
  sync_status text NOT NULL DEFAULT 'pending'
              CHECK (sync_status IN
                ('pending','syncing','synced','failed','conflict','local_only')),
  UNIQUE (user_id, poem_id)
);
CREATE INDEX idx_views_poem ON views (poem_id);
CREATE INDEX idx_views_user_poem ON views (user_id, poem_id);

-- ============================ المتابعون ============================

CREATE TABLE follows (
  id           text PRIMARY KEY,
  follower_id  text NOT NULL,                         -- بلا FK (الطرفان قد لا يكونان محليين)
  following_id text NOT NULL,
  created_at   bigint NOT NULL,
  sync_status  text NOT NULL DEFAULT 'pending'
               CHECK (sync_status IN
                 ('pending','syncing','synced','failed','conflict','local_only')),
  UNIQUE (follower_id, following_id)
);
CREATE INDEX idx_follows_follower ON follows (follower_id);
CREATE INDEX idx_follows_following ON follows (following_id);
CREATE INDEX idx_follows_pair ON follows (follower_id, following_id);

-- ============================ الإشعارات ============================
-- طبقة محلية + FCM: FCM يبقى كما هو (لا يُستبدل بقاعدة بيانات).

CREATE TABLE notifications (
  id                text PRIMARY KEY,
  recipient_id      text NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  sender_id         text,                             -- بلا FK
  notification_type text NOT NULL
                    CHECK (notification_type IN
                      ('like','comment','follow','message','mention','share','system')),
  reference_id      text,
  title             text NOT NULL DEFAULT '',
  body              text NOT NULL DEFAULT '',
  content           text,
  is_read           boolean NOT NULL DEFAULT false,
  created_at        bigint NOT NULL,
  updated_at        bigint,
  sync_status       text NOT NULL DEFAULT 'pending'
                    CHECK (sync_status IN
                      ('pending','syncing','synced','failed','conflict','local_only'))
);
CREATE INDEX idx_notifications_recipient
  ON notifications (recipient_id, is_read, created_at);
CREATE INDEX idx_notifications_reference ON notifications (reference_id);

-- ============================ الأرشيف الشعري ============================

CREATE TABLE poetry_notes (
  id               text PRIMARY KEY,
  user_id          text NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  title            text NOT NULL,
  content          text NOT NULL,
  note_type        text NOT NULL DEFAULT 'draft'
                   CHECK (note_type IN
                     ('draft','idea','quote','analysis','inspiration')),
  note_category    text NOT NULL DEFAULT 'personal'
                   CHECK (note_category IN
                     ('all','personal','classical','modern','love','nature','social')),
  mood             text,
  inspiration      text,
  tags             text NOT NULL DEFAULT '[]',
  related_poem_ids text NOT NULL DEFAULT '[]',
  is_favorite      boolean NOT NULL DEFAULT false,
  is_public        boolean NOT NULL DEFAULT false,
  views_count      integer NOT NULL DEFAULT 0 CHECK (views_count >= 0),
  shares_count     integer NOT NULL DEFAULT 0 CHECK (shares_count >= 0),
  is_deleted       boolean NOT NULL DEFAULT false,
  deleted_at       bigint,
  created_at       bigint NOT NULL,
  updated_at       bigint NOT NULL,
  version          integer NOT NULL DEFAULT 1,
  sync_status      text NOT NULL DEFAULT 'pending'
                   CHECK (sync_status IN
                     ('pending','syncing','synced','failed','conflict','local_only'))
);
CREATE INDEX idx_notes_user_updated ON poetry_notes (user_id, updated_at);
CREATE INDEX idx_notes_type ON poetry_notes (note_type);
CREATE INDEX idx_notes_category ON poetry_notes (note_category);
CREATE INDEX idx_notes_favorite ON poetry_notes (user_id, is_favorite);

-- ============================ المجموعات ============================

CREATE TABLE collections (
  id          text PRIMARY KEY,
  user_id     text NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  title       text NOT NULL,
  description text NOT NULL DEFAULT '',
  is_deleted  boolean NOT NULL DEFAULT false,
  deleted_at  bigint,
  created_at  bigint NOT NULL,
  updated_at  bigint NOT NULL,
  version     integer NOT NULL DEFAULT 1,
  sync_status text NOT NULL DEFAULT 'pending'
              CHECK (sync_status IN
                ('pending','syncing','synced','failed','conflict','local_only'))
);
CREATE INDEX idx_collections_user ON collections (user_id, updated_at);

CREATE TABLE collection_poems (
  collection_id text NOT NULL REFERENCES collections (id) ON DELETE CASCADE,
  poem_id       text NOT NULL REFERENCES poems (id) ON DELETE CASCADE,
  added_at      bigint NOT NULL,
  PRIMARY KEY (collection_id, poem_id)                -- مفتاح مركب: بدون تكرار
);
CREATE INDEX idx_collection_poems_poem ON collection_poems (poem_id);

-- ============================ المسودات ============================

CREATE TABLE drafts (
  id          text PRIMARY KEY,
  user_id     text NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  title       text NOT NULL DEFAULT '',
  content     text NOT NULL DEFAULT '',
  poem_type   text NOT NULL DEFAULT 'free'
              CHECK (poem_type IN ('free', 'classical', 'prose')),
  media_path  text,                                   -- مسار ملف — لا ثنائية
  created_at  bigint NOT NULL,
  updated_at  bigint NOT NULL,
  sync_status text NOT NULL DEFAULT 'pending'
              CHECK (sync_status IN
                ('pending','syncing','synced','failed','conflict','local_only'))
);
CREATE INDEX idx_drafts_user_updated ON drafts (user_id, updated_at);

-- ============================ سجل البحث ============================

CREATE TABLE search_history (
  id         text PRIMARY KEY,
  user_id    text NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  query      text NOT NULL,
  created_at bigint NOT NULL
);
CREATE INDEX idx_search_history_user ON search_history (user_id, created_at);

-- ============================ طابور المزامنة ============================
-- id = مفتاح idempotency لإعادة المحاولة؛ payload = الحالة النهائية للصف (JSON).

CREATE TABLE sync_queue (
  id              text PRIMARY KEY,
  entity_type     text NOT NULL
                  CHECK (entity_type IN
                    ('user','poem','poem_media','comment','like','saved_poem',
                     'share','view','follow','notification','poetry_note',
                     'collection','collection_poem','draft','settings','session')),
  entity_id       text NOT NULL,
  operation       text NOT NULL CHECK (operation IN ('create','update','delete')),
  payload         text NOT NULL,                       -- JSON
  priority        integer NOT NULL DEFAULT 100,
  created_at      bigint NOT NULL,
  retry_count     integer NOT NULL DEFAULT 0 CHECK (retry_count >= 0),
  last_error      text,
  status          text NOT NULL DEFAULT 'pending'
                  CHECK (status IN
                    ('pending','running','done','failed','dead')),
  sent_at         bigint,
  last_attempt_at bigint,                             -- أساس التأخير الأُسّي
  user_id         text                                -- هوية صاحب العملية
);
CREATE INDEX idx_sync_queue_status_priority
  ON sync_queue (status, priority, created_at);
CREATE INDEX idx_sync_queue_entity ON sync_queue (entity_type, entity_id);
-- فهرس فريد جزئي: صف واحد نشط لكل (entity, operation) → دمج العمليات المتكررة
CREATE UNIQUE INDEX idx_sync_queue_active
  ON sync_queue (entity_type, entity_id, operation)
  WHERE status IN ('pending', 'running');

-- ============================ بيانات المزامنة (cursor) ============================

CREATE TABLE sync_metadata (
  entity_type       text PRIMARY KEY,
  last_synced_at    bigint,
  last_sync_cursor  text,
  last_sync_status  text NOT NULL DEFAULT 'never'
                    CHECK (last_sync_status IN ('never', 'ok', 'error')),
  last_error_at     bigint
);

-- ============================ سجل التعارضات (حفظ الخاسر) ============================
-- نسختان كاملتان لكل تعارض — لا فقدان بيانات أبدًا.

CREATE TABLE sync_conflicts (
  id             text PRIMARY KEY,
  entity_type    text NOT NULL,
  entity_id      text NOT NULL,
  local_payload  text NOT NULL,                        -- JSON
  remote_payload text NOT NULL,                        -- JSON
  detected_at    bigint NOT NULL,
  resolution     text NOT NULL DEFAULT 'pending'
                 CHECK (resolution IN ('pending','local','remote','merged')),
  resolved_at    bigint
);
CREATE INDEX idx_conflicts_entity ON sync_conflicts (entity_type, entity_id);
CREATE INDEX idx_conflicts_resolution ON sync_conflicts (resolution);

-- ============================ سجل الترحيل (قابل للاستئناف) ============================

CREATE TABLE migration_log (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,  -- داخلي فقط
  source      text NOT NULL CHECK (source IN ('hive', 'firebase')),
  entity_type text NOT NULL,                           -- cached_poems | ...
  entity_id   text,                                    -- لمنع التكرار
  status      text NOT NULL DEFAULT 'pending'
              CHECK (status IN ('pending','migrated','failed','skipped')),
  error       text,
  migrated_at bigint NOT NULL
);
CREATE INDEX idx_migration_log_status ON migration_log (source, status);
