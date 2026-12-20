import 'package:qased/core/data/datasources/local/drafts_local_data_source.dart';
import 'package:qased/core/data/repositories/base_repository.dart';

/// مستودع البيانات المحلية الخالصة: المسودات + سجل البحث.
/// كلاهما `localOnly` حاليًا (لا سحاب) — لا طابور مزامنة.
class MiscRepository extends BaseRepository {
  MiscRepository({
    required super.db,
    required super.sync,
    required this.local,
  });

  final DraftsLocalDataSource local;

  // ==================== المسودات (محالية بالكامل) ====================

  Stream<List<DraftModel>> watchDrafts() {
    final uid = currentUserId;
    if (uid == null) return const Stream.empty();
    return local.watchDrafts(uid);
  }

  Future<void> saveDraft(DraftModel draft) => local.saveDraft(draft);

  Future<void> deleteDraft(String draftId) => local.deleteDraft(draftId);

  // ==================== سجل البحث (محلي بالكامل) ====================

  Future<void> addSearchQuery(String query) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.addSearchQuery(uid, query);
  }

  Stream<List<String>> watchSearchHistory() {
    final uid = currentUserId;
    if (uid == null) return const Stream.empty();
    return local.watchSearchHistory(uid);
  }

  Future<List<String>> getSearchHistory({int limit = 20}) async {
    final uid = currentUserId;
    if (uid == null) return [];
    return local.getSearchHistory(uid, limit: limit);
  }

  Future<void> clearSearchHistory() async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.clearSearchHistory(uid);
  }
}
