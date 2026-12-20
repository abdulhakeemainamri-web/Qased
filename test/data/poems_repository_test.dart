import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/data/datasources/local/poems_local_data_source.dart';

import 'repository_test_base.dart';

void main() {
  late RepoTestEnv env;

  setUp(() async {
    env = await RepoTestEnv.create();
  });

  tearDown(() {
    env.dispose();
  });

  group('PoemsRepository — Local-First', () {
    test('createPoem: صف فوري + طابور + رفع تلقائي عند التوفر', () async {
      final repo = env.locator.poemsRepository;

      await repo.createPoem(samplePoem());

      // 1) محلي فورًا (قبل أي انتظار سحابي)
      final local = await env.locator.poemsRepository.getPoem('poem-1');
      expect(local, isNotNull, reason: 'الصف يجب أن يكون محليًا فورًا');

      // 2) الرفع تم بعد الاتصال
      expect(env.cloud.calls, contains('createPoem:poem-1'));

      // 3) الطابور اكتمل والصف synced
      final queue = await env.queueRows();
      expect(queue.single.operation, 'create');
      expect(queue.single.status, 'done');
      final row = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('poem-1')))
          .getSingle();
      expect(row.syncStatus, 'synced');
    });

    test('createPoem دون اتصال: يعمل محليًا والطابور ينتظر', () async {
      final connectivity = env.connectivity;
      connectivity.isOnline = false;
      addTearDown(() => connectivity.isOnline = true);

      final repo = env.locator.poemsRepository;
      await repo.createPoem(samplePoem(id: 'poem-offline'));

      final local = await repo.getPoem('poem-offline');
      expect(local, isNotNull, reason: 'العمل المحلي لا يحتاج إنترنت');

      final queue = await env.queueRows();
      expect(queue.single.status, 'pending');
      expect(env.cloud.calls, isEmpty, reason: 'لا اتصال = لا رفع');
    });

    test('فشل السحابة: المحلي سليم والطابور failed قابل لإعادة المحاولة',
        () async {
      env.cloud.failAll = true;

      final repo = env.locator.poemsRepository;
      await repo.createPoem(samplePoem(id: 'poem-fail'));

      final local = await repo.getPoem('poem-fail');
      expect(local, isNotNull, reason: 'الجدول المحلي يبقى مهما فشل الرفع');

      final queue = await env.queueRows();
      expect(queue.single.status, 'failed');
      expect(queue.single.retryCount, 1);
      expect(queue.single.lastError, isNotEmpty);

      // التعافي: يعود للإرسال عند نجاح لاحق
      env.cloud.failAll = false;
      await env.drainOnce();
      final after = await env.queueRows();
      expect(after.single.status, 'done');
    });

    test('updatePoem: زيادة الإصدار + عملية update في الطابور', () async {
      final repo = env.locator.poemsRepository;
      await repo.createPoem(samplePoem());

      final updated = samplePoem(title: 'عنوان محدث');
      await repo.updatePoem(updated);

      final row = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('poem-1')))
          .getSingle();
      expect(row.title, 'عنوان محدث');
      expect(row.version, 2, reason: 'الإصدار يزيد مع كل تعديل');
      // الرفع تم فورًا (متصل) → synced
      expect(row.syncStatus, 'synced');

      final queue = await env.queueRows();
      final updates =
          queue.where((q) => q.operation == 'update').toList();
      expect(updates, hasLength(1));
      expect(updates.single.status, 'done');
    });

    test('deletePoem: tombstone محلي + حذف سحابي', () async {
      final repo = env.locator.poemsRepository;
      await repo.createPoem(samplePoem());
      await repo.deletePoem('poem-1');

      // الصف موجود لكن مخفي من القراءات
      final row = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('poem-1')))
          .getSingle();
      expect(row.isDeleted, isTrue);
      expect(row.deletedAt, isNotNull);

      final feed = await repo.watchFeed().first;
      expect(feed, isEmpty, reason: 'المحذوف لا يظهر في التدفق');

      expect(env.cloud.calls, contains('deletePoem:poem-1'));
      final queue = await env.queueRows();
      final deletes =
          queue.where((q) => q.operation == 'delete').toList();
      expect(deletes, hasLength(1));
      expect(deletes.single.status, 'done');
    });

    test('refresh: سحب القصائد من السحابة إلى SQLite ثم قراءة محلية',
        () async {
      env.cloud.poemsToReturn = [
        samplePoem(id: 'remote-1', title: 'من السحابة'),
        samplePoem(id: 'remote-2', title: 'قصيدة ثانية'),
      ];

      final repo = env.locator.poemsRepository;
      final result = await repo.refresh();

      expect(result.length, 2);
      expect(env.cloud.calls, contains('getAllPoems'));

      // الصفوف أصبحت synced (نتيجة سحب)
      final row = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('remote-1')))
          .getSingle();
      expect(row.syncStatus, 'synced');
    });

    test('refresh لا يعلّل تعديلات محلية معلّقة (تعارض بسيط Phase 5)', () async {
      // تعديل محلي معلّق
      final repo = env.locator.poemsRepository;
      await repo.createPoem(samplePoem(id: 'poem-x'));
      env.cloud.failAll = true; // أفشل أي رفع ليبقى pending
      await repo.createPoem(samplePoem(id: 'poem-x', title: 'محلي محدث'));
      env.cloud.failAll = false;

      // سحابة تعيد نسخة قديمة
      env.cloud.poemsToReturn = [samplePoem(id: 'poem-x', title: 'نسخة قديمة')];
      await repo.refresh();

      final row = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('poem-x')))
          .getSingle();
      expect(row.title, 'محلي محدث',
          reason: 'التعديل المحلي المعلّق لا يُستبدل بنتيجة السحب');
      expect(row.syncStatus, 'pending');
    });

    test('search محلي: يبحث في SQLite دون إنترنت', () async {
      final local = PoemsLocalDataSource(env.db);
      await local.upsertFromPull(samplePoem(id: 'p1', title: 'الصبر جميل'));
      await local.upsertFromPull(samplePoem(id: 'p2', title: 'قصيدة أخرى'));

      env.connectivity.isOnline = false;
      addTearDown(() => env.connectivity.isOnline = true);

      final repo = env.locator.poemsRepository;
      final results = await repo.search('الصبر');
      expect(results, hasLength(1));
      expect(results.single.id, 'p1');
      expect(env.cloud.calls, isEmpty);
    });
  });
}
