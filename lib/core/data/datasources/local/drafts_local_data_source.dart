import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/data/datasources/local/base_local_data_source.dart';

/// مسودة محلية — ميزة جديدة من المواصفة (لا يوجد لها سحاب حاليًا)
///
/// قرار موثّق: المسودات `localOnly` — لا طابور مزامنة حتى تجهيز Supabase.
class DraftModel {
  const DraftModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    this.poemType = 'free',
    this.mediaPath,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String title;
  final String content;
  final String poemType;
  final String? mediaPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  DraftEntity toEntity() => DraftEntity(
        id: id,
        userId: userId,
        title: title,
        content: content,
        poemType: poemType,
        mediaPath: mediaPath,
        createdAt: createdAt.millisecondsSinceEpoch,
        updatedAt: updatedAt.millisecondsSinceEpoch,
        syncStatus: 'local_only',
      );
}

/// مصدر البيانات المحلية للمسودات + سجل البحث
/// (كلاهما محلي بالكامل حاليًا — سجل البحث لا يحتاج مزامنة سحابية)
class DraftsLocalDataSource extends BaseLocalDataSource {
  DraftsLocalDataSource(super.db);

  // ==================== المسودات ====================

  Stream<List<DraftModel>> watchDrafts(String userId) {
    return (db.select(db.drafts)
          ..where((d) => d.userId.equals(userId))
          ..orderBy([(d) => OrderingTerm.desc(d.updatedAt)]))
        .watch()
        .asyncMap((rows) async => rows
            .map((r) => DraftModel(
                  id: r.id,
                  userId: r.userId,
                  title: r.title,
                  content: r.content,
                  poemType: r.poemType,
                  mediaPath: r.mediaPath,
                  createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt),
                  updatedAt: DateTime.fromMillisecondsSinceEpoch(r.updatedAt),
                ))
            .toList());
  }

  Future<void> saveDraft(DraftModel draft) async {
    await db.into(db.drafts).insertOnConflictUpdate(draft.toEntity());
  }

  Future<void> deleteDraft(String draftId) async {
    await (db.delete(db.drafts)..where((d) => d.id.equals(draftId))).go();
  }

  // ==================== سجل البحث ====================

  Future<void> addSearchQuery(String userId, String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    await db.transaction(() async {
      // منع التكرار: احذف نفس الاستعلام ثم أضف الأحدث
      await (db.delete(db.searchHistory)
            ..where((s) => s.userId.equals(userId) & s.query.equals(trimmed)))
          .go();
      await db.into(db.searchHistory).insert(SearchHistoryCompanion.insert(
            id: BaseLocalDataSource.newId(),
            userId: userId,
            query: trimmed,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ));
      // الاحتفاظ بآخر 20 فقط
      final rows = await (db.select(db.searchHistory)
            ..where((s) => s.userId.equals(userId))
            ..orderBy([(s) => OrderingTerm.desc(s.createdAt)])
            ..limit(100))
          .get();
      if (rows.length > 20) {
        final toRemove = rows.skip(20).map((r) => r.id).toList();
        await (db.delete(db.searchHistory)
              ..where((s) => s.id.isIn(toRemove)))
            .go();
      }
    });
  }

  Future<List<String>> getSearchHistory(String userId, {int limit = 20}) async {
    final rows = await (db.select(db.searchHistory)
          ..where((s) => s.userId.equals(userId))
          ..orderBy([(s) => OrderingTerm.desc(s.createdAt)])
          ..limit(limit))
        .get();
    return rows.map((r) => r.query).toList();
  }

  Stream<List<String>> watchSearchHistory(String userId, {int limit = 20}) {
    return (db.select(db.searchHistory)
          ..where((s) => s.userId.equals(userId))
          ..orderBy([(s) => OrderingTerm.desc(s.createdAt)])
          ..limit(limit))
        .watch()
        .map((rows) => rows.map((r) => r.query).toList());
  }

  Future<void> clearSearchHistory(String userId) async {
    await (db.delete(db.searchHistory)..where((s) => s.userId.equals(userId)))
        .go();
  }
}
