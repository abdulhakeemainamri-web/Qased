// ملاحظة موثقة: قيود check() في Drift تستخدم نمط الاستدعاء الذاتي للعمود
// (column.isIn / isBiggerOrEqual) — هذا النمط موثق من Drift رسميًا ولا يُنفَّذ
// وقت التشغيل لأن الكود المولَّد يستبدل الودجات. راجع DATABASE_ARCHITECTURE.md
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import 'poems_tables.dart';
import 'users_tables.dart';

// ==================== الأرشيف الشعري (ملاحظات) ====================
// يعكس كامل PoetryNote الحالية (poetry_note_model.dart) دون حذف أي حقل.
@DataClassName('PoetryNoteEntity')
@TableIndex(name: 'idx_notes_user_updated', columns: {#userId, #updatedAt})
@TableIndex(name: 'idx_notes_type', columns: {#noteType})
@TableIndex(name: 'idx_notes_category', columns: {#noteCategory})
@TableIndex(name: 'idx_notes_favorite', columns: {#userId, #isFavorite})
class PoetryNotes extends Table {
  TextColumn get id => text()();

  /// مالكة الملاحظة — محلي دائمًا (FK سليم)
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();

  TextColumn get title => text()();
  TextColumn get content => text()();

  /// draft | idea | quote | analysis | inspiration (يطابق NoteType.name)
  TextColumn get noteType => text().withDefault(const Constant('draft')).check(noteType.isIn(['draft', 'idea', 'quote', 'analysis', 'inspiration']))();

  /// all | personal | classical | modern | love | nature | social (يطابق NoteCategory.name)
  TextColumn get noteCategory =>
      text().withDefault(const Constant('personal')).check(noteCategory.isIn(['all', 'personal', 'classical', 'modern', 'love', 'nature', 'social']))();

  TextColumn get mood => text().nullable()();
  TextColumn get inspiration => text().nullable()();

  /// JSON arrays — tags و related_poem_ids
  TextColumn get tags =>
      text().withDefault(const Constant('[]'))();
  TextColumn get relatedPoemIds =>
      text().withDefault(const Constant('[]'))();

  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  BoolColumn get isPublic => boolean().withDefault(const Constant(false))();

  IntColumn get viewsCount =>
      integer().withDefault(const Constant(0)).check(viewsCount.isBiggerOrEqual(const Constant(0)))();
  IntColumn get sharesCount =>
      integer().withDefault(const Constant(0)).check(sharesCount.isBiggerOrEqual(const Constant(0)))();

  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  IntColumn get deletedAt => integer().nullable()();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();

  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== مجموعات الأرشيف (Collections) ====================
// ميزة جديدة من المواصفة — لا توجد في النظام الحالي.
@DataClassName('CollectionEntity')
@TableIndex(name: 'idx_collections_user', columns: {#userId, #updatedAt})
class Collections extends Table {
  TextColumn get id => text()();
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();

  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();

  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  IntColumn get deletedAt => integer().nullable()();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();

  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== علاقة المجموعة بالقصائد ====================
@DataClassName('CollectionPoemEntity')
@TableIndex(name: 'idx_collection_poems_poem', columns: {#poemId})
class CollectionPoems extends Table {
  TextColumn get collectionId =>
      text().references(Collections, #id, onDelete: KeyAction.cascade)();

  TextColumn get poemId =>
      text().references(Poems, #id, onDelete: KeyAction.cascade)();

  IntColumn get addedAt => integer()();

  /// مفتاح مركب — يمنع تكرار القصيدة داخل المجموعة
  @override
  Set<Column> get primaryKey => {collectionId, poemId};
}

// ==================== المسودات ====================
// ميزة جديدة من المواصفة — مسودات محلية للمستخدم.
@DataClassName('DraftEntity')
@TableIndex(name: 'idx_drafts_user_updated', columns: {#userId, #updatedAt})
class Drafts extends Table {
  TextColumn get id => text()();
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();

  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get content => text().withDefault(const Constant(''))();

  /// free | classical | prose
  TextColumn get poemType =>
      text().withDefault(const Constant('free')).check(poemType.isIn(['free', 'classical', 'prose']))();

  /// مسار ملف وسائط مرتبط بالمسودة (صوت/صورة) — لا ثنائيات في القاعدة
  TextColumn get mediaPath => text().nullable()();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== سجل البحث ====================
// يستبدل recent_searches في SharedPreferences.
@DataClassName('SearchHistoryEntity')
@TableIndex(name: 'idx_search_history_user', columns: {#userId, #createdAt})
class SearchHistory extends Table {
  TextColumn get id => text()();
  TextColumn get userId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();

  TextColumn get query => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
