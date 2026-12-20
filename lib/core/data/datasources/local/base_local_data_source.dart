import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/database/database_constants.dart';
import 'package:uuid/uuid.dart';

/// قاعدة مصادر البيانات المحلية — تملك الوصول لـ Drift
/// وتسجّل عمليات المزامنة في sync_queue داخل نفس المعاملة.
abstract class BaseLocalDataSource {
  BaseLocalDataSource(this.db);

  final AppDatabase db;

  static const Uuid _uuid = Uuid();

  /// معرّف UUID v4 جديد (مشترك مع PostgreSQL المستقبلي)
  static String newId() => _uuid.v4();

  /// تسجيل تعارض مزامنة (حفظ الخاسر — لا فقدان بيانات أبدًا).
  /// يُسجَّل مرة واحدة لكل كيان (يحدّث النسخة السحابية عند تكرار السحب).
  Future<void> recordConflict({
    required String entityType,
    required String entityId,
    required String localPayload,
    required String remotePayload,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await (db.select(db.syncConflicts)
          ..where((c) =>
              c.entityType.equals(entityType) &
              c.entityId.equals(entityId) &
              c.resolution.equals('pending')))
        .getSingleOrNull();
    if (existing != null) {
      await (db.update(db.syncConflicts)
            ..where((c) => c.id.equals(existing.id)))
          .write(SyncConflictsCompanion(
        remotePayload: Value(remotePayload),
        detectedAt: Value(now),
      ));
      return;
    }
    await db.into(db.syncConflicts).insert(SyncConflictsCompanion.insert(
          id: newId(),
          entityType: entityType,
          entityId: entityId,
          localPayload: localPayload,
          remotePayload: remotePayload,
          detectedAt: now,
        ));
  }

  /// تسوية تعارضات كيان بعد نجاح رفع نسخته المحلية (حالة `local`)
  Future<void> resolveConflictsAsLocal(String entityType, String entityId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await (db.update(db.syncConflicts)
          ..where((c) =>
              c.entityType.equals(entityType) &
              c.entityId.equals(entityId) &
              c.resolution.equals('pending')))
        .write(SyncConflictsCompanion(
      resolution: const Value('local'),
      resolvedAt: Value(now),
    ));
  }

  /// تسجيل عملية مزامنة (يُستدعى داخل transaction مع الكتابة نفسها).
  ///
  /// يطبّق قاعدة الاندماج: إذا وُجد صف نشط (pending/running) للكيان نفسه
  /// ونفس العملية → يُحدَّث الـ payload بدل إنشاء صف جديد
  /// (الفهرس الفريد الجزئي يفرض ذلك على مستوى القاعدة).
  Future<void> enqueue({
    required String entityType,
    required String entityId,
    required SyncOperation operation,
    required Map<String, dynamic> payload,
    required int priority,
    String? userId,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final payloadJson = jsonEncode(payload);

    final existing = await (db.select(db.syncQueue)
          ..where((q) =>
              q.entityType.equals(entityType) &
              q.entityId.equals(entityId) &
              q.operation.equals(operation.dbValue) &
              q.status.isIn(['pending', 'running'])))
        .getSingleOrNull();

    if (existing != null) {
      await (db.update(db.syncQueue)..where((q) => q.id.equals(existing.id)))
          .write(SyncQueueCompanion(
        payload: Value(payloadJson),
        createdAt: Value(now),
        retryCount: const Value(0),
        lastError: const Value(null),
      ));
    } else {
      await db.into(db.syncQueue).insert(SyncQueueCompanion.insert(
            id: newId(),
            entityType: entityType,
            entityId: entityId,
            operation: operation.dbValue,
            payload: payloadJson,
            createdAt: now,
            priority: Value(priority),
            userId: Value(userId),
          ));
    }
  }
}
