// ملاحظة موثقة: قيود check() في Drift تستخدم نمط الاستدعاء الذاتي للعمود
// (column.isIn / isBiggerOrEqual) — هذا النمط موثق من Drift رسميًا ولا يُنفَّذ
// وقت التشغيل لأن الكود المولَّد يستبدل الودجات. راجع DATABASE_ARCHITECTURE.md
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

// ==================== طابور المزامنة ====================
// كل عملية كتابة محلية تُسجَّل هنا بصف واحد:
// - id = معرّف العملية UUID (idempotency key — منع التنفيذ مرتين)
// - priority + created_at = الترتيب المنطقي للتنفيذ
// - payload = الحالة النهائية للصف (JSON) لتصبح العملية idempotent
@DataClassName('SyncQueueItem')
@TableIndex(name: 'idx_sync_queue_status_priority', columns: {#status, #priority, #createdAt})
@TableIndex(name: 'idx_sync_queue_entity', columns: {#entityType, #entityId})
class SyncQueue extends Table {
  /// معرّف العملية UUID — يُعاد استخدامه عند إعادة المحاولة (idempotency)
  TextColumn get id => text()();

  /// user | poem | poem_media | comment | like | saved_poem | share | view |
  /// follow | notification | poetry_note | collection | collection_poem |
  /// draft | settings | session
  TextColumn get entityType => text().check(entityType.isIn(['user', 'poem', 'poem_media', 'comment', 'like', 'saved_poem', 'share', 'view', 'follow', 'notification', 'poetry_note', 'collection', 'collection_poem', 'draft', 'settings', 'session']))();

  /// معرّف الكيان المتأثر (UUID)
  TextColumn get entityId => text()();

  /// create | update | delete
  TextColumn get operation =>
      text().check(operation.isIn(['create', 'update', 'delete']))();

  /// الحالة النهائية للصف بصيغة JSON — التطبيق مضمون لو نُفِّذت العملية
  TextColumn get payload => text()();

  /// أولوية التنفيذ (SyncPriority) — الأصغر أولًا
  IntColumn get priority => integer().withDefault(const Constant(100))();

  IntColumn get createdAt => integer()();

  IntColumn get retryCount =>
      integer().withDefault(const Constant(0)).check(retryCount.isBiggerOrEqual(const Constant(0)))();

  TextColumn get lastError => text().nullable()();

  /// pending | running | done | failed | dead (نفاد المحاولات)
  TextColumn get status =>
      text().withDefault(const Constant('pending')).check(status.isIn(['pending', 'running', 'done', 'failed', 'dead']))();

  /// وقت آخر إرسال ناجح (epoch ms UTC)
  IntColumn get sentAt => integer().nullable()();

  /// وقت آخر محاولة إرسال (نجحت أو فشلت) — أساس التأخير الأُسّي
  IntColumn get lastAttemptAt => integer().nullable()();

  /// هوية المستخدم الذي تنتمي إليه العملية (للفلترة عند تبديل الحساب)
  TextColumn get userId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  /// فهرس فريد جزئي يُنشأ في onCreate:
  /// صف واحد فقط pending/running لكل (entity, operation)
  /// → دمج (collapsing) العمليات المتكررة على نفس الكيان
}

// ==================== بيانات المزامنة (Cursor/Cursor-based pulls) ====================
@DataClassName('SyncMetadataEntity')
class SyncMetadata extends Table {
  /// user | poem | comment | ... (اسم الكيان)
  TextColumn get entityType => text()();

  /// آخر مزامنة ناجحة (epoch ms UTC)
  IntColumn get lastSyncedAt => integer().nullable()();

  /// مؤشر آخر سحب (timestamp أو cursor string حسب المصدر)
  TextColumn get lastSyncCursor => text().nullable()();

  /// never | ok | error
  TextColumn get lastSyncStatus =>
      text().withDefault(const Constant('never')).check(lastSyncStatus.isIn(['never', 'ok', 'error']))();

  IntColumn get lastErrorAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {entityType};
}

// ==================== سجل التعارضات (حفظ الخاسر) ====================
// عند تعارض مزامنة تُحفظ نسختان كاملتان هنا — لا فقدان بيانات أبدًا.
@DataClassName('SyncConflictEntity')
@TableIndex(name: 'idx_conflicts_entity', columns: {#entityType, #entityId})
@TableIndex(name: 'idx_conflicts_resolution', columns: {#resolution})
class SyncConflicts extends Table {
  TextColumn get id => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();

  /// الحالة المحلية وقت الاكتشاف (JSON)
  TextColumn get localPayload => text()();

  /// الحالة السحابية وقت الاكتشاف (JSON)
  TextColumn get remotePayload => text()();

  IntColumn get detectedAt => integer()();

  /// pending | local | remote | merged
  TextColumn get resolution =>
      text().withDefault(const Constant('pending')).check(resolution.isIn(['pending', 'local', 'remote', 'merged']))();

  IntColumn get resolvedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== سجل ترحيل البيانات (Hive -> SQLite) ====================
// قابل للاستئناف: كل صف يُسجَّل مصيره — إعادة التشغيل تكمل من حيث توقفت.
@DataClassName('MigrationLogEntry')
@TableIndex(name: 'idx_migration_log_status', columns: {#source, #status})
class MigrationLog extends Table {
  /// ترقيم داخلي فقط (لا يُستخدم كمعرف مشترك بين القاعدتين)
  IntColumn get id => integer().autoIncrement()();

  /// hive | firebase
  TextColumn get source => text().check(source.isIn(['hive', 'firebase']))();

  /// مجموعة المصدر: cached_poems | pending_likes | recent_searches | ...
  TextColumn get entityType => text()();

  /// معرّف الصف الأصلي (إن وُجد) — لمنع التكرار عند إعادة الترحيل
  TextColumn get entityId => text().nullable()();

  /// pending | migrated | failed | skipped
  TextColumn get status => text().withDefault(const Constant('pending')).check(status.isIn(['pending', 'migrated', 'failed', 'skipped']))();

  TextColumn get error => text().nullable()();

  IntColumn get migratedAt => integer()();
}
