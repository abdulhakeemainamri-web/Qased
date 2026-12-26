import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/database/database_constants.dart';
import 'package:qased/core/data/datasources/local/base_local_data_source.dart';
import 'package:qased/core/data/mappers/entity_mappers.dart';
import 'package:qased/core/models/poem_model.dart';

/// مصدر البيانات المحلية للقصائد (SQLite/Drift) — المصدر التشغيلي للقراءة.
///
/// قواعد مهمة:
/// - القراءة تُصفِّي القصائد المحذوفة (tombstone) دائمًا
/// - `upsertFromPull` لا يعلّل تعديلات محلية معلّقة (sync_status != synced)
/// - العدّادات تُحدَّث بالفرق (delta) عند التفاعلات، وتُستبدل بقيم الخادم عند السحب
class PoemsLocalDataSource extends BaseLocalDataSource {
  PoemsLocalDataSource(super.db);

  // ==================== القراءة ====================

  Future<PoemEntity?> getEntity(String poemId) {
    return (db.select(db.poems)
          ..where((p) => p.id.equals(poemId) & p.isDeleted.equals(false)))
        .getSingleOrNull();
  }

  /// قراءة مع تعبئة علمي الإعجاب/الحفظ للمستخدم الحالي
  Future<PoemModel?> getPoem(String poemId, {String? currentUserId}) async {
    final entity = await getEntity(poemId);
    if (entity == null) return null;
    final flags = await _flagsFor([poemId], currentUserId);
    final model = entity.toModel(
      isLiked: flags[poemId]?.$1 ?? false,
      isSaved: flags[poemId]?.$2 ?? false,
    );
    return (await _applyImages([model])).single;
  }

  Stream<PoemModel?> watchPoem(String poemId, {String? currentUserId}) {
    return (db.select(db.poems)
          ..where((p) => p.id.equals(poemId) & p.isDeleted.equals(false)))
        .watchSingleOrNull()
        .asyncMap((entity) async {
      if (entity == null) return null;
      final flags = await _flagsFor([poemId], currentUserId);
      final model = entity.toModel(
        isLiked: flags[poemId]?.$1 ?? false,
        isSaved: flags[poemId]?.$2 ?? false,
      );
      return (await _applyImages([model])).single;
    });
  }

  /// تدفق الصفحة الرئيسية (الأحدث أولًا)
  Stream<List<PoemModel>> watchFeed({int limit = 20, String? currentUserId}) {
    return (db.select(db.poems)
          ..where((p) => p.isDeleted.equals(false))
          ..orderBy([(p) => OrderingTerm.desc(p.createdAt)])
          ..limit(limit))
        .watch()
        .asyncMap((rows) => _withFlags(rows, currentUserId));
  }

  Stream<List<PoemModel>> watchPoetPoems(String poetId,
      {int limit = 20, String? currentUserId}) {
    return (db.select(db.poems)
          ..where((p) => p.poetId.equals(poetId) & p.isDeleted.equals(false))
          ..orderBy([(p) => OrderingTerm.desc(p.createdAt)])
          ..limit(limit))
        .watch()
        .asyncMap((rows) => _withFlags(rows, currentUserId));
  }

  Future<List<PoemModel>> getByType(String poemType,
      {int limit = 20, String? currentUserId}) async {
    final rows = await (db.select(db.poems)
          ..where((p) =>
              p.poemType.equals(poemType) & p.isDeleted.equals(false))
          ..orderBy([(p) => OrderingTerm.desc(p.createdAt)])
          ..limit(limit))
        .get();
    return _withFlags(rows, currentUserId);
  }

  /// بحث محلي (يعمل دون إنترنت)
  Future<List<PoemModel>> search(String query,
      {int limit = 20, String? currentUserId}) async {
    final q = '%$query%';
    final rows = await (db.select(db.poems)
          ..where((p) =>
              p.isDeleted.equals(false) &
              (p.title.like(q) | p.content.like(q) | p.poetName.like(q)))
          ..orderBy([(p) => OrderingTerm.desc(p.createdAt)])
          ..limit(limit))
        .get();
    return _withFlags(rows, currentUserId);
  }

  /// بحث على هيئة تدفق (يتحدث تلقائيًا مع أي تغيير في الجدول)
  Stream<List<PoemModel>> watchSearch(String query,
      {int limit = 50, String? currentUserId}) {
    final q = '%$query%';
    return (db.select(db.poems)
          ..where((p) =>
              p.isDeleted.equals(false) &
              (p.title.like(q) | p.content.like(q) | p.poetName.like(q)))
          ..orderBy([(p) => OrderingTerm.desc(p.createdAt)])
          ..limit(limit))
        .watch()
        .asyncMap((rows) => _withFlags(rows, currentUserId));
  }

  Future<int> countByPoet(String poetId) async {
    final count = db.poems.id.count();
    final q = db.selectOnly(db.poems)
      ..addColumns([count])
      ..where(db.poems.poetId.equals(poetId) &
          db.poems.isDeleted.equals(false));
    final row = await q.getSingle();
    return row.read(count) ?? 0;
  }

  // ==================== الكتابة (محلي + طابور) ====================

  /// إنشاء/تحديث قصيدة كعملية مستخدم محلية (Local-First)
  Future<void> savePoem(PoemModel poem, {String? userId}) async {
    await db.transaction(() async {
      final existing = await (db.select(db.poems)
            ..where((p) => p.id.equals(poem.id)))
          .getSingleOrNull();
      // حارس ملكية: لا يمكن لكاتب آخر إعادة كتابة صف قصيدة قائمة —
      // الواجهة ليست حد الأمان؛ هذا الحارس + RLS الخادم معًا يغلقانه.
      if (existing != null && existing.poetId != poem.poetId) {
        throw StateError(
            'لا يمكن تعديل قصيدة مملوكة لشاعر آخر (${existing.poetId})');
      }
      final now = DateTime.now().millisecondsSinceEpoch;
      final version = (existing?.version ?? 0) + 1;

      await db.into(db.poems)
          .insertOnConflictUpdate(poem.toCompanion(syncStatus: 'pending'));
      // زيادة الإصدار + الطابع الزمني بعد الإدراج (تعمل معاملة واحدة)
      await (db.update(db.poems)..where((p) => p.id.equals(poem.id))).write(
        PoemsCompanion(
          version: Value(version),
          updatedAt: Value(now),
          syncStatus: const Value('pending'),
        ),
      );
      // استمرارية الصور محليًا: مطابقة صفوف poem_media مع قائمة الصور
      // (الجدول poems بلا عمود صور بعد — انظر _imagesByPoem).
      await _syncImageRows(poem);
      await enqueue(
        entityType: 'poem',
        entityId: poem.id,
        operation: existing == null ? SyncOperation.create : SyncOperation.update,
        payload: poem.toSyncJson(),
        priority: SyncPriority.poems,
        userId: userId ?? poem.poetId,
      );
    });
  }

  /// حذف ناعم (Tombstone) + طابور حذف
  Future<void> softDeletePoem(String poemId, {String? userId}) async {
    await db.transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final existing = await (db.select(db.poems)
            ..where((p) => p.id.equals(poemId)))
          .getSingleOrNull();
      if (existing == null) return;
      if (userId != null && existing.poetId != userId) {
        throw StateError('لا يمكن حذف قصيدة مملوكة لشاعر آخر');
      }

      await (db.update(db.poems)..where((p) => p.id.equals(poemId))).write(
        PoemsCompanion(
          isDeleted: const Value(true),
          deletedAt: Value(now),
          updatedAt: Value(now),
          version: Value(existing.version + 1),
          syncStatus: const Value('pending'),
        ),
      );
      await enqueue(
        entityType: 'poem',
        entityId: poemId,
        operation: SyncOperation.delete,
        payload: {'id': poemId},
        priority: SyncPriority.poems,
        userId: userId,
      );
    });
  }

  // ==================== السحب من الخادم (Pull) ====================

  /// إدراج نتيجة سحب — لا يعلّل تعديلات محلية معلّقة
  Future<void> upsertFromPull(PoemModel poem) async {
    await db.transaction(() async {
      final existing =
          await (db.select(db.poems)..where((p) => p.id.equals(poem.id)))
              .getSingleOrNull();
      if (existing != null && existing.syncStatus != 'synced') {
        // تعارض: تعديل محلي معلّق + نسخة سحابية — نحفظ النسختين
        final localWithImages =
            (await _applyImages([existing.toModel()])).single;
        await recordConflict(
          entityType: 'poem',
          entityId: poem.id,
          localPayload: jsonEncode(localWithImages.toSyncJson()),
          remotePayload: jsonEncode(poem.toSyncJson()),
        );
        return; // المحلية تبقى حتى ينجح الرفع ثم تُسوَّى
      }
      await db.into(db.poems).insertOnConflictUpdate(
            poem.toCompanion(syncStatus: 'synced'),
          );
      await _syncImageRows(poem);
    });
  }

  /// تحديث عدّاد عند إعجاب ناجح محليًا (+1 فقط عند أول إعجاب)
  Future<void> incrementLikesCount(String poemId) =>
      _bumpCount(poemId, 'likes_count');

  Future<void> decrementLikesCount(String poemId) =>
      _bumpCount(poemId, 'likes_count', delta: -1);

  Future<void> incrementCommentsCount(String poemId) =>
      _bumpCount(poemId, 'comments_count');

  Future<void> decrementCommentsCount(String poemId) =>
      _bumpCount(poemId, 'comments_count', delta: -1);

  Future<void> incrementSharesCount(String poemId) =>
      _bumpCount(poemId, 'shares_count');

  Future<void> incrementViewsCount(String poemId) =>
      _bumpCount(poemId, 'views_count');

  Future<void> _bumpCount(String poemId, String column, {int delta = 1}) async {
    final sign = delta >= 0 ? '+' : '-';
    await db.customUpdate(
      'UPDATE poems SET $column = MAX(0, $column $sign ${delta.abs()}) WHERE id = ?',
      variables: [Variable.withString(poemId)],
      updates: {db.poems},
    );
  }

  // ==================== أعلام المستخدم الحالي ====================

  Future<Map<String, (bool, bool)>> _flagsFor(
      List<String> poemIds, String? currentUserId) async {
    if (currentUserId == null || poemIds.isEmpty) return {};
    final liked = await (db.select(db.likes)
          ..where((l) =>
              l.userId.equals(currentUserId) & l.poemId.isIn(poemIds)))
        .get();
    final saved = await (db.select(db.savedPoems)
          ..where((s) =>
              s.userId.equals(currentUserId) & s.poemId.isIn(poemIds)))
        .get();
    final map = <String, (bool, bool)>{};
    for (final l in liked) {
      map[l.poemId] = (true, false);
    }
    for (final s in saved) {
      map[s.poemId] = (map[s.poemId]?.$1 ?? false, true);
    }
    return map;
  }

  Future<List<PoemModel>> _withFlags(
      List<PoemEntity> rows, String? currentUserId) async {
    if (rows.isEmpty) return [];
    final ids = rows.map((r) => r.id).toList();
    final flags = await _flagsFor(ids, currentUserId);
    final models = rows
        .map((r) => r.toModel(
              isLiked: flags[r.id]?.$1 ?? false,
              isSaved: flags[r.id]?.$2 ?? false,
            ))
        .toList();
    return _applyImages(models);
  }

  // ==================== صور القصيدة (استمرارية محلية) ====================
  //
  // لا يوجد عمود images في جدول poems المحلي بعد (إضافته تحتاج توليد
  // Drift عبر build_runner غير المتاح في بيئة التطوير). بدل فقدان الصور
  // عند إعادة التشغيل، تُخزَّن روابط الصور المرفوعة صفوفًا في poem_media
  // (media_type='image', upload_status='uploaded') وتُقرأ مدمجةً في كل
  // مسارات القراءة أعلاه. ترتيب createdAt المتزايد يحفظ ترتيب القائمة،
  // والخادم يبقى مصدر الروابطَ النهائي عبر ترحيل 0005.

  /// روابط الصور المرفوعة لكل قصيدة بالترتيب المحفوظ
  Future<Map<String, List<String>>> _imagesByPoem(
      Iterable<String> ids) async {
    final idList = ids.toList();
    if (idList.isEmpty) return {};
    final rows = await (db.select(db.poemMedia)
          ..where((m) =>
              m.poemId.isIn(idList) &
              m.mediaType.equals('image') &
              m.uploadStatus.equals('uploaded') &
              m.remoteUrl.isNotNull())
          ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
        .get();
    final map = <String, List<String>>{};
    for (final row in rows) {
      final url = row.remoteUrl;
      if (url == null || url.isEmpty) continue;
      final list = map[row.poemId] ??= <String>[];
      if (!list.contains(url)) list.add(url);
    }
    return map;
  }

  /// دمج روابط الصور المخزنة في poem_media داخل النماذج المقروءة
  Future<List<PoemModel>> _applyImages(List<PoemModel> models) async {
    if (models.isEmpty) return models;
    final byPoem = await _imagesByPoem(models.map((m) => m.id));
    return models.map((m) {
      final imgs = byPoem[m.id];
      if (imgs == null || imgs.isEmpty) return m;
      return m.copyWith(images: imgs);
    }).toList();
  }

  /// مطابقة صفوف الصور المرفوعة مع poem.images (داخل معاملة الكتابة):
  /// حذف صفوف أُزيلت من القائمة، إدراج الجديدة، وإعادة ختم ترتيب الباقية
  /// بترتيب القائمة. صفوف pending/failed لا تُمَسّ (رفع مؤجل جارٍ — عند
  /// اكتماله تظهر صورته تلقائيًا عبر _imagesByPoem).
  Future<void> _syncImageRows(PoemModel poem) async {
    final wanted = poem.images.where((u) => u.startsWith('http')).toList();
    final wantedSet = wanted.toSet();
    final existing = await (db.select(db.poemMedia)
          ..where((m) =>
              m.poemId.equals(poem.id) &
              m.mediaType.equals('image') &
              m.uploadStatus.equals('uploaded')))
        .get();
    final keptByUrl = <String, PoemMediaEntity>{};
    for (final row in existing) {
      final url = row.remoteUrl;
      if (url == null || !wantedSet.contains(url) || keptByUrl.containsKey(url)) {
        await (db.delete(db.poemMedia)..where((m) => m.id.equals(row.id))).go();
      } else {
        keptByUrl[url] = row;
      }
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final seen = <String>{};
    for (var i = 0; i < wanted.length; i++) {
      final url = wanted[i];
      if (!seen.add(url)) continue;
      final stamp = now + i;
      final row = keptByUrl[url];
      if (row != null) {
        if (row.createdAt != stamp) {
          await (db.update(db.poemMedia)..where((m) => m.id.equals(row.id)))
              .write(PoemMediaCompanion(
            createdAt: Value(stamp),
            updatedAt: Value(now),
          ));
        }
      } else {
        await db.into(db.poemMedia).insert(PoemMediaCompanion.insert(
              id: BaseLocalDataSource.newId(),
              poemId: poem.id,
              mediaType: 'image',
              remoteUrl: Value(url),
              uploadStatus: const Value('uploaded'),
              createdAt: stamp,
              updatedAt: now,
            ));
      }
    }
  }
}
