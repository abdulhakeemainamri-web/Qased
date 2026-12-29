import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/database/database_constants.dart';
import 'package:qased/core/data/datasources/local/base_local_data_source.dart';
import 'package:qased/core/data/mappers/entity_mappers.dart';
import 'package:qased/core/services/connectivity_service.dart';
import 'package:qased/core/services/app_logger.dart';

/// يرفع ملفًا محليًا ويعيد الرابط السحابي — [poemId] لاشتقاق مسار ثابت
/// خاص بالقصيدة (`media/{type}/{poemId}/...`) فيجعل إعادة المحاولة
/// استبدالاً للكائن نفسه لا نسخة مكررة.
typedef MediaUploader = Future<String> Function(
    String localPath, String mediaType, String poemId);

/// مدير رفع الوسائط (Phase 5):
///
/// - مسارات الملفات تُخزَّن في SQLite (poem_media) — لا ثنائيات في القاعدة
/// - حالات: pending → uploading → uploaded | failed (مع إعادة محاولة)
/// - رفع تلقائي عند توفر الاتصال — القصيدة تُنشر بلا رابط ثم يُحدَّث صفها
///   ويُرفع تحديثها عبر طابور المزامنة (payload محدث لا قديم)
/// - المُرفِع قابل للحقن (Supabase Storage افتراضيًا، وهمي في الاختبارات)
class MediaUploadManager {
  MediaUploadManager({
    required this.db,
    required this.connectivity,
    required this.uploader,
    this.maxRetries = 3,
  });

  final AppDatabase db;
  final ConnectivityService connectivity;
  final MediaUploader uploader;

  /// أقصى محاولات رفع لملف واحد
  final int maxRetries;

  bool _draining = false;
  Timer? _autoTimer;
  StreamSubscription<bool>? _connectivitySub;
  bool get isDraining => _draining;
  bool get isAutoSyncing => _autoTimer != null;

  /// رفع تلقائي: دوري + عند عودة الاتصال
  void startAutoSync({Duration interval = const Duration(seconds: 90)}) {
    if (_autoTimer != null) return;
    _autoTimer = Timer.periodic(interval, (_) {
      if (connectivity.isOnline) {
        drain().catchError((e) {
          AppLogger.info('⚠️ Auto media drain error: $e');
          return 0;
        });
      }
    });
    _connectivitySub = connectivity.startListening((isOnline) {
      if (isOnline) {
        drain();
      }
    });
  }

  void stopAutoSync() {
    _autoTimer?.cancel();
    _autoTimer = null;
    _connectivitySub?.cancel();
    _connectivitySub = null;
  }

  /// تسجيل رفع مؤجل — صف واحد لكل (قصيدة، نوع، مسار محلي) بانتظار الرفع.
  /// (المسار في مفتاح الإلغاء حتى لا تبتلع صورٌ متعددةٌ لنفس القصيدة بعضها.)
  ///
  /// يُحسب SHA-256 للملف عند التسجيل ([contentHash]) ويُمنع رفع ملف
  /// متطابق المحتوى لنفس القصيدة مرتين (idempotent فعلي) — وهذا يتطلب
  /// حزمة `crypto` (موجودة أصلًا في القفل كتِبعية متعدية؛ أصبحت مباشرة).
  /// [thumbnailPath] مسار نسخة مصغرة دائمة (فيديو) — تُخزَّن على صف الفيديو
  /// لتُعاد استخدامها لاحقًا (ملصق offline / ترحيل مستقبلي لعمود poster).
  Future<void> enqueue({
    required String poemId,
    required String localPath,
    required String mediaType,
    int? fileSize,
    int? duration,
    String? thumbnailPath,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    String? contentHash;
    try {
      contentHash = await _sha256File(localPath);
    } catch (e) {
      AppLogger.info('⚠️ contentHash failed for $localPath: $e');
    }
    if (contentHash != null) {
      final dupe = await (db.select(db.poemMedia)
            ..where((m) =>
                m.poemId.equals(poemId) &
                m.contentHash.equals(contentHash!) &
                m.uploadStatus.equals('uploaded')))
          .getSingleOrNull();
      if (dupe != null) {
        AppLogger.info(
            '⏭️ Same file already uploaded for poem $poemId — skipping enqueue');
        return;
      }
    }
    await db.transaction(() async {
      if (mediaType == 'image') {
        // الصور تتراكم عمدًا (قصيدة بصور متعددة) — تُستبدل صفوفها
        // المعلّقة لنفس الملف فقط (إعادة enqueue لنفس الملف = صف واحد).
        await (db.delete(db.poemMedia)
              ..where((m) =>
                  m.poemId.equals(poemId) &
                  m.mediaType.equals(mediaType) &
                  m.localPath.equals(localPath) &
                  m.uploadStatus.isIn(['pending', 'uploading', 'failed'])))
            .go();
      } else {
        // الوسائط المفردة (video / audio / music) — القصيدة تملك واحدًا
        // كحد أقصى من النوع: أي enqueue جديد يستبدل كل رفع معلّق سابق لهذا
        // (القصيدة، النوع) مهما كان المسلك، حتى لا يرفع القديم والجديد معًا.
        // (المكتمل 'uploaded' لا يُمسّ — يحتاجه القصيدة/التحديث حتى يصل الجديد.)
        await (db.delete(db.poemMedia)
              ..where((m) =>
                  m.poemId.equals(poemId) &
                  m.mediaType.equals(mediaType) &
                  m.uploadStatus.isIn(['pending', 'uploading', 'failed'])))
            .go();
      }
      await db.into(db.poemMedia).insert(PoemMediaCompanion.insert(
            id: BaseLocalDataSource.newId(),
            poemId: poemId,
            localPath: Value(localPath),
            mediaType: mediaType,
            fileSize: Value(fileSize),
            duration: Value(duration),
            contentHash: Value(contentHash),
            thumbnailPath: Value(thumbnailPath),
            createdAt: now,
            updatedAt: now,
          ));
    });
    AppLogger.info('📎 Media queued for upload: $localPath ($mediaType)');
  }

  /// تسجيل رفع **مكتمل** يُجرى خارج الطابور (مسار النشر المتزامن في
  /// الشاشات): يحوّل وسائط القصيدة المحلية إلى حالة «تم الرفع» باسم
  /// الرابط الذي عاد من التخزين — فتعمل الاستمرارية المحلية (عرض بلا
  /// اتصال، استرجاع الرابط، لوحة الاستكمال) على المنشورات المُنشأة الآن
  /// كما هي الآن بالضبط في المنشورات المرفوعة عبر الطابور.
  ///
  /// الدلالات:
  /// - فيديو/صوت/موسيقى/thumbnail (مفردة): يحذف كل الصفوف القديمة لنفس
  ///   (القصيدة، النوع) — أي مرجع غلاف/فيديو قديم يسقط نهائيًا، ويضيف
  ///   صفًا uploaded واحدًا.
  /// - صور (متراكمة): يحذف نسخة نفس المسار localPath (لو أُدرجت مرتين)
  ///   ويُبقي صور القصيدة الأخرى كما هي.
  /// - لصفوف singleton المحذوفة: يحذف ملفها المحلي إن كان داخل qased_media
  ///   (نسختنا نحن) — لا يمس ملفات المستخدم الأصلية.
  Future<void> recordUploaded({
    required String poemId,
    required String mediaType,
    required String localPath,
    required String remoteUrl,
    String? thumbnailPath,
    int? fileSize,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.transaction(() async {
      if (mediaType == 'image') {
        await (db.delete(db.poemMedia)
              ..where((m) =>
                  m.poemId.equals(poemId) &
                  m.mediaType.equals('image') &
                  m.localPath.equals(localPath)))
            .go();
      } else {
        final stale = await (db.select(db.poemMedia)
              ..where((m) =>
                  m.poemId.equals(poemId) & m.mediaType.equals(mediaType)))
            .get();
        for (final row in stale) {
          final p = row.localPath;
          if (p != null &&
              p.contains('qased_media') &&
              p != localPath) {
            try {
              final f = File(p);
              if (await f.exists()) await f.delete();
            } catch (_) {}
          }
          // نسخة الغلاف الموصوفة بصف الفيديو نفسها — تُزال مع استبداله
          final tp = row.thumbnailPath;
          if (tp != null && tp.contains('qased_media') && tp != localPath) {
            try {
              final f = File(tp);
              if (await f.exists()) await f.delete();
            } catch (_) {}
          }
        }
        await (db.delete(db.poemMedia)
              ..where((m) =>
                  m.poemId.equals(poemId) & m.mediaType.equals(mediaType)))
            .go();
      }
      await db.into(db.poemMedia).insert(PoemMediaCompanion.insert(
            id: BaseLocalDataSource.newId(),
            poemId: poemId,
            localPath: Value(localPath),
            remoteUrl: Value(remoteUrl),
            mediaType: mediaType,
            fileSize: Value(fileSize),
            thumbnailPath: Value(thumbnailPath),
            uploadStatus: const Value('uploaded'),
            createdAt: now,
            updatedAt: now,
          ));
    });
    AppLogger.info('✅ Media recorded uploaded: $mediaType → $remoteUrl');
  }

  /// ملخص الطابور حسب الحالة (للوحة «استكمال الرفع» في الملف الشخصي).
  Future<Map<String, int>> queueSummary() async {
    final rows = await (db.select(db.poemMedia)
          ..where((m) =>
              m.uploadStatus.isIn(['pending', 'uploading', 'failed'])))
        .get();
    final counts = <String, int>{};
    for (final row in rows) {
      counts[row.uploadStatus] = (counts[row.uploadStatus] ?? 0) + 1;
    }
    return counts;
  }

  /// معالجة قائمة الانتظار — تعيد عدد الملفات التي بلغت حالة نهائية
  Future<int> drain() async {
    if (_draining || !connectivity.isOnline) return 0;
    _draining = true;
    var processed = 0;
    try {
      // استرداد: صفوف عالقة بحالة uploading من إغلاق سابق للتطبيق تعود
      // إلى pending (أو failed عند استنفاد المحاولات) بدل تعليقها للأبد.
      final staleBefore =
          DateTime.now().millisecondsSinceEpoch - const Duration(minutes: 5).inMilliseconds;
      final stale = await (db.select(db.poemMedia)
            ..where((m) =>
                m.uploadStatus.equals('uploading') &
                m.updatedAt.isSmallerThanValue(staleBefore)))
          .get();
      for (final row in stale) {
        await _markFailed(row.id, 'استرداد رفع معلّق (انقطاع/إغلاق سابق)');
      }
      final rows = await (db.select(db.poemMedia)
            ..where((m) =>
                m.uploadStatus.isIn(['pending', 'failed']) &
                m.localPath.isNotNull())
            ..orderBy([(m) => OrderingTerm.asc(m.createdAt)])
            ..limit(20))
          .get();

      for (final row in rows) {
        if (!connectivity.isOnline) break;
        if (row.retryCount >= maxRetries) continue; // ميت — إعادة يدوية

        // حجز الصف (idempotent — يمنع رفعًا مزدوجًا عند تداخل drain)
        final now = DateTime.now().millisecondsSinceEpoch;
        final claimed = await (db.update(db.poemMedia)
              ..where((m) =>
                  m.id.equals(row.id) &
                  m.uploadStatus.isIn(['pending', 'failed'])))
            .write(PoemMediaCompanion(
          uploadStatus: const Value('uploading'),
          updatedAt: Value(now),
        ));
        if (claimed == 0) continue;

        try {
          final localPath = row.localPath!;
          if (!await File(localPath).exists()) {
            await _markFailed(row.id, 'الملف غير موجود: $localPath');
            processed++;
            continue;
          }

          final url = await uploader(localPath, row.mediaType, row.poemId);
          // فيديو مؤجل الرفع معه غلاف دائم: ارفع الغلاف أيضاً — وإلا
          // سيبقى الفيديو الجديد على الخادم بغلاف الفيديو القديم (أو بلا
          // غلاف). الغلاف المستقل يفشل بمعزل ويُعاد لاحقاً دون فقدان.
          var coverFailed = false;
          if (row.mediaType == 'video' && row.thumbnailPath != null) {
            coverFailed =
                !await _uploadDeferredCover(row.poemId, row.thumbnailPath!);
          }
          final doneAt = DateTime.now().millisecondsSinceEpoch;
          await (db.update(db.poemMedia)..where((m) => m.id.equals(row.id)))
              .write(PoemMediaCompanion(
            remoteUrl: Value(url),
            uploadStatus: const Value('uploaded'),
            updatedAt: Value(doneAt),
          ));
          await _attachUrlToPoem(row.poemId, row.mediaType, url,
              clearVideoThumbnail: coverFailed);
          processed++;
        } catch (e) {
          await _markFailed(row.id, '$e');
          processed++;
        }
      }
    } finally {
      _draining = false;
    }
    return processed;
  }

  /// إسقاط صفوف الغلاف المرفوع القديمة لقصيدة (+ملفاتها داخل qased_media)
  Future<void> _retireUploadedCovers(String poemId, {String? exceptPath}) async {
    final staleThumbs = await (db.select(db.poemMedia)
          ..where((m) =>
              m.poemId.equals(poemId) &
              m.mediaType.equals('thumbnail') &
              m.uploadStatus.equals('uploaded')))
        .get();
    for (final row in staleThumbs) {
      final lp = row.localPath;
      if (lp != null &&
          lp.contains('qased_media') &&
          lp != exceptPath) {
        try {
          final f = File(lp);
          if (await f.exists()) await f.delete();
        } catch (_) {}
      }
    }
    await (db.delete(db.poemMedia)
          ..where((m) =>
              m.poemId.equals(poemId) &
              m.mediaType.equals('thumbnail') &
              m.uploadStatus.equals('uploaded')))
        .go();
  }

  /// رفع الغلاف الدائم الملحق بصف فيديو مؤجل — يعيد true عند النجاح.
  /// الفشل لا يُفشّل الفيديو: يُسجَّل الغلاف كصف pending مستقل ليلتقطه
  /// drain اللاحق، وتُسقط صفوف الغلاف المرفوع القديمة حتى لا تبقى مع
  /// الفيديو الجديد (الاستبدال لا يترك مراجع قديمة).
  Future<bool> _uploadDeferredCover(String poemId, String thumbnailPath) async {
    final thumbFile = File(thumbnailPath);
    if (!await thumbFile.exists()) {
      AppLogger.info('⚠️ Deferred cover missing on disk: $thumbnailPath');
      // لا يوجد غلاف جديد ولا يبقى غلاف الفيديو السابق مع فيديو جديد
      await _retireUploadedCovers(poemId);
      return false;
    }
    try {
      final url = await uploader(thumbnailPath, 'thumbnail', poemId);
      await recordUploaded(
        poemId: poemId,
        mediaType: 'thumbnail',
        localPath: thumbnailPath,
        remoteUrl: url,
      );
      // يدفع payload مزامنة ينقل رابط الغلاف الجديد إلى عمود الفيديو
      await _attachUrlToPoem(poemId, 'thumbnail', url);
      AppLogger.info('✅ Deferred cover uploaded: $url');
      return true;
    } catch (e) {
      AppLogger.info('❌ Deferred cover upload failed: $e');
      // الغلاف له صف مستقل — drain يلتقطه لاحقاً (لا يضيع)
      await enqueue(
        poemId: poemId,
        localPath: thumbnailPath,
        mediaType: 'thumbnail',
      );
      // وأسقط صفوف الغلاف المرفوع القديمة لهذه القصيدة: كانت لغلاف
      // الفيديو **المستبدَل** نفسه؛ إبقاؤها يجعل payload المزامنة يحمل
      // الغلاف القديم بجانب الفيديو الجديد. الفيديو ذاته يحمل مساره
      // (thumbnailPath) ويُستخدم غلافًا مؤقتًا محليًا حتى يصل الجديد.
      await _retireUploadedCovers(poemId, exceptPath: thumbnailPath);
      return false;
    }
  }

  Future<void> _markFailed(String id, String error) async {
    final row = await (db.select(db.poemMedia)..where((m) => m.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final nextRetry = row.retryCount + 1;
    await (db.update(db.poemMedia)..where((m) => m.id.equals(id))).write(
      PoemMediaCompanion(
        // تنتهي بـ failed عند نفاد المحاولات، وإلا تعود pending للدفعة القادمة
        uploadStatus: Value(nextRetry >= maxRetries ? 'failed' : 'pending'),
        retryCount: Value(nextRetry),
        updatedAt: Value(now),
      ),
    );
    AppLogger.info('❌ Media upload failed (attempt $nextRetry): $error');
  }

  /// إرفاق الرابط بالقصيدة محليًا + طلب رفع تحديثها للسحابة
  ///
  /// [clearVideoThumbnail]: امسح عمود غلاف الفيديو على الخادم صراحةً —
  /// تُستعمل عند فشل رفع غلاف الفيديو الجديد، حتى لا يبقى غلاف الفيديو
  /// السابق معروضًا مع فيديو جديد (لا مراجع قديمة بعد الاستبدال).
  Future<void> _attachUrlToPoem(
      String poemId, String mediaType, String url,
      {bool clearVideoThumbnail = false}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    String? thumbnailUrl;
    if (mediaType == 'image' || mediaType == 'thumbnail') {
      // الصورة/المصغرة تُقرأ محلياً من صف poem_media نفسه (حدّث drain
      // رابطَه وحالتَه قبل هذا النداء) — نلمس صف القصيدة فقط لتنبعث
      // التدفقات من جديد، ويلتقط payload المزامنة أدناه الصورَ كلها
      // والمصغرة (فيديو) إن وُجدت.
      if (mediaType == 'thumbnail') thumbnailUrl = url;
      await db.customUpdate(
        'UPDATE poems SET updated_at = ?, sync_status = ? WHERE id = ?',
        variables: [
          Variable.withInt(now),
          Variable.withString('pending'),
          Variable.withString(poemId),
        ],
        updates: {db.poems},
      );
    } else {
      final column = switch (mediaType) {
        'video' => 'video_url',
        'audio' || 'music' => 'audio_url',
        _ => null,
      };
      if (column == null) return;

      await db.customUpdate(
        'UPDATE poems SET $column = ?, updated_at = ?, sync_status = ? WHERE id = ?',
        variables: [
          Variable.withString(url),
          Variable.withInt(now),
          Variable.withString('pending'),
          Variable.withString(poemId),
        ],
        updates: {db.poems},
      );
    }

    // تحديث للسحابة بحالة القصيدة الحالية (payload محدث لا قديم)، مع
    // دمج روابط الصور من poem_media — كيان poems لا يحمل عمود صور،
    // وبدون هذا الدمج كان payload تحديث وسائط مؤجل يمسح صورَ الخادم.
    final poem = await (db.select(db.poems)..where((p) => p.id.equals(poemId)))
        .getSingleOrNull();
    if (poem == null) return;
    final imageRows = await (db.select(db.poemMedia)
          ..where((m) =>
              m.poemId.equals(poemId) &
              m.mediaType.equals('image') &
              m.uploadStatus.equals('uploaded') &
              m.remoteUrl.isNotNull())
          ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
        .get();
    final imageUrls = <String>[];
    for (final row in imageRows) {
      final u = row.remoteUrl;
      if (u != null && u.isNotEmpty && !imageUrls.contains(u)) {
        imageUrls.add(u);
      }
    }
    // فيديو/صوت/صورة لا يحملون غلافًا بذاتهم — استرجع آخر غلاف
    // مرفوع فعليًا لهذه القصيدة (إن وجد) لينتقل في نفس الـ payload،
    // فلا يمسح تحديث مؤجلٌ غلافَ الفيديو القائم على الخادم.
    if (thumbnailUrl == null) {
      try {
        final thumbRows = await (db.select(db.poemMedia)
              ..where((m) =>
                  m.poemId.equals(poemId) &
                  m.mediaType.equals('thumbnail') &
                  m.uploadStatus.equals('uploaded') &
                  m.remoteUrl.isNotNull())
              ..orderBy([(m) => OrderingTerm.asc(m.createdAt)]))
            .get();
        if (thumbRows.isNotEmpty) {
          thumbnailUrl = thumbRows.last.remoteUrl;
        }
      } catch (_) {
        // الجدول غير متاح — نتابع بدون غلاف
      }
    }
    var model = poem.toModel().copyWith(
      images: imageUrls,
      videoThumbnail: thumbnailUrl,
      videoThumbnailCleared: clearVideoThumbnail,
    );
    // أبعاد الفيديو محفوظة محليًا في poem_media_meta فقط — تُحقن هنا حتى
    // تسافر للسحابة مع أول مزامنة إرفاق وسائط (لا يسافر جدول drift عبر JSON).
    try {
      final meta = await db.customSelect(
        'SELECT width, height, aspect_ratio, duration_ms '
        'FROM poem_media_meta WHERE poem_id = ? LIMIT 1',
        variables: [Variable.withString(poemId)],
      ).getSingleOrNull();
      if (meta != null) {
        model = model.copyWith(
          videoWidth: meta.read<int?>('width'),
          videoHeight: meta.read<int?>('height'),
          videoAspectRatio: meta.read<double?>('aspect_ratio'),
          videoDurationMs: meta.read<int?>('duration_ms'),
        );
      }
    } catch (_) {
      // الجدول قد لا يكون موجودًا بعد أول فتح — التزامن يتابع بلا أبعاد
    }
    // تحديث للسحابة بحالة القصيدة الحالية (payload محدث لا قديم)، مع
    // دمج روابط الصور من poem_media — كيان poems لا يحمل عمود صور،
    // وبدون هذا الدمج كان payload تحديث وسائط مؤجل يمسح صورَ الخادم.
    final payloadJson = jsonEncode(model.toSyncJson());
    // حماية من 2067: الفهرس الفريد على (entity_type, entity_id, operation)
    // الصفوف النشطة (pending/running) — إن وُجد صف نشط يُحدَّث الـpayload
    // بدل إدراج صف جديد (insertOnConflictUpdate كان يحمي id فقط لا الفهرس).
    final existingSync = await (db.select(db.syncQueue)
          ..where((q) =>
              q.entityType.equals('poem') &
              q.entityId.equals(poemId) &
              q.operation.equals('update') &
              q.status.isIn(const ['pending', 'running'])))
        .getSingleOrNull();
    if (existingSync != null) {
      await (db.update(db.syncQueue)..where((q) => q.id.equals(existingSync.id)))
          .write(SyncQueueCompanion(
        payload: Value(payloadJson),
        createdAt: Value(now),
        retryCount: const Value(0),
        lastError: const Value(null),
      ));
    } else {
      await db.into(db.syncQueue).insert(SyncQueueCompanion.insert(
            id: BaseLocalDataSource.newId(),
            entityType: 'poem',
            entityId: poemId,
            operation: 'update',
            payload: payloadJson,
            createdAt: now,
            priority: const Value(SyncPriority.poems),
          ));
    }
    AppLogger.info('✅ Media attached to poem $poemId ($mediaType)');
  }

  /// إلغاء كل رفع معلّق لقصيدة (عند حذفها) — يمنع رفع ملفات قصيدة محذوفة.
  /// يعيد عدد الصفوف الملغاة.
  Future<int> cancelForPoem(String poemId) async {
    final deleted = await (db.delete(db.poemMedia)
          ..where((m) =>
              m.poemId.equals(poemId) &
              m.uploadStatus.isIn(['pending', 'uploading', 'failed'])))
        .go();
    if (deleted > 0) {
      AppLogger.info('⏹️ Cancelled $deleted pending media upload(s) for $poemId');
    }
    return deleted;
  }

  /// إعادة محاولات الملفات الميتة (استنفاد المحاولات) — نداء يدوي
  Future<int> retryAll() async {
    await (db.update(db.poemMedia)
          ..where((m) => m.uploadStatus.equals('failed')))
        .write(const PoemMediaCompanion(
      uploadStatus: Value('pending'),
      retryCount: Value(0),
    ));
    return drain();
  }
}

/// SHA-256 للملف مع ثبات الذاكرة (تدفق مجزأ — مناسب لملفات ضخمة).
Future<String> _sha256File(String path) async {
  final digest = await sha256.bind(File(path).openRead()).first;
  return digest.toString();
}
