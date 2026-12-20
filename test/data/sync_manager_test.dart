import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/data/sync/sync_handlers.dart';
import 'package:qased/core/data/sync/sync_manager.dart';

import 'repository_test_base.dart';

void main() {
  late RepoTestEnv env;
  late SyncManager sync;

  /// معالجات حقيقية عبر buildSyncHandlers (نفس مسار التطبيق) —
  /// المصدر البعيد هو FakeCloud.
  Map<String, SyncHandler> handlersOf(RepoTestEnv env) => buildSyncHandlers(
        db: env.db,
        poems: env.cloud,
        users: env.cloud,
        comments: env.cloud,
        interactions: env.cloud,
        archive: env.cloud,
        settings: env.cloud,
      );

  setUp(() async {
    env = await RepoTestEnv.create();
    sync = SyncManager(
      db: env.db,
      connectivity: env.connectivity,
      handlers: handlersOf(env),
    );
  });

  tearDown(() async {
    env.connectivity.isOnline = true;
    sync.dispose();
    env.dispose();
  });

  Future<void> enqueueOp({
    String id = 'op1',
    String entityType = 'poem',
    String entityId = 'p1',
    String operation = 'create',
    String payload = '{"id":"p1"}',
    String status = 'pending',
    int retryCount = 0,
    int? lastAttemptAt,
    int? createdAt,
    int? sentAt,
  }) async {
    final now = createdAt ?? DateTime.now().millisecondsSinceEpoch;
    await env.db.into(env.db.syncQueue).insert(
          SyncQueueCompanion.insert(
            id: id,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payload: payload,
            createdAt: now,
            status: Value(status),
            retryCount: Value(retryCount),
            lastAttemptAt: Value(lastAttemptAt ?? 0),
            sentAt: Value(sentAt),
          ),
        );
  }

  Future<SyncQueueItem> opRow(String id) =>
      (env.db.select(env.db.syncQueue)..where((q) => q.id.equals(id)))
          .getSingle();

  group('تأخير أُسّي (Backoff)', () {
    test('المحاولة الأولى تُنفَّذ فورًا', () async {
      await enqueueOp();
      await sync.requestDrain();

      final row = await opRow('op1');
      expect(row.status, 'done');
      expect(env.cloud.calls, contains('createPoem:p1'));
    });

    test('فشل حديث + محاولتان → ينتظر المهلة ولا يُعاد فورًا', () async {
      await enqueueOp(
        status: 'failed',
        retryCount: 2,
        lastAttemptAt: DateTime.now().millisecondsSinceEpoch,
      );
      await sync.requestDrain();

      final row = await opRow('op1');
      expect(row.status, 'failed', reason: 'الانتظار 10s لم ينضج بعد');
      expect(env.cloud.calls, isEmpty);
    });

    test('فشل قديم (مهلة منضجت) → يُعاد ويُنفَّذ', () async {
      await enqueueOp(
        status: 'failed',
        retryCount: 2,
        lastAttemptAt:
            DateTime.now().subtract(const Duration(minutes: 10))
                .millisecondsSinceEpoch,
      );
      await sync.requestDrain();

      final row = await opRow('op1');
      expect(row.status, 'done');
      expect(env.cloud.calls, contains('createPoem:p1'));
    });

    test('المحاولة الفاشلة الأولى تُعاد فورًا (استجابة سريعة للاتصال)', () async {
      await enqueueOp(
        status: 'failed',
        retryCount: 1,
        lastAttemptAt: DateTime.now().millisecondsSinceEpoch,
      );
      await sync.requestDrain();

      expect((await opRow('op1')).status, 'done');
      expect(env.cloud.calls, contains('createPoem:p1'));
    });

    test('dead لا يُعاد تلقائيًا — retryFailed(includeDead) يعيد المحاولة',
        () async {
      await enqueueOp(
        status: 'dead',
        retryCount: sync.maxRetries,
        lastAttemptAt: 0,
      );
      await sync.requestDrain();
      expect((await opRow('op1')).status, 'dead', reason: 'يحتاج نداء يدوي');
      expect(env.cloud.calls, isEmpty);

      await sync.retryFailed(includeDead: true);
      expect((await opRow('op1')).status, 'done');
      expect(env.cloud.calls, contains('createPoem:p1'));
    });
  });

  group('تعافي الانهيارات', () {
    test('صف معلّق بحالة running يعود pending ثم يُنفَّذ', () async {
      await enqueueOp(status: 'running');
      await sync.requestDrain();

      final row = await opRow('op1');
      expect(row.status, 'done');
      expect(env.cloud.calls, contains('createPoem:p1'));
    });
  });

  group('تنقية الطابور', () {
    test('حذف done الأقدم من 7 أيام مع الحفاظ على الحديث', () async {
      final old = DateTime.now().subtract(const Duration(days: 8))
          .millisecondsSinceEpoch;
      await enqueueOp(
          id: 'old-done',
          status: 'done',
          createdAt: old,
          sentAt: old);
      await enqueueOp(
          id: 'fresh-done',
          status: 'done',
          createdAt: DateTime.now().millisecondsSinceEpoch,
          sentAt: DateTime.now().millisecondsSinceEpoch);

      await sync.requestDrain();

      final ids =
          (await env.db.select(env.db.syncQueue).get()).map((r) => r.id);
      expect(ids, isNot(contains('old-done')));
      expect(ids, contains('fresh-done'));
    });
  });

  group('تسوية التعارضات', () {
    test('نجاح الرفع يُسوّي تعارض الكيان بحالة local', () async {
      await enqueueOp(
        operation: 'delete',
        entityId: 'p1',
        payload: '{"id":"p1"}',
      );
      await env.db.into(env.db.syncConflicts).insert(
            SyncConflictsCompanion.insert(
              id: 'c1',
              entityType: 'poem',
              entityId: 'p1',
              localPayload: '{"id":"p1","title":"محلي"}',
              remotePayload: '{"id":"p1","title":"سحابي"}',
              detectedAt: DateTime.now().millisecondsSinceEpoch,
              resolution: const Value('pending'),
            ),
          );

      await sync.requestDrain();

      final conflict = await env.db.select(env.db.syncConflicts).getSingle();
      expect(conflict.resolution, 'local');
      expect(conflict.resolvedAt, isNotNull);
    });

    test('فشل الرفع يُبقي التعارض pending', () async {
      await enqueueOp(
        operation: 'delete',
        entityId: 'p1',
        payload: '{"id":"p1"}',
      );
      await env.db.into(env.db.syncConflicts).insert(
            SyncConflictsCompanion.insert(
              id: 'c1',
              entityType: 'poem',
              entityId: 'p1',
              localPayload: '{}',
              remotePayload: '{}',
              detectedAt: DateTime.now().millisecondsSinceEpoch,
              resolution: const Value('pending'),
            ),
          );
      env.cloud.failAll = true;

      await sync.requestDrain();

      final conflict = await env.db.select(env.db.syncConflicts).getSingle();
      expect(conflict.resolution, 'pending');
      final row = await opRow('op1');
      expect(row.status, 'failed');
      expect(row.lastError, isNotEmpty);
    });
  });

  group('بدون اتصال', () {
    test('requestDrain offline لا يمس الطابور', () async {
      env.connectivity.isOnline = false;
      await enqueueOp();

      await sync.requestDrain();

      final row = await opRow('op1');
      expect(row.status, 'pending', reason: 'IsOffline = لا إرسال');
      expect(env.cloud.calls, isEmpty);
    });

    test('drain مباشر offline لا يحجز العمليات', () async {
      env.connectivity.isOnline = false;
      await enqueueOp();

      final n = await sync.drain();
      expect(n, 0);
      expect((await opRow('op1')).status, 'pending');
      expect(env.cloud.calls, isEmpty);
    });
  });

  group('الإغلاق النظيف', () {
    test('dispose يوقف auto-sync دون مؤقّتات معلّقة', () async {
      sync.startAutoSync();
      expect(sync.isAutoSyncing, isTrue);
      sync.dispose();
      expect(sync.isAutoSyncing, isFalse);
    });
  });
}
