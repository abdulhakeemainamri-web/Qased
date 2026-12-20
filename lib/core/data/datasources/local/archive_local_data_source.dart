import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/database/database_constants.dart';
import 'package:qased/core/data/datasources/local/base_local_data_source.dart';
import 'package:qased/core/data/mappers/entity_mappers.dart';
import 'package:qased/core/models/poetry_note_model.dart';

/// مصدر البيانات المحلية للأرشيف الشعري (ملاحظات + مجموعات)
class ArchiveLocalDataSource extends BaseLocalDataSource {
  ArchiveLocalDataSource(super.db);

  // ==================== الملاحظات ====================

  Stream<List<PoetryNote>> watchNotes(String userId) {
    return (db.select(db.poetryNotes)
          ..where((n) => n.userId.equals(userId) & n.isDeleted.equals(false))
          ..orderBy([(n) => OrderingTerm.desc(n.updatedAt)]))
        .watch()
        .asyncMap((rows) async => rows.map((r) => r.toModel()).toList());
  }

  /// جميع ملاحظات المستخدم (قراءة لقطة)
  Future<List<PoetryNote>> getNotes(String userId) async {
    final rows = await (db.select(db.poetryNotes)
          ..where((n) => n.userId.equals(userId) & n.isDeleted.equals(false))
          ..orderBy([(n) => OrderingTerm.desc(n.updatedAt)]))
        .get();
    return rows.map((r) => r.toModel()).toList();
  }

  Future<PoetryNote?> getNote(String noteId) async {
    final row = await (db.select(db.poetryNotes)
          ..where((n) => n.id.equals(noteId) & n.isDeleted.equals(false)))
        .getSingleOrNull();
    return row?.toModel();
  }

  Future<List<PoetryNote>> searchNotes(String userId, String query) async {
    final q = '%$query%';
    final rows = await (db.select(db.poetryNotes)
          ..where((n) =>
              n.userId.equals(userId) &
              n.isDeleted.equals(false) &
              (n.title.like(q) | n.content.like(q)))
          ..orderBy([(n) => OrderingTerm.desc(n.updatedAt)]))
        .get();
    return rows.map((r) => r.toModel()).toList();
  }

  Future<List<PoetryNote>> getByCategory(String userId, String category) async {
    final rows = await (db.select(db.poetryNotes)
          ..where((n) =>
              n.userId.equals(userId) &
              n.isDeleted.equals(false) &
              n.noteCategory.equals(category))
          ..orderBy([(n) => OrderingTerm.desc(n.updatedAt)]))
        .get();
    return rows.map((r) => r.toModel()).toList();
  }

  Future<List<PoetryNote>> getFavorites(String userId) async {
    final rows = await (db.select(db.poetryNotes)
          ..where((n) =>
              n.userId.equals(userId) &
              n.isDeleted.equals(false) &
              n.isFavorite.equals(true))
          ..orderBy([(n) => OrderingTerm.desc(n.updatedAt)]))
        .get();
    return rows.map((r) => r.toModel()).toList();
  }

  /// حفظ ملاحظة (إنشاء/تعديل) — محلي أولًا + طابور
  Future<void> saveNote(PoetryNote note) async {
    await db.transaction(() async {
      final existing =
          await (db.select(db.poetryNotes)..where((n) => n.id.equals(note.id)))
              .getSingleOrNull();
      final now = DateTime.now().millisecondsSinceEpoch;
      final version = (existing?.version ?? 0) + 1;

      await db.into(db.poetryNotes)
          .insertOnConflictUpdate(note.toCompanion(syncStatus: 'pending'));
      await (db.update(db.poetryNotes)..where((n) => n.id.equals(note.id)))
          .write(PoetryNotesCompanion(
        version: Value(version),
        updatedAt: Value(now),
        syncStatus: const Value('pending'),
      ));
      await enqueue(
        entityType: 'poetry_note',
        entityId: note.id,
        operation:
            existing == null ? SyncOperation.create : SyncOperation.update,
        payload: note.toSyncJson(),
        priority: SyncPriority.archive,
        userId: note.userId,
      );
    });
  }

  Future<void> softDeleteNote(String noteId, {String? userId}) async {
    await db.transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final existing =
          await (db.select(db.poetryNotes)..where((n) => n.id.equals(noteId)))
              .getSingleOrNull();
      if (existing == null) return;
      await (db.update(db.poetryNotes)..where((n) => n.id.equals(noteId)))
          .write(PoetryNotesCompanion(
        isDeleted: const Value(true),
        deletedAt: Value(now),
        updatedAt: Value(now),
        version: Value(existing.version + 1),
        syncStatus: const Value('pending'),
      ));
      await enqueue(
        entityType: 'poetry_note',
        entityId: noteId,
        operation: SyncOperation.delete,
        payload: {'id': noteId},
        priority: SyncPriority.archive,
        userId: userId ?? existing.userId,
      );
    });
  }

  Future<void> upsertNoteFromPull(PoetryNoteEntity entity) async {
    await db.transaction(() async {
      final existing =
          await (db.select(db.poetryNotes)..where((n) => n.id.equals(entity.id)))
              .getSingleOrNull();
      if (existing != null && existing.syncStatus != 'synced') {
        await recordConflict(
          entityType: 'poetry_note',
          entityId: entity.id,
          localPayload: jsonEncode(existing.toModel().toSyncJson()),
          remotePayload: jsonEncode(entity.toModel().toSyncJson()),
        );
        return;
      }
      await db.into(db.poetryNotes).insertOnConflictUpdate(
            PoetryNotesCompanion(
              id: Value(entity.id),
              userId: Value(entity.userId),
              title: Value(entity.title),
              content: Value(entity.content),
              noteType: Value(entity.noteType),
              noteCategory: Value(entity.noteCategory),
              mood: Value(entity.mood),
              inspiration: Value(entity.inspiration),
              tags: Value(entity.tags),
              relatedPoemIds: Value(entity.relatedPoemIds),
              isFavorite: Value(entity.isFavorite),
              isPublic: Value(entity.isPublic),
              viewsCount: Value(entity.viewsCount),
              sharesCount: Value(entity.sharesCount),
              isDeleted: Value(entity.isDeleted),
              createdAt: Value(entity.createdAt),
              updatedAt: Value(entity.updatedAt),
              syncStatus: const Value('synced'),
            ),
          );
    });
  }

  // ==================== المجموعات ====================

  Stream<List<CollectionEntity>> watchCollections(String userId) {
    return (db.select(db.collections)
          ..where((c) => c.userId.equals(userId) & c.isDeleted.equals(false))
          ..orderBy([(c) => OrderingTerm.desc(c.updatedAt)]))
        .watch();
  }

  Future<void> createCollection(String id, String userId, String title,
      {String description = ''}) async {
    await db.transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.into(db.collections).insert(CollectionsCompanion.insert(
            id: id,
            userId: userId,
            title: title,
            description: Value(description),
            createdAt: now,
            updatedAt: now,
            // موثّق: لا يوجد سحاب للمجموعات حاليًا — localOnly حتى Supabase
            syncStatus: const Value('local_only'),
          ));
    });
  }

  Future<void> addPoemToCollection(
      String collectionId, String poemId, String userId) async {
    await db.transaction(() async {
      await db.into(db.collectionPoems).insertOnConflictUpdate(
            CollectionPoemsCompanion(
              collectionId: Value(collectionId),
              poemId: Value(poemId),
              addedAt: Value(DateTime.now().millisecondsSinceEpoch),
            ),
          );
      // localOnly — لا سحاب للمجموعات حاليًا (موثق في DATABASE_ARCHITECTURE)
    });
  }

  Future<void> removePoemFromCollection(
      String collectionId, String poemId, String userId) async {
    await db.transaction(() async {
      await (db.delete(db.collectionPoems)
            ..where((cp) =>
                cp.collectionId.equals(collectionId) &
                cp.poemId.equals(poemId)))
          .go();
    });
  }
}
