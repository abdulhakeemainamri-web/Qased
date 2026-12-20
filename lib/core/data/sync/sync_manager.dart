import 'dart:async';

import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/services/connectivity_service.dart';

/// معالج عملية مزامنة واحدة — يُسجَّل لكل نوع كيان
typedef SyncHandler = Future<void> Function(SyncQueueItem item);

/// حالة موجز المزامنة (واجهة المستخدم لاحقًا)
class SyncStatusSnapshot {
  const SyncStatusSnapshot({
    required this.pending,
    required this.failed,
    required this.isDraining,
    this.lastError,
  });

  final int pending;
  final int failed;
  final bool isDraining;
  final String? lastError;
}

/// محرك المزامنة الأساسي (Seed — القدرات الكاملة في Phase 5).
///
/// ما يعمل الآن:
/// - طابور بترتيب: الأولوية ثم التوقيت (users=10 ... notifications=80)
/// - idempotency عبر فهارس فريدة + إرسال بعمليات مجمّعة
/// - إعادة المحاولة: `failed` → `pending` بحد أقصى `maxRetries` ثم `dead`
/// - منع الإرسال عند غياب الاتصال (IsOffline = queued فقط)
/// - انقلاص عمليات متكررة للكيان نفسه (enqueue collapse في القاعدة)
///
/// ما يُترك لـ Phase 5: backoff أُسّي، حل التعارضات (version/LWW/field-merge) +
/// tombstones، فصل المعالجات لمجلدات، مؤقّت بالخلفية، ومسح `done` القديم.
class SyncManager {
  SyncManager({
    required this.db,
    required this.connectivity,
    required this.handlers,
    this.maxRetries = 3,
    this.batchSize = 10,
    this.maxOpsPerDrain = 50,
  });

  final AppDatabase db;
  final ConnectivityService connectivity;
  final Map<String, SyncHandler> handlers;

  /// أقصى عدد محاولات قبل نقل العملية إلى `dead`
  final int maxRetries;

  /// حجم دفعة القراءة من الطابور
  final int batchSize;

  /// حد العمليات في كل drain (حماية من الحلقة اللانهائية)
  final int maxOpsPerDrain;

  bool _draining = false;
  final _statusController = StreamController<SyncStatusSnapshot>.broadcast();

  /// حالة المزامنة للواجهة (pending/failed + هل يعمل حاليًا)
  Stream<SyncStatusSnapshot> get statusStream => _statusController.stream;

  bool get isDraining => _draining;

  /// استدعاء بعد أي عملية كتابة محلية — يحاول الإرسال فورًا
  Future<void> requestDrain() async {
    if (!connectivity.isOnline) return;
    await drain();
  }

  /// معالجة الطابور — تعيد عدد العمليات التي حُوّلت إلى حالة نهائية.
  /// آمنة للنداء المتزامن (قفل بسيط).
  Future<int> drain() async {
    if (_draining) return 0;
    _draining = true;
    var totalProcessed = 0;
    try {
      final attempted = <String>{};
      while (totalProcessed < maxOpsPerDrain) {
        if (!connectivity.isOnline) break;

        final batch = await (db.select(db.syncQueue)
              ..where((q) =>
                  q.status.isIn(['pending', 'failed']) &
                  q.retryCount.isSmallerThanValue(maxRetries) &
                  q.id.isNotIn(attempted))
              ..orderBy([
                (q) => OrderingTerm.asc(q.priority),
                (q) => OrderingTerm.asc(q.createdAt),
              ])
              ..limit(batchSize))
            .get();

        if (batch.isEmpty) break;

        var progressed = false;
        for (final item in batch) {
          if (!connectivity.isOnline) break;
          attempted.add(item.id);

          await _markRunning(item.id);

          try {
            final handler = handlers[item.entityType];
            if (handler == null) {
              throw StateError(
                  'لا يوجد معالج مزامنة لنوع الكيان: ${item.entityType}');
            }
            await handler(item);
            await _markDone(item.id);
          } catch (e) {
            await _markFailed(item.id, e);
          }

          totalProcessed++;
          progressed = true;
        }

        if (!progressed) break;
      }
    } finally {
      _draining = false;
      await _emitStatus();
    }
    return totalProcessed;
  }

  // ==================== إدارة الحالات ====================

  Future<void> _markRunning(String id) async {
    await (db.update(db.syncQueue)..where((q) => q.id.equals(id)))
        .write(const SyncQueueCompanion(status: Value('running')));
  }

  Future<void> _markDone(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (db.update(db.syncQueue)..where((q) => q.id.equals(id))).write(
      SyncQueueCompanion(
        status: const Value('done'),
        sentAt: Value(now),
        lastError: const Value(null),
      ),
    );
  }

  Future<void> _markFailed(String id, Object error) async {
    final item =
        await (db.select(db.syncQueue)..where((q) => q.id.equals(id)))
            .getSingleOrNull();
    if (item == null) return;
    final nextRetry = item.retryCount + 1;
    final isDead = nextRetry >= maxRetries;
    await (db.update(db.syncQueue)..where((q) => q.id.equals(id))).write(
      SyncQueueCompanion(
        status: Value(isDead ? 'dead' : 'failed'),
        retryCount: Value(nextRetry),
        lastError: Value(error.toString().length > 500
            ? error.toString().substring(0, 500)
            : error.toString()),
      ),
    );
  }

  /// إعادة محاولات العمليات `failed` المعلّقة (نداء يدوي/دوري لاحقًا)
  Future<int> retryFailed() async {
    await (db.update(db.syncQueue)
          ..where((q) =>
              q.status.equals('failed') & q.retryCount.isSmallerThanValue(maxRetries)))
        .write(const SyncQueueCompanion(status: Value('pending')));
    return drain();
  }

  Future<void> _emitStatus() async {
    if (_statusController.isClosed) return;
    final pendingCount = await _count('pending') + await _count('running');
    final failedCount = await _count('failed');
    _statusController.add(SyncStatusSnapshot(
      pending: pendingCount,
      failed: failedCount,
      isDraining: _draining,
    ));
  }

  Future<int> _count(String status) async {
    final count = db.syncQueue.id.count();
    final q = db.selectOnly(db.syncQueue)
      ..addColumns([count])
      ..where(db.syncQueue.status.equals(status));
    final row = await q.getSingle();
    return row.read(count) ?? 0;
  }

  void dispose() {
    _statusController.close();
  }
}
