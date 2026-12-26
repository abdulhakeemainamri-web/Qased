import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/data/sync/media_upload_manager.dart';
import 'package:qased/core/database/app_database.dart';

import '../data/repository_test_base.dart';

/// اختبارات حراس الملكية واسترداد رفع الوسائط وإلغائها (منظومة النشر).
/// تُشغَّل بـ `flutter test test/publishing` (قاعدة in-memory + سحابة وهمية).
void main() {
  late RepoTestEnv env;
  late Directory tempDir;

  setUp(() async {
    env = await RepoTestEnv.create();
    tempDir = Directory.systemTemp.createTempSync('qased_guards_test');
  });

  tearDown(() async {
    env.connectivity.isOnline = true;
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    env.dispose();
  });

  File tempFile(String name) {
    final f = File('${tempDir.path}/$name');
    f.writeAsBytesSync([1, 2, 3, 4]);
    return f;
  }

  Future<void> insertPoemRow(String id, String poetId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await env.db.into(env.db.poems).insert(PoemsCompanion.insert(
          id: id,
          poetId: poetId,
          poetName: const Value('شاعر'),
          title: 'عنوان',
          content: 'محتوى',
          poemType: const Value('free'),
          createdAt: now,
          updatedAt: now,
        ));
  }

  group('حراس الملكية — PoemsRepository', () {
    test('إنشاء قصيدة لشاعر آخر مرفوض عند معرفة المستخدم الحالي', () async {
      final repo = env.locator.poemsRepository;
      // المستخدم الحالي في بيئة الاختبار = poet-1
      await expectLater(
        repo.createPoem(samplePoem(id: 'x1', poetId: 'someone-else')),
        throwsStateError,
      );
    });

    test('إنشاء قصيدة للمالك يعمل', () async {
      final repo = env.locator.poemsRepository;
      await repo.createPoem(samplePoem(id: 'x2', poetId: 'poet-1'));
      expect(await repo.getPoem('x2'), isNotNull);
    });

    test('تعديل قصيدة لشاعر آخر مرفوض', () async {
      final repo = env.locator.poemsRepository;
      await insertPoemRow('foreign-1', 'user-2');
      await expectLater(
        repo.updatePoem(
            samplePoem(id: 'foreign-1', poetId: 'user-2', title: 'اختراق')),
        throwsStateError,
      );
    });

    test('حذف قصيدة لشاعر آخر مرفوض', () async {
      final repo = env.locator.poemsRepository;
      await insertPoemRow('foreign-2', 'user-2');
      await expectLater(repo.deletePoem('foreign-2'), throwsStateError);
    });
  });

  group('استمرارية صور القصيدة محلياً (poem_media)', () {
    test('صور تُحفظ وتُقرأ بالترتيب بعد الإنشاء', () async {
      final repo = env.locator.poemsRepository;
      const urls = [
        'https://cdn.example/img1.jpg',
        'https://cdn.example/img2.jpg',
        'https://cdn.example/img3.jpg',
      ];
      await repo.createPoem(samplePoem(id: 'img-poem', poetId: 'poet-1')
          .copyWith(images: urls));

      final read = await repo.getPoem('img-poem');
      expect(read?.images, urls);
    });

    test('إزالة صورة وإعادة ترتيب تنعكسان محلياً في القراءة التالية', () async {
      final repo = env.locator.poemsRepository;
      const a = 'https://cdn.example/a.jpg';
      const b = 'https://cdn.example/b.jpg';
      const c = 'https://cdn.example/c.jpg';
      final base = samplePoem(id: 'img-poem-2', poetId: 'poet-1')
          .copyWith(images: const [a, b, c]);
      await repo.createPoem(base);
      await repo.updatePoem(base.copyWith(images: const [c, a]));

      final read = await repo.getPoem('img-poem-2');
      expect(read?.images, const [c, a]);
    });
  });

  group('MediaUploadManager — استرداد وإلغاء وتعدد صور', () {
    late MediaUploadManager manager;
    late List<String> uploadedPaths;

    setUp(() async {
      await insertPoemRow('p-media', 'poet-1');
      uploadedPaths = [];
      manager = MediaUploadManager(
        db: env.db,
        connectivity: env.connectivity,
        uploader: (path, type, poemId) async {
          uploadedPaths.add(path);
          return 'https://signed.example/$type/remote';
        },
      );
    });

    tearDown(() => manager.stopAutoSync());

    test('صفوف uploading العالقة تُسترد وتُرفع', () async {
      final file = tempFile('stuck.mp4');
      final stale =
          DateTime.now().millisecondsSinceEpoch - const Duration(hours: 1).inMilliseconds;
      await env.db.into(env.db.poemMedia).insert(PoemMediaCompanion.insert(
            id: 'm-stuck',
            poemId: 'p-media',
            localPath: Value(file.path),
            mediaType: 'video',
            uploadStatus: const Value('uploading'),
            createdAt: stale,
            updatedAt: stale,
          ));

      await manager.drain();

      final row = await (env.db.select(env.db.poemMedia)
            ..where((m) => m.id.equals('m-stuck')))
          .getSingle();
      expect(row.uploadStatus, 'uploaded');
      expect(uploadedPaths, contains(file.path));
    });

    test('صور متعددة لنفس القصيدة تبقى صفوفاً مستقلة', () async {
      final a = tempFile('a.jpg');
      final b = tempFile('b.jpg');
      await manager.enqueue(
          poemId: 'p-media', localPath: a.path, mediaType: 'image');
      await manager.enqueue(
          poemId: 'p-media', localPath: b.path, mediaType: 'image');

      final rows = await env.db.select(env.db.poemMedia).get();
      expect(rows.length, 2);

      await manager.drain();
      expect(uploadedPaths.length, 2);
    });

    test('إعادة enqueue لنفس الملف تستبدل صفه ولا تكرره', () async {
      final a = tempFile('same.jpg');
      await manager.enqueue(
          poemId: 'p-media', localPath: a.path, mediaType: 'image');
      await manager.enqueue(
          poemId: 'p-media', localPath: a.path, mediaType: 'image');
      final rows = await env.db.select(env.db.poemMedia).get();
      expect(rows.length, 1);
    });

    test('صورة مرفوعة مؤجلاً تظهر في قصيدتها عند القراءة المحلية', () async {
      final a = tempFile('deferred.jpg');
      await manager.enqueue(
          poemId: 'p-media', localPath: a.path, mediaType: 'image');

      await manager.drain();

      final poem = await env.locator.poemsRepository.getPoem('p-media');
      expect(poem?.images, ['https://signed.example/image/remote']);
    });

    test('cancelForPoem يلغي المعلّقات عند حذف القصيدة', () async {
      final a = tempFile('c1.jpg');
      final b = tempFile('c2.mp4');
      await manager.enqueue(
          poemId: 'p-media', localPath: a.path, mediaType: 'image');
      await manager.enqueue(
          poemId: 'p-media', localPath: b.path, mediaType: 'video');

      final cancelled = await manager.cancelForPoem('p-media');
      expect(cancelled, 2);

      await manager.drain();
      expect(uploadedPaths, isEmpty);
    });
  });
}
