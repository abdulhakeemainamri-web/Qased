import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/database/app_database.dart';

import 'repository_test_base.dart';

void main() {
  late RepoTestEnv env;

  setUp(() async {
    env = await RepoTestEnv.create();
  });

  tearDown(() {
    env.dispose();
  });

  group('SyncManager — محرك الطابور', () {
    test('الترتيب حسب الأولوية: user(10) قبل poem(30)', () async {
      // صفوف يدوية: قصيدة مُسجّلة أولًا ثم مستخدم
      await env.db.into(env.db.syncQueue).insert(SyncQueueCompanion.insert(
            id: 'q-poem',
            entityType: 'poem',
            entityId: 'p1',
            operation: 'create',
            payload: '{"id":"p1"}',
            createdAt: 1000,
            priority: const Value(30),
          ));
      await env.db.into(env.db.syncQueue).insert(SyncQueueCompanion.insert(
            id: 'q-user',
            entityType: 'user',
            entityId: 'u1',
            operation: 'update',
            payload: '{"id":"u1","name":"n","email":"e","userType":"regular",'
                '"poeticSchools":[],"createdAt":"2026-01-01T00:00:00.000Z"}',
            createdAt: 2000,
            priority: const Value(10),
          ));

      await env.drainOnce();

      final userIndex = env.cloud.calls.indexWhere((c) => c.startsWith('updateUser:'));
      final poemIndex = env.cloud.calls.indexWhere((c) => c.startsWith('createPoem:'));
      expect(userIndex, greaterThanOrEqualTo(0));
      expect(poemIndex, greaterThanOrEqualTo(0));
      expect(userIndex, lessThan(poemIndex), reason: 'الأولوية الأقل تُرسل أولًا');

      final rows = await env.queueRows();
      expect(rows.every((r) => r.status == 'done'), isTrue);
    });

    test('دون اتصال: drain لا يرسل شيئًا', () async {
      env.connectivity.isOnline = false;
      addTearDown(() => env.connectivity.isOnline = true);

      await env.locator.poemsRepository.createPoem(samplePoem());

      final processed = await env.drainOnce();
      expect(processed, 0);
      expect(env.cloud.calls, isEmpty);

      final queue = await env.queueRows();
      expect(queue.single.status, 'pending');
    });

    test('إعادة المحاولة: failed ثم dead بعد الحد الأقصى', () async {
      env.cloud.failAll = true;
      await env.locator.poemsRepository.createPoem(samplePoem());

      // محاولة 1 و 2 و 3 (drain واحد = محاولة واحدة لكل صف)
      await env.drainOnce();
      await env.drainOnce();
      await env.drainOnce();

      final queue = await env.queueRows();
      expect(queue.single.status, 'dead',
          reason: 'بعد 3 محاولات يُنقل إلى dead');
      expect(queue.single.retryCount, 3);
      expect(queue.single.lastError, contains('FakeCloud failure'));

      // dead لا يُعاد تلقائيًا
      env.cloud.failAll = false;
      await env.drainOnce();
      final after = await env.queueRows();
      expect(after.single.status, 'dead');
    });

    test('الاندماج: عمليتان لنفس الكيان+العملية = صف واحد بأحدث payload',
        () async {
      // دون اتصال حتى لا يُفرَّغ الطابور بين الكتابات
      env.connectivity.isOnline = false;
      addTearDown(() => env.connectivity.isOnline = true);

      final repo = env.locator.poemsRepository;
      await repo.createPoem(samplePoem(id: 'p-col'));
      await repo.updatePoem(samplePoem(id: 'p-col', title: 'تعديل أول'));
      await repo.updatePoem(samplePoem(id: 'p-col', title: 'تعديل أخير'));

      final queue = await env.queueRows();
      final creates =
          queue.where((q) => q.entityType == 'poem' && q.operation == 'create');
      final updates =
          queue.where((q) => q.entityType == 'poem' && q.operation == 'update');
      expect(creates, hasLength(1));
      expect(updates, hasLength(1), reason: 'اندماج تحديثين في صف واحد');
      expect(updates.single.payload, contains('تعديل أخير'),
          reason: 'أحدث payload يستبدل القديم');
      expect(queue.every((q) => q.status == 'pending'), isTrue);
    });

    test('عدادات الحالة: pending/failed تعكس الطابور', () async {
      env.cloud.failAll = true;
      await env.locator.poemsRepository.createPoem(samplePoem(id: 'x1'));
      await env.locator.poemsRepository.createPoem(samplePoem(id: 'x2'));

      // الاشتراك قبل دفعة إرسال تالية (البث لا يحفظ الماضي)
      final statusFuture = env.locator.syncManager.statusStream.first;
      await env.drainOnce();
      final snapshot = await statusFuture;

      expect(snapshot.pending, 0, reason: 'لا صفوف معلّقة بعد الدفعة');
      expect(snapshot.isDraining, isFalse);

      // الصفان في حالة فشل (failed أو dead بعد استنفاد المحاولات)
      final queue = await env.queueRows();
      expect(queue, hasLength(2));
      expect(
        queue.every((q) => q.status == 'failed' || q.status == 'dead'),
        isTrue,
      );
      expect(
        env.cloud.calls.where((c) => c.startsWith('createPoem:')).length,
        greaterThanOrEqualTo(2),
        reason: 'كل صف على الأقل محاولة إرسال واحدة',
      );
    });
  });
}
