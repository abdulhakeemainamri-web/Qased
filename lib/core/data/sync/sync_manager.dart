import 'dart:async';

import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/services/connectivity_service.dart';
import 'package:qased/core/services/app_logger.dart';

/// معالج عملية مزامنة واحدة — يُسجَّل لكل نوع كيان
typedef SyncHandler = Future<void> Function(SyncQueueItem item);

/// حالة موجز المزامنة (واجهة المستخدم)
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

/// محرك المزامنة (Phase 5 — نسخة كاملة):
///
/// - ترتيب: الأولوية ثم التوقيت (users=10 ... notifications=80)
/// - idempotency: فهارس فريدة + انقلاص العمليات + إرسال بعمليات
/// - تأخير أُسّي: 5s × 2^retryCount بحد أقصى 5 دقائق بين المحاولات
/// - حد المحاولات: بعد `maxRetries` → `dead` (يعاد يدويًا بـ retryAll)
/// - تعافي الانهيارات: صفوف `running` المعلّقة تعود `pending` عند الإقلاع
/// - تنقية: حذف `done` الأقدم من 7 أيام تلقائيًا
/// - تعارضات: عند نجاح الرفع تُسوَّى تعارضات الكيان بحالة `local`
/// - مزامنة تلقائية: دورية كل 60 ثانية + عند عودة الاتصال
/// - لا إرسال عند غياب الاتصال (IsOffline = queued فقط)
class SyncManager {
  SyncManager({
    required this.db,
    required this.connectivity,
    required this.handlers,
    this.maxRetries = 3,
    this.batchSize = 10,
    this.maxOpsPerDrain = 50,
    this.autoInterval = const Duration(seconds: 60),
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

  /// فترة المزامنة التلقائية
  final Duration autoInterval;

  bool _draining = false;
  Timer? _autoTimer;
  StreamSubscription<bool>? _connectivitySub;
  final _statusController = StreamController<SyncStatusSnapshot>.broadcast();

  /// حالة المزامنة للواجهة (pending/failed + هل يعمل حاليًا)
  Stream<SyncStatusSnapshot> get statusStream => _statusController.stream;

  bool get isDraining => _draining;
  bool get isAutoSyncing => _autoTimer != null;

  /// استدعاء بعد أي عملية كتابة محلية — يحاول الإرسال فورًا
  Future<void> requestDrain() async {
    if (!connectivity.isOnline) return;
    await drain();
  }

  /// تشغيل المزامنة التلقائية: دورية + عند عودة الاتصال
  void startAutoSync() {
    if (_autoTimer != null) return;
    _autoTimer = Timer.periodic(autoInterval, (_) {
      if (connectivity.isOnline) {
        drain().catchError((e) {
          AppLogger.info('⚠️ Auto-sync drain error: $e');
          return 0;
        });
      }
    });
    _connectivitySub = connectivity.startListening((isOnline) {
      if (isOnline) {
        requestDrain();
      }
    });
    AppLogger.info('🔄 Sync auto-sync started (${autoInterval.inSeconds}s)');
  }

  /// إيقاف المزامنة التلقائية (تنظيف المؤقّتات)
  void stopAutoSync() {
    _autoTimer?.cancel();
    _autoTimer = null;
    _connectivitySub?.cancel();
    _connectivitySub = null;
  }

  /// معالجة الطابور — تعيد عدد العمليات التي حُوّلت إلى حالة نهائية.
  /// آمنة للنداء المتزامن (قفل بسيط).
  Future<int> drain() async {
    if (_draining) return 0;
    _draining = true;
    var totalProcessed = 0;
    try {
      // 1) تعافي الانهيارات: running معلّق = كان قيد التنفيذ وقت الإغلاق
      await (db.update(db.syncQueue)..where((q) => q.status.equals('running')))
          .write(const SyncQueueCompanion(status: Value('pending')));

      // 2) تنقية السجلات النهائية القديمة (7 أيام)
      await _purgeDone();

      final attempted = <String>{};
      final now = DateTime.now().millisecondsSinceEpoch;

      while (totalProcessed < maxOpsPerDrain) {
        if (!connectivity.isOnline) break;

        final candidates = await (db.select(db.syncQueue)
              ..where((q) =>
                  q.status.isIn(['pending', 'failed']) &
                  q.id.isNotIn(attempted))
              ..orderBy([
                (q) => OrderingTerm.asc(q.priority),
                (q) => OrderingTerm.asc(q.createdAt),
              ])
              ..limit(batchSize * 3))
            .get();

        // 3) التأخير الأُسّي: failed تنتظر 5s×2^n (بحد أقصى 5 دقائق)
        final batch = candidates
            .where((q) => _backoffElapsed(q, now))
            .take(batchSize)
            .toList();

        if (batch.isEmpty) break;

        var progressed = false;
        for (final item in batch) {
          if (!connectivity.isOnline) break;
          attempted.add(item.id);

          await _markRunning(item.id, now);

          try {
            final handler = handlers[item.entityType];
            if (handler == null) {
              throw StateError(
                  'لا يوجد معالج مزامنة لنوع الكيان: ${item.entityType}');
            }
            await handler(item);
            await _markDone(item.id, now);
          } catch (e) {
            await _markFailed(item.id, e, now);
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

  /// التأخير الأُسّي: هل انقضى وقت انتظار هذه العملية؟
  bool _backoffElapsed(SyncQueueItem item, int now) {
    if (item.status != 'failed') return true; // pending/running → فورًا
    final retry = item.retryCount;
    // أول إعادة فورية (استجابة سريعة لعودة الاتصال/نجاح لاحق)
    if (retry <= 1) return true;
    // ثم تأخير أُسّي: 5s × 2^(retry-1) بحد أقصى 5 دقائق
    final delay =
        (5000 * (1 << (retry > 8 ? 8 : retry - 1))).clamp(5000, 300000);
    final last = item.lastAttemptAt ?? 0;
    return now - last >= delay;
  }

  // ==================== إدارة الحالات ====================

  Future<void> _markRunning(String id, int now) async {
    await (db.update(db.syncQueue)..where((q) => q.id.equals(id))).write(
      SyncQueueCompanion(
        status: const Value('running'),
        lastAttemptAt: Value(now),
      ),
    );
  }

  Future<void> _markDone(String id, int now) async {
    final item =
        await (db.select(db.syncQueue)..where((q) => q.id.equals(id)))
            .getSingleOrNull();
    await (db.update(db.syncQueue)..where((q) => q.id.equals(id))).write(
      SyncQueueCompanion(
        status: const Value('done'),
        sentAt: Value(now),
        lastError: const Value(null),
      ),
    );
    // تسوية أي تعارض مسجّل للكيان: نسختنا المحلية هي التي رُفعت
    if (item != null) {
      await (db.update(db.syncConflicts)
            ..where((c) =>
                c.entityType.equals(item.entityType) &
                c.entityId.equals(item.entityId) &
                c.resolution.equals('pending')))
          .write(SyncConflictsCompanion(
        resolution: const Value('local'),
        resolvedAt: Value(now),
      ));
    }
  }

  Future<void> _markFailed(String id, Object error, int now) async {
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
        lastAttemptAt: Value(now),
        lastError: Value(error.toString().length > 500
            ? error.toString().substring(0, 500)
            : error.toString()),
      ),
    );
  }

  /// إعادة محاولات العمليات `failed` (+ `dead` اختياري) — نداء يدوي
  Future<int> retryFailed({bool includeDead = false}) async {
    await (db.update(db.syncQueue)
          ..where((q) =>
              (q.status.equals('failed') |
                  (includeDead ? q.status.equals('dead') : const Constant(false))) &
              q.retryCount.isSmallerThanValue(1000)))
        .write(const SyncQueueCompanion(
          status: Value('pending'),
          retryCount: Value(0),
          lastError: Value(null),
        ));
    return drain();
  }

  /// حذف السجلات النهائية الأقدم من 7 أيام (تنظيف دوري)
  Future<void> _purgeDone({int keepDays = 7}) async {
    final cutoff = DateTime.now().millisecondsSinceEpoch - keepDays * 86400000;
    await (db.delete(db.syncQueue)
          ..where((q) =>
              q.status.equals('done') &
              q.sentAt.isNotNull() &
              q.sentAt.isSmallerThanValue(cutoff)))
        .go();
  }

  /// مسح يدوي للسجلات الميتة (بعد فحصها يدويًا) — لا يُستدعى تلقائيًا
  Future<int> purgeDead() async {
    return (db.delete(db.syncQueue)..where((q) => q.status.equals('dead')))
        .go();
  }

  // ==================== الحالة والإغلاق ====================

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
    stopAutoSync();
    if (!_statusController.isClosed) {
      _statusController.close();
    }
  }
}
