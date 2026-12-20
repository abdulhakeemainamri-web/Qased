// ملاحظة موثقة: قيود check() في Drift تستخدم نمط الاستدعاء الذاتي للعمود
// (column.isIn / isBiggerOrEqual) — هذا النمط موثق من Drift رسميًا ولا يُنفَّذ
// وقت التشغيل لأن الكود المولَّد يستبدل الودجات. راجع DATABASE_ARCHITECTURE.md
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

// ==================== جدول القصائد ====================
// يعكس كامل PoemModel الحالية + حقول المواصفة (description, visibility,
// media_type, is_deleted, version, sync_status).
// ملاحظة معمارية: لا Foreign Key على poet_id لأن القصائد تصل من
// أشخاص قد لا يكونوا محليين (Feed) — poet_name/poet_image مخزنتان
// denormalized للعرض كما هي النمط الحالي. التكامل يُحفظ بـ Index.
@DataClassName('PoemEntity')
@TableIndex(name: 'idx_poems_poet_created', columns: {#poetId, #createdAt})
@TableIndex(name: 'idx_poems_created', columns: {#createdAt})
@TableIndex(name: 'idx_poems_type', columns: {#poemType})
@TableIndex(name: 'idx_poems_title', columns: {#title})
@TableIndex(name: 'idx_poems_sync_status', columns: {#syncStatus})
class Poems extends Table {
  /// UUID مشترك مع PostgreSQL
  TextColumn get id => text()();

  /// معرّف الشاعر (قد يكون مستخدمًا غير موجود محليًا — انظر ملاحظة الأعلى)
  TextColumn get poetId => text()();

  /// اسم الشاعر denormalized (كما في PoemModel)
  TextColumn get poetName => text().withDefault(const Constant(''))();

  TextColumn get poetImage => text().nullable()();

  TextColumn get title => text()();
  TextColumn get content => text()();

  /// free | classical | prose (يطابق PoemType.name)
  TextColumn get poemType =>
      text().withDefault(const Constant('free')).check(poemType.isIn(['free', 'classical', 'prose']))();

  /// وصف إضافي (حقل جديد من المواصفة — لا يوجد في الموديل الحالي)
  TextColumn get description => text().nullable()();

  /// public | private | followers
  TextColumn get visibility =>
      text().withDefault(const Constant('public')).check(visibility.isIn(['public', 'private', 'followers']))();

  /// none | audio | video — الوسائط الرئيسية المعلنة
  TextColumn get mediaType =>
      text().withDefault(const Constant('none')).check(mediaType.isIn(['none', 'audio', 'video']))();

  TextColumn get audioUrl => text().nullable()();
  TextColumn get backgroundMusic => text().nullable()();
  TextColumn get videoUrl => text().nullable()();

  /// JSON array من الوسوم
  TextColumn get tags => text().withDefault(const Constant('[]'))();

  // العدّادات: تُخزَّن للعرض السريع وتُعاد حسابها محليًا من الجداول الفرعية
  IntColumn get likesCount =>
      integer().withDefault(const Constant(0)).check(likesCount.isBiggerOrEqual(const Constant(0)))();
  IntColumn get commentsCount =>
      integer().withDefault(const Constant(0)).check(commentsCount.isBiggerOrEqual(const Constant(0)))();
  IntColumn get sharesCount =>
      integer().withDefault(const Constant(0)).check(sharesCount.isBiggerOrEqual(const Constant(0)))();
  IntColumn get viewsCount =>
      integer().withDefault(const Constant(0)).check(viewsCount.isBiggerOrEqual(const Constant(0)))();

  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  IntColumn get deletedAt => integer().nullable()();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  /// إصدار التعاملات المتفائلة — أساس معالجة تعارضات المحتوى
  IntColumn get version => integer().withDefault(const Constant(1))();

  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== جدول وسائط القصائد ====================
// الملفات الثنائية في نظام الملفات — القاعدة تحفظ المسارات والحالة فقط.
@DataClassName('PoemMediaEntity')
@TableIndex(name: 'idx_poem_media_poem', columns: {#poemId})
@TableIndex(name: 'idx_poem_media_upload', columns: {#uploadStatus})
@TableIndex(name: 'idx_poem_media_hash', columns: {#contentHash})
class PoemMedia extends Table {
  TextColumn get id => text()();

  TextColumn get poemId =>
      text().references(Poems, #id, onDelete: KeyAction.cascade)();

  /// مسار الملف داخل مجلد التطبيق (null قبل اختيار الملف)
  TextColumn get localPath => text().nullable()();

  /// الرابط السحابي بعد الرفع (Supabase Storage لاحقًا)
  TextColumn get remoteUrl => text().nullable()();

  /// image | audio | music | video | thumbnail
  TextColumn get mediaType => text().check(mediaType.isIn(['image', 'audio', 'music', 'video', 'thumbnail']))();

  IntColumn get fileSize => integer().nullable()();

  /// مدة الملف بالمللي ثانية (صوت/فيديو)
  IntColumn get duration => integer().nullable()();

  TextColumn get thumbnailPath => text().nullable()();

  /// بصمة SHA-256 لمنع رفع نفس الملف مرتين
  TextColumn get contentHash => text().nullable()();

  /// pending | uploading | uploaded | failed
  TextColumn get uploadStatus =>
      text().withDefault(const Constant('pending')).check(uploadStatus.isIn(['pending', 'uploading', 'uploaded', 'failed']))();

  /// محاولات الرفع الفاشلة (نفاد المحاولات → failed)
  IntColumn get retryCount => integer().withDefault(const Constant(0))();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  Set<Column> get primaryKey => {id};
}
