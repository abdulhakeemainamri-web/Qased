import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/data/sync/media_upload_manager.dart';

import 'repository_test_base.dart';

void main() {
  late RepoTestEnv env;
  late Directory tempDir;
  late MediaUploadManager manager;
  late List<String> uploaded;

  /// مُرفِع وهمي قابل للفشل
  bool failNext = false;

  setUp(() async {
    env = await RepoTestEnv.create();
    // قصيدة محلية تملكها صفوف poem_media (مفتاح خارجي)
    final now = DateTime.now().millisecondsSinceEpoch;
    await env.db.into(env.db.poems).insert(PoemsCompanion.insert(
          id: 'p1',
          poetId: 'user-1',
          poetName: Value('شاعر'),
          title: 'عنوان',
          content: 'محتوى',
          poemType: Value('free'),
          createdAt: now,
          updatedAt: now,
        ));
    tempDir = Directory.systemTemp.createTempSync('qased_media_test');
    uploaded = [];
    failNext = false;
    manager = MediaUploadManager(
      db: env.db,
      connectivity: env.connectivity,
      uploader: (path, type, poemId) async {
        if (failNext) {
          failNext = false;
          throw Exception('فشل الرفع');
        }
        uploaded.add('$type:$path');
        return 'https://cdn.example/${type}_remote';
      },
    );
  });

  tearDown(() async {
    env.connectivity.isOnline = true;
    manager.stopAutoSync();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    env.dispose();
  });

  File newFile({String name = 'clip.mp4'}) {
    final f = File('${tempDir.path}/$name');
    f.writeAsBytesSync([1, 2, 3]);
    return f;
  }

  Future<PoemMediaEntity> mediaRow() =>
      env.db.select(env.db.poemMedia).getSingle();

  group('طابور وسائط — مسارات محلية لا ثنائيات', () {
    test('enqueue يخزّن مسارًا محليًا بحالة pending', () async {
      final f = newFile();
      await manager.enqueue(
        poemId: 'p1',
        localPath: f.path,
        mediaType: 'video',
        fileSize: 3,
      );

      final row = await mediaRow();
      expect(row.localPath, f.path);
      expect(row.remoteUrl, isNull, reason: 'لا رابط قبل الرفع');
      expect(row.uploadStatus, 'pending');
    });

    test('إعادة enqueue لنفس (القصيدة، النوع) تستبدل صف الانتظار', () async {
      await manager.enqueue(
          poemId: 'p1', localPath: '/a.mp4', mediaType: 'video');
      await manager.enqueue(
          poemId: 'p1', localPath: '/b.mp4', mediaType: 'video');

      final rows = await env.db.select(env.db.poemMedia).get();
      expect(rows, hasLength(1));
      expect(rows.single.localPath, '/b.mp4');
    });
  });

  group('الرفع', () {
    test('drain يرفع ويفهرس الرابط ثم يحدّث القصيدة ويطلب مزامنتها',
        () async {
      final f = newFile();
      await manager.enqueue(
          poemId: 'p1', localPath: f.path, mediaType: 'video');

      final processed = await manager.drain();
      expect(processed, 1);

      final row = await mediaRow();
      expect(row.uploadStatus, 'uploaded');
      expect(row.remoteUrl, 'https://cdn.example/video_remote');
      expect(uploaded, hasLength(1));

      // القصيدة حُدّثت بالرابط + طابور مزامنة بتحديث محدث
      final poem = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('p1')))
          .getSingle();
      expect(poem.videoUrl, 'https://cdn.example/video_remote');
      expect(poem.syncStatus, 'pending');

      final queue = await env.queueRows();
      final updates =
          queue.where((q) => q.operation == 'update').toList();
      expect(updates, hasLength(1), reason: 'تحديث القصيدة يُرفع للسحابة');
      expect(updates.single.entityId, 'p1');
    });

    test('بدون اتصال: drain لا يرفع شيئًا', () async {
      env.connectivity.isOnline = false;
      final f = newFile();
      await manager.enqueue(
          poemId: 'p1', localPath: f.path, mediaType: 'video');

      final processed = await manager.drain();
      expect(processed, 0);
      expect(uploaded, isEmpty);
      expect((await mediaRow()).uploadStatus, 'pending');
    });

    test('فشل الرفع → محاولة جديدة pending + عدّاد محاولات', () async {
      final f = newFile();
      await manager.enqueue(
          poemId: 'p1', localPath: f.path, mediaType: 'video');
      failNext = true;

      await manager.drain();

      final row = await mediaRow();
      expect(row.uploadStatus, 'pending', reason: 'يعود للانتظار للدفعة القادمة');
      expect(row.retryCount, 1);
      expect(row.remoteUrl, isNull);

      // المرة الثانية تنجح
      await manager.drain();
      expect((await mediaRow()).uploadStatus, 'uploaded');
    });

    test('ملف ميت بعد نفاد المحاولات → drain يتخطاه وretryAll يعيد المحاولة',
        () async {
      final f = newFile();
      await manager.enqueue(
          poemId: 'p1', localPath: f.path, mediaType: 'video');
      // محاولات مستنفدة (يدويًا كأنها فشلت 3 مرات)
      await (env.db.update(env.db.poemMedia)
            ..where((m) => m.uploadStatus
                  .isIn(['pending', 'uploading', 'failed'])))
          .write(const PoemMediaCompanion(
        uploadStatus: Value('failed'),
        retryCount: Value(3),
      ));

      var processed = await manager.drain();
      expect(processed, 0, reason: 'يتخطى الملفات الميتة');
      expect(uploaded, isEmpty);

      processed = await manager.retryAll();
      expect(processed, 1);
      expect((await mediaRow()).uploadStatus, 'uploaded');
    });

    test('ملف مفقود → محاولة فاشلة موثّقة', () async {
      await manager.enqueue(
        poemId: 'p1',
        localPath: '${tempDir.path}/missing.mp4',
        mediaType: 'video',
      );

      await manager.drain();

      final row = await mediaRow();
      expect(row.retryCount, 1);
      expect(row.uploadStatus, 'pending');
      expect(uploaded, isEmpty);
    });
  });

  group('مزامنة تلقائية', () {
    test('start/stop دون مؤقّتات معلّقة بعد الإيقاف', () {
      manager.startAutoSync(interval: const Duration(seconds: 5));
      expect(manager.isAutoSyncing, isTrue);
      manager.stopAutoSync();
      expect(manager.isAutoSyncing, isFalse);
    });

    test('drain متزامن مرفوض (لا رفع مزدوج)', () async {
      final f = newFile();
      await manager.enqueue(
          poemId: 'p1', localPath: f.path, mediaType: 'video');

      // نبدأ drain ثم نعيد النداء أثناء التنفيذ
      final first = manager.drain();
      final second = await manager.drain();
      expect(second, 0, reason: 'القفل يمنع المعالجة المزدوجة');
      await first;
      expect(uploaded, hasLength(1));
    });
  });
}
