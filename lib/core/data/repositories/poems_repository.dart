import 'package:qased/core/data/datasources/local/base_local_data_source.dart';
import 'package:qased/core/data/datasources/local/poems_local_data_source.dart';
import 'package:qased/core/data/datasources/remote/remote_data_sources.dart';
import 'package:qased/core/data/repositories/base_repository.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/services/connectivity_service.dart';

/// مستودع القصائد — قراءة محلية + كتابة Local-First + سحب عند التوفر.
class PoemsRepository extends BaseRepository {
  PoemsRepository({
    required super.db,
    required super.sync,
    required this.local,
    required this.remote,
    required this.connectivity,
  });

  final PoemsLocalDataSource local;
  final PoemsRemoteDataSource remote;
  final ConnectivityService connectivity;

  // ==================== القراءة (محلي دائمًا) ====================

  Stream<List<PoemModel>> watchFeed({int limit = 20, String? poemType}) =>
      local.watchFeed(limit: limit, currentUserId: currentUserId, poemType: poemType);

  /// خلاصة المفضلة — القصائد التي حفظها المستخدم الحالي (محلي، لحظي).
  Stream<List<PoemModel>> watchSavedFeed({int limit = 20}) =>
      local.watchSavedFeed(limit: limit, currentUserId: currentUserId);

  /// خلاصة المتابَعين — قصائد من يتابعهم المستخدم الحالي (محلي، لحظي).
  Stream<List<PoemModel>> watchFollowingFeed({int limit = 20}) =>
      local.watchFollowingFeed(limit: limit, currentUserId: currentUserId);

  Stream<PoemModel?> watchPoem(String poemId) =>
      local.watchPoem(poemId, currentUserId: currentUserId);

  Stream<List<PoemModel>> watchPoetPoems(String poetId, {int limit = 20}) =>
      local.watchPoetPoems(poetId, limit: limit, currentUserId: currentUserId);

  Future<PoemModel?> getPoem(String poemId) =>
      local.getPoem(poemId, currentUserId: currentUserId);

  Future<List<PoemModel>> getByType(String poemType, {int limit = 20}) =>
      local.getByType(poemType, limit: limit, currentUserId: currentUserId);

  /// بحث محلي — يعمل دون إنترنت بالكامل.
  /// عند توفر الشبكة يُحدَّث الفهرس أولًا (best-effort).
  Future<List<PoemModel>> search(String query, {int limit = 20}) async {
    if (query.trim().isEmpty) return [];
    if (connectivity.isOnline) {
      try {
        final remoteResults =
            await remote.searchPoems(query, limit: limit);
        for (final p in remoteResults) {
          await local.upsertFromPull(p);
        }
      } catch (_) {
        // السحابة اختيارية — نكمل بالفهرس المحلي
      }
    }
    return local.search(query, limit: limit, currentUserId: currentUserId);
  }

  Future<int> countByPoet(String poetId) => local.countByPoet(poetId);

  /// إدراج صف thumbnail مرفوع لوسائط قصيدة (فيديو) — تفويض للمحلي.
  Future<void> attachThumbnailRow({
    required String poemId,
    required String localPath,
    required String remoteUrl,
  }) =>
      local.attachThumbnailRow(
        poemId: poemId,
        localPath: localPath,
        remoteUrl: remoteUrl,
      );

  /// إسقاط وسائط قصيدة مفردة محليًا (عند إزالة الوسيط أو حذف المنشور) —
  /// يحذف صفوف poem_media وملفات qased_media المرتبطة (لا ملفات المستخدم).
  Future<void> clearUploadedMedia(
    String poemId, {
    List<String> types = const ['video', 'audio', 'music', 'thumbnail'],
  }) =>
      local.clearUploadedMedia(poemId, types: types);

  /// إدراج/تحديث أبعاد فيديو قصيدة (جدول خام poem_media_meta) —
  /// تفويض للمحلي؛ لا يُسقط النشر إن فشل.
  Future<void> attachVideoMediaMeta({
    required String poemId,
    int? width,
    int? height,
    double? aspectRatio,
    int? durationMs,
    int? fileSizeBytes,
  }) =>
      local.attachVideoMediaMeta(
        poemId: poemId,
        width: width,
        height: height,
        aspectRatio: aspectRatio,
        durationMs: durationMs,
        fileSizeBytes: fileSizeBytes,
      );

  /// القصائد المحفوظة للمستخدم الحالي — محلي بالكامل (دون إنترنت).
  Future<List<PoemModel>> getSavedPoems({int limit = 50}) async {
    final uid = currentUserId;
    if (uid == null) return [];
    return local.getSavedPoems(uid, limit: limit, currentUserId: uid);
  }

  /// القصائد المُعجب بها للمستخدم الحالي — محلي بالكامل (دون إنترنت).
  Future<List<PoemModel>> getLikedPoems({int limit = 50}) async {
    final uid = currentUserId;
    if (uid == null) return [];
    return local.getLikedPoems(uid, limit: limit, currentUserId: uid);
  }

  /// بحث كتدفق: يُغذّي الفهرس المحلي من السحابة عند التوفر ثم يبث نتائج
  /// SQLite — يعمل دون إنترنت بالكامل.
  Stream<List<PoemModel>> watchSearch(String query, {int limit = 50}) {
    final q = query.trim();
    if (q.isEmpty) return const Stream.empty();

    if (connectivity.isOnline) {
      // سحب أفضل-جهد (لا يعطل البث المحلي عند الفشل)
      remote.searchPoems(q, limit: limit).then((results) async {
        for (final p in results) {
          await local.upsertFromPull(p);
        }
      }).catchError((_) {});
    }

    return local.watchSearch(q, limit: limit, currentUserId: currentUserId);
  }

  // ==================== السحب (Pull-Through) ====================

  /// تحديث الصفحة الرئيسية من السحابة ثم العودة بالبيانات المحلية
  Future<List<PoemModel>> refresh({int limit = 20}) async {
    if (connectivity.isOnline) {
      try {
        final remotePoems = await remote.getAllPoems(limit: limit);
        for (final p in remotePoems) {
          await local.upsertFromPull(p);
        }
      } catch (e) {
        // فشل السحب لا يُسقط القراءة المحلية
      }
    }
    return local
        .watchFeed(limit: limit, currentUserId: currentUserId)
        .first;
  }

  Future<PoemModel?> refreshPoem(String poemId) async {
    if (connectivity.isOnline) {
      try {
        final remotePoem = await remote.getPoem(poemId);
        if (remotePoem != null) await local.upsertFromPull(remotePoem);
      } catch (_) {}
    }
    return local.getPoem(poemId, currentUserId: currentUserId);
  }

  Future<void> refreshPoetPoems(String poetId, {int limit = 20}) async {
    if (!connectivity.isOnline) return;
    try {
      final remotePoems = await remote.getPoetPoems(poetId, limit: limit);
      for (final p in remotePoems) {
        await local.upsertFromPull(p);
      }
    } catch (_) {}
  }

  // ==================== الكتابة (Local-First) ====================

  void _assertOwnership(String poetId, String action) {
    final uid = currentUserId;
    if (uid != null && uid.isNotEmpty && poetId != uid) {
      throw StateError('لا يمكن $action قصيدة لشاعر آخر');
    }
  }

  /// إنشاء قصيدة — تعمل فورًا محليًا ثم تُرفع عند توفر الشبكة
  Future<void> createPoem(PoemModel poem) async {
    _assertOwnership(poem.poetId, 'إنشاء');
    final withId = poem.id.isEmpty
        ? poem.copyWith(id: BaseLocalDataSource.newId())
        : poem;
    await local.savePoem(withId, userId: withId.poetId);
    await requestDrain();
  }

  Future<void> updatePoem(PoemModel poem) async {
    _assertOwnership(poem.poetId, 'تعديل');
    final existing = await local.getEntity(poem.id);
    if (existing != null) _assertOwnership(existing.poetId, 'تعديل');
    await local.savePoem(poem, userId: poem.poetId);
    await requestDrain();
  }

  /// حذف ناعم (tombstone) — يظهر للحذف فورًا محليًا
  Future<void> deletePoem(String poemId) async {
    await local.softDeletePoem(poemId, userId: currentUserId);
    await requestDrain();
  }
}
