import 'package:qased/core/data/datasources/local/archive_local_data_source.dart';
import 'package:qased/core/data/datasources/local/base_local_data_source.dart';
import 'package:qased/core/data/datasources/remote/remote_data_sources.dart';
import 'package:qased/core/data/mappers/entity_mappers.dart';
import 'package:qased/core/data/repositories/base_repository.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/services/connectivity_service.dart';

/// مستودع الأرشيف: ملاحظات شعرية (تُزامَن) + مجموعات (محالية localOnly).
class ArchiveRepository extends BaseRepository {
  ArchiveRepository({
    required super.db,
    required super.sync,
    required this.local,
    required this.remote,
    required this.connectivity,
  });

  final ArchiveLocalDataSource local;
  final ArchiveRemoteDataSource remote;
  final ConnectivityService connectivity;

  // ==================== الملاحظات ====================

  Stream<List<PoetryNote>> watchNotes() {
    final uid = currentUserId;
    if (uid == null) return const Stream.empty();
    return local.watchNotes(uid);
  }

  Future<PoetryNote?> getNote(String noteId) => local.getNote(noteId);

  /// لقطة محلية كاملة (تعتمد عليه واجهة الأرشيف)
  Future<List<PoetryNote>> getLocalNotes() async {
    final uid = currentUserId;
    if (uid == null) return [];
    return local.getNotes(uid);
  }

  Future<List<PoetryNote>> searchNotes(String query) async {
    final uid = currentUserId;
    if (uid == null) return [];
    return local.searchNotes(uid, query);
  }

  Future<List<PoetryNote>> getByCategory(String category) async {
    final uid = currentUserId;
    if (uid == null) return [];
    return local.getByCategory(uid, category);
  }

  Future<List<PoetryNote>> getFavorites() async {
    final uid = currentUserId;
    if (uid == null) return [];
    return local.getFavorites(uid);
  }

  /// سحب ملاحظات المستخدم من السحابة
  Future<void> refreshNotes() async {
    final uid = currentUserId;
    if (uid == null || !connectivity.isOnline) return;
    try {
      final remoteNotes = await remote.getNotes();
      for (final n in remoteNotes) {
        await local.upsertNoteFromPull(n.toEntity(syncStatus: 'synced'));
      }
    } catch (_) {}
  }

  Future<void> saveNote(PoetryNote note) async {
    await local.saveNote(note);
    await requestDrain();
  }

  Future<void> deleteNote(String noteId) async {
    await local.softDeleteNote(noteId, userId: currentUserId);
    await requestDrain();
  }

  // ==================== المجموعات (محالية localOnly) ====================

  Stream<List<CollectionEntity>> watchCollections() {
    final uid = currentUserId;
    if (uid == null) return const Stream.empty();
    return local.watchCollections(uid);
  }

  Future<void> createCollection(String title, {String description = ''}) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.createCollection(
      BaseLocalDataSource.newId(),
      uid,
      title,
      description: description,
    );
    // لا requestDrain — لا سحاب للمجموعات حاليًا (موثق)
  }

  Future<void> addPoemToCollection(String collectionId, String poemId) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.addPoemToCollection(collectionId, poemId, uid);
  }

  Future<void> removePoemFromCollection(
      String collectionId, String poemId) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.removePoemFromCollection(collectionId, poemId, uid);
  }

}
