import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/database/database_constants.dart';
import 'package:qased/core/data/datasources/local/base_local_data_source.dart';
import 'package:qased/core/data/mappers/entity_mappers.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/services/media_storage_service.dart';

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

  /// تدفق الصفحة الرئيسية (الأحدث أولًا) — مع [poemType] يُقيَّد بنوع القصيدة
  Stream<List<PoemModel>> watchFeed(
      {int limit = 20, String? currentUserId, String? poemType}) {
    return (db.select(db.poems)
          ..where((p) {
            final base = p.isDeleted.equals(false);
            return poemType == null ? base : base & p.poemType.equals(poemType);
          })
          ..orderBy([(p) => OrderingTerm.desc(p.createdAt)])
          ..limit(limit))
        .watch()
        .asyncMap((rows) => _withFlags(rows, currentUserId));
  }

  /// خلاصة المفضلة — قصائدي المحفوظة (SavedPoems) بترتيب الحفظ. محلي بالكامل.
  Stream<List<PoemModel>> watchSavedFeed(
      {int limit = 20, String? currentUserId}) {
    if (currentUserId == null || currentUserId.isEmpty) {
      return Stream.value(const []);
    }
    return (db.select(db.poems).join([
      innerJoin(
        db.savedPoems,
        db.savedPoems.poemId.equalsExp(db.poems.id),
      ),
    ])
          ..where(db.savedPoems.userId.equals(currentUserId) &
              db.poems.isDeleted.equals(false))
          ..orderBy([OrderingTerm.desc(db.savedPoems.createdAt)])
          ..limit(limit))
        .watch()
        .asyncMap((rows) =>
            _withFlags(rows.map((r) => r.readTable(db.poems)).toList(), currentUserId));
  }

  /// خلاصة المتابَعين — قصائد الشعراء الذين يتابعهم [currentUserId].
  /// join داخلي على follows (زوج فريد ⇒ لا تكرار قصائد). محلي بالكامل —
  /// يعم offline ويقرأ لحظيًا مع أي تغيير في التفاعل.
  Stream<List<PoemModel>> watchFollowingFeed({int limit = 20, String? currentUserId}) {
    if (currentUserId == null || currentUserId.isEmpty) {
      return Stream.value(const []);
    }
    return (db.select(db.poems).join([
      innerJoin(
        db.follows,
        db.follows.followingId.equalsExp(db.poems.poetId),
      ),
    ])
          ..where(db.follows.followerId.equals(currentUserId) &
              db.poems.isDeleted.equals(false))
          ..orderBy([OrderingTerm.desc(db.poems.createdAt)])
          ..limit(limit))
        .watch()
        .asyncMap((rows) =>
            _withFlags(rows.map((r) => r.readTable(db.poems)).toList(), currentUserId));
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

  /// القصائد المحفوظة للمستخدم الحالي — محلي بالكامل (دون إنترنت).
  Future<List<PoemModel>> getSavedPoems(String userId,
      {int limit = 50, String? currentUserId}) async {
    final saved = await (db.select(db.savedPoems)
          ..where((s) => s.userId.equals(userId))
          ..orderBy([(s) => OrderingTerm.desc(s.createdAt)])
          ..limit(limit))
        .get();
    if (saved.isEmpty) return [];
    return _poemsByIds(saved.map((s) => s.poemId).toList(), currentUserId);
  }

  /// القصائد المُعجب بها للمستخدم الحالي — محلي بالكامل (دون إنترنت).
  Future<List<PoemModel>> getLikedPoems(String userId,
      {int limit = 50, String? currentUserId}) async {
    final liked = await (db.select(db.likes)
          ..where((l) => l.userId.equals(userId))
          ..orderBy([(l) => OrderingTerm.desc(l.createdAt)])
          ..limit(limit))
        .get();
    if (liked.isEmpty) return [];
    return _poemsByIds(liked.map((l) => l.poemId).toList(), currentUserId);
  }

  /// جلب قصائد بالمعرفات بترتيب القائمة المعطاة مع إخفاء المحذوف منطقيًا.
  Future<List<PoemModel>> _poemsByIds(
      List<String> ids, String? currentUserId) async {
    if (ids.isEmpty) return [];
    final rows = await (db.select(db.poems)
          ..where((p) => p.id.isIn(ids) & p.isDeleted.equals(false)))
        .get();
    final byId = {for (final r in rows) r.id: r};
    final ordered =
        ids.map((id) => byId[id]).whereType<PoemEntity>().toList();
    return _withFlags(ordered, currentUserId);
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

  /// مراجع صور كل قصيدة بالترتيب المحفوظ: رابط سحابي مرفوع أولاً،
  /// وإلا المسار المحلي الدائم إن وُجد الملف فعلياً (عرض دون اتصال) —
  /// صف بملف مفقود لا يُدرج أبداً فيُستبعد من العرض بصمت آمن.
  Future<Map<String, List<String>>> _imagesByPoem(
      Iterable<String> ids) async {
    final idList = ids.toList();
    if (idList.isEmpty) return {};
    final rows = await (db.select(db.poemMedia)
          ..where((m) =>
              m.poemId.isIn(idList) &
              m.mediaType.equals('image') &
              ((m.uploadStatus.equals('uploaded') &
                      m.remoteUrl.isNotNull()) |
                  m.localPath.isNotNull()))
          ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
        .get();
    final map = <String, List<String>>{};
    for (final row in rows) {
      String? ref;
      final local = row.localPath;
      if (local != null &&
          local.isNotEmpty &&
          await MediaStorageService.localRefExists(local)) {
        ref = MediaStorageService.stripFileScheme(local);
      } else {
        final remote = row.remoteUrl;
        if (remote != null && remote.isNotEmpty) {
          ref = remote;
        }
      }
      if (ref == null) continue;
      final list = map[row.poemId] ??= <String>[];
      if (!list.contains(ref)) list.add(ref);
    }
    return map;
  }

  /// دمج وسائط القراءة كلها داخل النماذج: صور + فيديو/صوت محلي + حداثة
  /// بيانات الشاعر (صورة/اسم) من صف المستخدم المحلي.
  Future<List<PoemModel>> _applyImages(List<PoemModel> models) async {
    if (models.isEmpty) return models;
    final byPoem = await _imagesByPoem(models.map((m) => m.id));
    var merged = models.map((m) {
      final imgs = byPoem[m.id];
      if (imgs == null || imgs.isEmpty) return m;
      return m.copyWith(images: imgs);
    }).toList();
    merged = await _applyLocalSingletons(merged);
    merged = await _applyPoetFreshness(merged);
    merged = await _applyVideoThumbnails(merged);
    merged = await _applyVideoMediaMeta(merged);
    return merged;
  }

  /// قراءة أبعاد الفيديو المدمجة وقت النشر — runtime-only (لا تُسلسل).
  /// فشل القراءة يُبقي النموذج كما هو (الواجهة تقع على نسبة المشغّل
  /// أو 16/9) — لا يسقط القراءة.
  Future<List<PoemModel>> _applyVideoMediaMeta(
      List<PoemModel> models) async {
    final ids = <String>{
      for (final m in models)
        if (m.videoUrl != null && m.videoUrl!.isNotEmpty) m.id,
    }.toList();
    if (ids.isEmpty) return models;
    try {
      final placeholders = List.filled(ids.length, '?').join(',');
      final rows = await db.customSelect(
        'SELECT poem_id, aspect_ratio FROM poem_media_meta '
        'WHERE poem_id IN ($placeholders) AND aspect_ratio IS NOT NULL '
        'AND aspect_ratio > 0',
        variables: [for (final id in ids) Variable.withString(id)],
      ).get();
      if (rows.isEmpty) return models;
      final best = <String, double>{};
      for (final row in rows) {
        final ratio = row.read<double?>('aspect_ratio');
        final id = row.read<String>('poem_id');
        if (ratio != null && ratio.isFinite && ratio > 0) {
          best[id] = ratio;
        }
      }
      if (best.isEmpty) return models;
      return models
          .map((m) => best.containsKey(m.id)
              ? m.copyWith(videoAspectRatio: best[m.id])
              : m)
          .toList();
    } catch (e) {
      return models; // الجدول قد لا يكون أُنشئ بعد أول فتح — لا شيء حرج
    }
  }

  /// كتابة/تحديث أبعاد فيديو قصيدة — يمحو الصف القديم ويستبدله
  /// (أحدث حفظ يفوز؛ يُعاد فقط للفيديو المُعاد ضبطه).
  Future<void> attachVideoMediaMeta({
    required String poemId,
    int? width,
    int? height,
    double? aspectRatio,
    int? durationMs,
    int? fileSizeBytes,
  }) async {
    if (aspectRatio == null || !aspectRatio.isFinite || aspectRatio <= 0) {
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    try {
      await db.customStatement(
        'INSERT OR REPLACE INTO poem_media_meta '
        '(poem_id, width, height, aspect_ratio, duration_ms, file_size, updated_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        [
          poemId,
          width,
          height,
          aspectRatio,
          durationMs,
          fileSizeBytes,
          now,
        ],
      );
    } catch (e) {
      // الفشل لا يُسقط النشر — الأبعاد تحسين عرض فقط
    }
  }

  /// فيديو/صوت عند غياب الرابط السحابي في صف القصيدة: يُستكمل من صفوف
  /// poem_media (رابط مرفوع مؤجل أولاً، وإلا ملف محلي موجود) فيعمل
  /// المشغّل دون اتصال. المسارات المحلية في النموذج للعرض فقط — حواجز
  /// http-only في المحولات تمنع وصولها للسحابة أو عمود روابط القصيدة.
  Future<List<PoemModel>> _applyLocalSingletons(
      List<PoemModel> models) async {
    // نفحص كل القصائد الظاهرة: لو وُجد ملف محلي دائم يستخدمه المشغل
    // (أسرع + يعمل دون إنترنت) — للمنشورات الأخرى الغائبة محليًا يبقى
    // الرابط السحابي. لا يمس سلوك المزامنة (الروابط هي ما يُدفع فقط).
    final ids = <String>{for (final m in models) m.id}.toList();
    if (ids.isEmpty) return models;
    final rows = await (db.select(db.poemMedia)
          ..where((m) =>
              m.poemId.isIn(ids) &
              m.mediaType.isIn(['video', 'audio', 'music']))
          ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
        .get();
    final best = <String, Map<String, String>>{};
    for (final row in rows) {
      final kind = row.mediaType == 'video' ? 'video' : 'audio';
      String? ref;
      // محلي أولًا: نفس البايتات، أسرع، ويعمل دون إنترنت. آخر صف
      // (الأحدث createdAt) يفوز — استبدال الفيديو يحذف الصفوف القديمة.
      final local = row.localPath;
      if (local != null &&
          local.isNotEmpty &&
          await MediaStorageService.localRefExists(local)) {
        ref = MediaStorageService.stripFileScheme(local);
      } else {
        final remote = row.remoteUrl;
        if (remote != null && remote.startsWith('http')) {
          ref = remote;
        }
      }
      if (ref == null) continue;
      final per = best[row.poemId] ??= <String, String>{};
      final existing = per[kind];
      if (existing == null) {
        per[kind] = ref;
      } else if (!ref.startsWith('http')) {
        per[kind] = ref; // محلي يفوز على بعيد دائمًا
      } else if (existing.startsWith('http')) {
        per[kind] = ref; // الأحدث زمنيًا يفوز (الصفوف مرتبة تصاعديًا)
      }
    }
    if (best.isEmpty) return models;
    return models.map((m) {
      final per = best[m.id];
      if (per == null) return m;
      // عند توفر مرجع محلي/سحابي من poem_media: استخدمه (الأحدث يفوز)
      // بدل قيمة النموذج القادمة من الصف لو كان أقدم منها.
      return m.copyWith(
        videoUrl: per['video'] ?? m.videoUrl,
        audioUrl: per['audio'] ?? m.audioUrl,
      );
    }).toList();
  }

  /// مصغرة الفيديو لكل قصيدة: تُقرأ من صفوف poem_media(thumbnail) —
  /// الرابط السحابي المرفوع أولاً وإلا المسار المحلي الدائم إن وُجد الملف
  /// فعلياً (عرض دون اتصال)، وكاحتياط مسار مصغرة صف الفيديو نفسه
  /// ([PoemMediaEntity.thumbnailPath]). تُرجَّح الأحدث (attachThumbnailRow
  /// يضيف صفًا جديدًا في كل رفع للغلاف). القيمة runtime-only: تُملأ هنا
  /// ولا تُسلسل ولا تُدفع للخادم.
  Future<List<PoemModel>> _applyVideoThumbnails(
      List<PoemModel> models) async {
    final ids = <String>{
      for (final m in models)
        if (m.videoUrl != null && m.videoUrl!.isNotEmpty) m.id,
    }.toList();
    if (ids.isEmpty) return models;
    final rows = await (db.select(db.poemMedia)
          ..where((m) =>
              m.poemId.isIn(ids) &
              (m.mediaType.equals('thumbnail') |
                  (m.mediaType.equals('video') & m.thumbnailPath.isNotNull())))
          ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
        .get();
    final best = <String, String>{};
    for (final row in rows) {
      String? ref;
      if (row.mediaType == 'video') {
        final local = row.thumbnailPath;
        if (local != null &&
            local.isNotEmpty &&
            await MediaStorageService.localRefExists(local)) {
          ref = MediaStorageService.stripFileScheme(local);
        }
        // رابط مرفوع لصف الفيديو نفسه إن وُجد لاحقًا (نوع thumbnail له صف مستقل)
      } else {
        // محلي أولًا (أسرع + دون إنترنت)؛ غياب الملف → الرابط السحابي.
        if (row.localPath != null &&
            row.localPath!.isNotEmpty &&
            await MediaStorageService.localRefExists(row.localPath)) {
          ref = MediaStorageService.stripFileScheme(row.localPath!);
        } else {
          final remote = row.remoteUrl;
          if (remote != null && remote.startsWith('http')) {
            ref = remote;
          }
        }
      }
      // الصفوف مرتبة تصاعديًا زمنيًا — محلي يفوز على سحابي، والأحدث يفوز.
      if (ref == null) continue;
      final existing = best[row.poemId];
      if (existing == null) {
        best[row.poemId] = ref;
      } else if (!ref.startsWith('http')) {
        best[row.poemId] = ref;
      } else if (existing.startsWith('http')) {
        best[row.poemId] = ref;
      }
    }
    return models.map((m) {
      final t = best[m.id];
      return t == null ? m : m.copyWith(videoThumbnail: t);
    }).toList();
  }

  /// حداثة الشاعر: `poetImage/poetName` في صف القصيدة denormalized وقد
  /// تقادما بعد تعديل الملف الشخصي — يُستكملان من صف المستخدم المحلي
  /// (profileImage ثم avatar) في كل قراءة دون لمس صف القصيدة.
  Future<List<PoemModel>> _applyPoetFreshness(
      List<PoemModel> models) async {
    final poetIds = models.map((m) => m.poetId).toSet().toList();
    if (poetIds.isEmpty) return models;
    final users =
        await (db.select(db.users)..where((u) => u.id.isIn(poetIds))).get();
    if (users.isEmpty) return models;
    final byId = {for (final u in users) u.id: u};
    return models.map((m) {
      final u = byId[m.poetId];
      if (u == null) return m;
      final img = (u.profileImage != null && u.profileImage!.trim().isNotEmpty)
          ? u.profileImage!.trim()
          : u.avatar.trim();
      return m.copyWith(
        poetImage: img.isNotEmpty ? img : m.poetImage,
        poetName: u.name.trim().isNotEmpty ? u.name : m.poetName,
      );
    }).toList();
  }

  /// إسقاط صفوف وسائط مفردة (فيديو/صوت/موسيقى/غلاف) لقصيدة — لمسار
  /// «إزالة الوسيط» في شاشة التعديل وحذف القصيدة: يحذف الصفوف ويُزيل
  /// ملفاتها الدائمة داخل qased_media (نسختنا فقط).
  Future<void> clearUploadedMedia(
    String poemId, {
    List<String> types = const ['video', 'audio', 'music', 'thumbnail'],
  }) async {
    final rows = await (db.select(db.poemMedia)
          ..where((m) =>
              m.poemId.equals(poemId) & m.mediaType.isIn(types)))
        .get();
    for (final row in rows) {
      await MediaStorageService.deleteDurableIfOurs(row.localPath);
      await MediaStorageService.deleteDurableIfOurs(row.thumbnailPath);
    }
    await (db.delete(db.poemMedia)
          ..where((m) =>
              m.poemId.equals(poemId) & m.mediaType.isIn(types)))
        .go();
  }

  /// تسجيل غلاف/مصغرة **مرفوع** لقصيدة — يربط المصغرة بالقصيدة ويستبدل
  /// أي أغلفة قديمة لها بالكامل: صفوف `thumbnail` القديمة لهذه القصيدة
  /// تُحذف (ولا مسارات قديمة في العرض)، وملفاتها المقيمة داخل
  /// qased_media تُزال (نسخنا نحن — لا ملفات المستخدم). النتيجة: غلاف
  /// واحد فعّال لكل قصيدة — الأحدث دائمًا.
  Future<void> attachThumbnailRow({
    required String poemId,
    required String localPath,
    required String remoteUrl,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.transaction(() async {
      final stale = await (db.select(db.poemMedia)
            ..where((m) =>
                m.poemId.equals(poemId) &
                m.mediaType.equals('thumbnail')))
          .get();
      for (final row in stale) {
        final p = row.localPath;
        if (p != null &&
            p.contains('qased_media') &&
            p != localPath) {
          // فيديو/غلاف قديم لم يعد مستخدمًا — احذف نسخة التخزين المحلية
          try {
            final f = File(p);
            if (await f.exists()) await f.delete();
          } catch (_) {}
        }
      }
      await (db.delete(db.poemMedia)
            ..where((m) =>
                m.poemId.equals(poemId) &
                m.mediaType.equals('thumbnail')))
          .go();
      await db.into(db.poemMedia).insert(PoemMediaCompanion.insert(
            id: BaseLocalDataSource.newId(),
            poemId: poemId,
            localPath: Value(localPath),
            remoteUrl: Value(remoteUrl),
            mediaType: 'thumbnail',
            uploadStatus: const Value('uploaded'),
            createdAt: now,
            updatedAt: now,
          ));
    });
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
        // لا يكفي حذف الصف — إن كانت له نسخة دائمة داخل qased_media فهي
        // نسختنا؛ احذفها حتى لا تتراكم وسائط يتيمة على القرص.
        await MediaStorageService.deleteDurableIfOurs(row.localPath);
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
