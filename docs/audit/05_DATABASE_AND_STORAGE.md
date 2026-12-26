# توثيق قاعدة البيانات والتخزين — Qased

## نظرة عامة

| المخزن | التقنية | الدور | التهيئة الافتراضية |
|--------|---------|------|--------------------|
| المحلي التشغيلي | SQLite عبر Drift (`qased.db`, WAL, schemaVersion 2) | مصدر حقيقة التطبيق محلياً | جاهز دائماً |
| السحابي | PostgreSQL عبر Supabase | مزامنة المحتوى والتفاعلات + Auth + RPC | يحتاج مفاتيح + هجرات مطبّقة |
| ملفات الوسائط | نظام الملفات ← Supabase Storage bucket `poems-media` | صوت/فيديو/صور | الرفع يحتاج دلواً غير معرف ككود |
| القديم المتوازي | SharedPreferences + Hive | جلسة ملف، كاش، Bootstrap ثيم | نشط ويُرحّل إلى SQLite |

مبادئ موحدة: معرّفات `TEXT UUID` مشتركة، وتواريخ `BIGINT epoch ms UTC`، وحذف ناعم Tombstone، و`version` تفاؤلي، و`sync_status` بست قيم (`pending/syncing/synced/failed/conflict/local_only`).

## الجداول (محلي 22 — سحابي 21 دون local_sessions)

| الجدول | الحقول الأساسية (النوع) | المفتاح/قيود | علاقات |
|--------|--------------------------|--------------|--------|
| users | id:text, username:text? unique, name/email/avatar:text, profile_image:text?, user_type:text مقيد, bio/country:text, poetic_schools/awards:text JSON, joined/created/updated:bigint, followers/following/poems_count:int≥0, is_active/is_guest:bool, version:int, sync_status, is_deleted/deleted_at | PK id | مرجع منطقي لمنشورات بلا FK واردة |
| local_sessions | user_id FK, display_name/email/user_type/avatar:text, auth_state مقيد, is_guest:bool, last_server_check_at:bigint?, created/updated:bigint | PK user_id, FK cascade | محلي فقط — **غير مستخدم برمجياً** |
| user_settings | user_id FK, key:text, value:text, updated_at:bigint, sync_status | PK (user_id,key) | إعدادات لكل مستخدم |
| poems | id, poet_id بلا FK, poet_name/image, title/content, poem_type/visibility/media_type مقيدة, description?, audio_url/background_music/video_url?, tags JSON, likes/comments/shares/views_count≥0, is_deleted/deleted_at, created/updated, version, sync_status | PK id + فهارس 6 | أصل التعليقات والتفاعلات والوسائط ب cascade |
| poem_media | id, poem_id FK, local_path?, remote_url?, media_type مقيد, file_size/duration?, content_hash?, upload_status, retry_count, created/updated, sync_status | PK id + فهارس poem/status/hash | رفع مؤجل مستقل |
| comments | id, poem_id FK, user_id بلا FK, user_name/image, content, parent_comment_id?, likes_count, is_deleted/deleted_at, created/updated, version, sync_status | PK id + فهارس poem/user/parent | الردود في المخطط؛ النموذج يفقد الأب |
| comment_likes | id, comment_id FK, user_id, created_at, sync_status | PK id + فريد (comment,user) | إعجاب تعليق |
| likes / saved_poems / shares / views | id, user_id, poem_id FK, created_at, sync_status | PK id + فريد (user,poem) | تفاعلات Set-idempotent |
| follows | id, follower_id, following_id, created_at, sync_status | PK id + فريد الزوج | بلا FK طرفين عمداً |
| notifications | id, recipient_id FK, sender_id?, notification_type مقيد, reference_id?, title/body/content, is_read, created/updated?, sync_status | PK id + فهرس recipient/read/created | Server-authored |
| poetry_notes | id, user_id FK, title/content, note_type/category مقيدة, mood/inspiration?, tags/related_poem_ids JSON, is_favorite/is_public, views/shares_count, is_deleted/deleted_at, created/updated, version, sync_status | PK id + فهارس 4 | أرشيف شخصي |
| collections | id, user_id FK, title, description, tombstone/version/sync | PK id | محلية الاستعمال اليوم |
| collection_poems | collection_id FK, poem_id FK, added_at | PK مركب | عضوية بلا تكرار |
| drafts | id, user_id FK, title/content, poem_type, media_path?, created/updated, sync_status | PK id | مسودات محلية فقط |
| search_history | id, user_id FK, query, created_at:bigint | PK id | سجل بحث المستخدم |
| sync_queue | id, entity_type مقيد, entity_id, operation مقيد, payload JSON, priority:int, created_at, retry_count≥0, last_error?, status, sent_at?, last_attempt_at?, user_id? | PK id + فهرس فريد جزئي نشط | طابور المزامنة |
| sync_metadata | entity_type, last_synced_at?, last_sync_cursor?, last_sync_status, last_error_at? | PK entity_type | **غير مستخدم برمجياً** |
| sync_conflicts | id, entity_type/id, local_payload, remote_payload, detected_at, resolution, resolved_at? | PK id + فهارس entity/resolution | حفظ النسختين |
| migration_log | id:int identity داخلي, source hive/firebase, entity_type/id?, status, error?, migrated_at | فهرس source/status | ترحيل قابل للاستئناف |

## ERD

```mermaid
erDiagram
    USERS ||--o{ LOCAL_SESSIONS : "جلسة محلية"
    USERS ||--o{ USER_SETTINGS : "إعدادات"
    USERS ||--o{ POETRY_NOTES : "ملاحظات"
    USERS ||--o{ COLLECTIONS : "مجموعات"
    USERS ||--o{ DRAFTS : "مسودات"
    USERS ||--o{ SEARCH_HISTORY : "بحث"
    USERS ||--o{ NOTIFICATIONS : "يستلم"
    POEMS ||--o{ POEM_MEDIA : "وسائط"
    POEMS ||--o{ COMMENTS : "تعليقات"
    POEMS ||--o{ LIKES : "إعجابات"
    POEMS ||--o{ SAVED_POEMS : "محفوظات"
    POEMS ||--o{ SHARES : "مشاركات"
    POEMS ||--o{ VIEWS : "مشاهدات"
    COMMENTS ||--o{ COMMENT_LIKES : "إعجاب تعليق"
    COMMENTS ||--o{ COMMENTS : "ردود"
    COLLECTIONS ||--o{ COLLECTION_POEMS : "عناصر"
    POEMS ||--o{ COLLECTION_POEMS : "عضوية"
    USERS ||--o{ FOLLOWS : "follower / following"
```

## CRUD والاتساق

- الكتابة المحلية داخل معاملات تشمل الصف والعدّاد وعملية الطابور.
- الحذف التطبيقي Tombstone في كل الكيانات المحتووية؛ الحذف الفيزيائي Cascade فقط عند حذف أصل محلي فعلي.
- العدّادات مدعومة (Denormalized) محلياً، وسحابياً عبر `bump_counter` عند الإدراج/الحذف الفعلي فقط. لا إعادة حساب دورية.
- السحب لا يعلّو تعديلاً محلياً معلقاً (`sync_status != synced`): يُحفظ تعارض في `sync_conflicts` وتُسوّى كـ`local` عند نجاح رفع المحلي.
- التكرار مغلق بقيود فريدة ثنائية للتفاعلات والمتابعة وعضوية المجموعات، وفهرس نشط فريد لطابور المزامنة.

## التحقق والصلاحيات ومخاطر البيانات

- قيود CHECK على الأنواع والحالات وعدم سالبية العدّادات في الطرفين؛ اختبارات سلامة تتحقق منها محلياً.
- RLS سحابية: كتابة المالك فقط وقراءة العام/الملكي؛ وسائط تُقرأ مع قصيدتها.
- ثغرات موثّقة في التقرير الشامل (القسم 8 وسجل I-06/I-15): تنفيذ RPC لغير المسجلين، سياسات `USING(true)` لجداول تشغيلية، قراءة بريد المستخدمين للمصادقين.
- `visibility/profile_public/show_email` موجودة تخزينياً دون فرض برمجي محلي كامل — لا تعتبرها حماية خصوصية قائمة.

## التخزين المحلي في مقابل السحابي

- **المحلي**: كل شيء يعمل ويُقرأ من SQLite؛ الوسائط الثنائية على القرص؛ SP/Hive بقايا جلسة وثيم وكاش.
- **السحابي (عند التفعيل)**: PostgreSQL للصفوف، Storage للملفات، Auth للهوية. المزامنة أحادية الاتجاه صاعدة من الطوابير إضافة لسحوبات قراءة عند الطلب؛ لا يوجد بث لحظي ولا مؤشرات `sync_metadata` مستخدمة، فتتكرر سحوبات القراءة بنوافذ ثابتة.

## الوسائط والملفات

`poem_media.local_path/remote_url/upload_status/retry_count/content_hash` هي حالة الرفع. الإنشاء يحاول رفعاً فورياً ثم يرحّل الباقي للمدير. الروابط السحابية موقعة لمدة 10 سنوات وتُخزّن في صف القصيدة. عيوب معلومة: الفيديو المؤجل يرفع الأصلي لا المضغوط عند فشل الفوري، ومدة/مصغّرات الوسائط لا تُملأ من شاشة الإنشاء، وصور الشعراء المحلية لا يقبلها معروض الصور الحالي (http فقط).
