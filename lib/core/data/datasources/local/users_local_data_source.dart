import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/database/database_constants.dart';
import 'package:qased/core/data/datasources/local/base_local_data_source.dart';
import 'package:qased/core/data/mappers/entity_mappers.dart';
import 'package:qased/core/models/user_model.dart';

/// مصدر البيانات المحلية للمستخدمين
class UsersLocalDataSource extends BaseLocalDataSource {
  UsersLocalDataSource(super.db);

  Future<UserEntity?> getEntity(String userId) {
    return (db.select(db.users)
          ..where((u) => u.id.equals(userId) & u.isDeleted.equals(false)))
        .getSingleOrNull();
  }

  Future<UserModel?> getUser(String userId) async {
    final e = await getEntity(userId);
    return e?.toModel();
  }

  Stream<UserModel?> watchUser(String userId) {
    return (db.select(db.users)
          ..where((u) => u.id.equals(userId) & u.isDeleted.equals(false)))
        .watchSingleOrNull()
        .asyncMap((e) async => e?.toModel());
  }

  /// إنشاء/تحديث مستخدم كعملية مستخدم محلية (Local-First)
  Future<void> saveUser(UserModel user, {bool isProfileEdit = false}) async {
    await db.transaction(() async {
      final existing =
          await (db.select(db.users)..where((u) => u.id.equals(user.id)))
              .getSingleOrNull();
      final now = DateTime.now().millisecondsSinceEpoch;
      final version = (existing?.version ?? 0) + 1;

      await db.into(db.users)
          .insertOnConflictUpdate(user.toCompanion(syncStatus: 'pending'));
      await (db.update(db.users)..where((u) => u.id.equals(user.id))).write(
        UsersCompanion(
          version: Value(version),
          updatedAt: Value(now),
          syncStatus: const Value('pending'),
        ),
      );

      if (isProfileEdit) {
        // تعديل ملف شخصي = عملية update في الطابور
        await enqueue(
          entityType: 'user',
          entityId: user.id,
          operation: SyncOperation.update,
          payload: user.toSyncJson(),
          priority: SyncPriority.users,
          userId: user.id,
        );
      } else {
        // إنشاء حساب/بيان أولي — يبقى pending إن كان جديدًا
        if (existing == null) {
          await enqueue(
            entityType: 'user',
            entityId: user.id,
            operation: SyncOperation.create,
            payload: user.toSyncJson(),
            priority: SyncPriority.users,
            userId: user.id,
          );
        } else if (existing.syncStatus == 'synced') {
          await enqueue(
            entityType: 'user',
            entityId: user.id,
            operation: SyncOperation.update,
            payload: user.toSyncJson(),
            priority: SyncPriority.users,
            userId: user.id,
          );
        }
      }
    });
  }

  /// نتيجة سحب من الخادم — لا يعلّل تعديلات معلّقة
  Future<void> upsertFromPull(UserModel user) async {
    await db.transaction(() async {
      final existing =
          await (db.select(db.users)..where((u) => u.id.equals(user.id)))
              .getSingleOrNull();
      if (existing != null && existing.syncStatus != 'synced') {
        await recordConflict(
          entityType: 'user',
          entityId: user.id,
          localPayload: jsonEncode(existing.toModel().toSyncJson()),
          remotePayload: jsonEncode(user.toSyncJson()),
        );
        return;
      }
      await db.into(db.users)
          .insertOnConflictUpdate(user.toCompanion(syncStatus: 'synced'));
    });
  }

  /// جلب قائمة مستخدمين للبحث (تُخزَّن كـ synced)
  Future<void> upsertManyFromPull(List<UserModel> users) async {
    for (final u in users) {
      await upsertFromPull(u);
    }
  }

  /// جلب مستخدمين مخزَّنين للبحث المحلي (وضع عدم الاتصال)
  Future<List<UserModel>> getSearchable({int limit = 50}) async {
    final rows = await (db.select(db.users)
          ..where((u) => u.isDeleted.equals(false))
          ..orderBy([(u) => OrderingTerm.desc(u.updatedAt)])
          ..limit(limit))
        .get();
    return rows.map((r) => r.toModel()).toList();
  }

  Future<void> softDeleteUser(String userId) async {
    await db.transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await (db.update(db.users)..where((u) => u.id.equals(userId))).write(
        const UsersCompanion(
          isDeleted: Value(true),
          syncStatus: Value('pending'),
        ),
      );
      await enqueue(
        entityType: 'user',
        entityId: userId,
        operation: SyncOperation.delete,
        payload: {'id': userId},
        priority: SyncPriority.users,
        userId: userId,
      );
      // ملاحظة: updated_at يُضبط في الاستعلام التالي لتفادي تحذير التحليل
      await (db.update(db.users)..where((u) => u.id.equals(userId)))
          .write(UsersCompanion(updatedAt: Value(now)));
    });
  }
}
