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

      // حساب محلي صريح (local_only): يبقى local_only بلا أي رفع للسحابة
      final isLocalAccount = existing?.syncStatus == 'local_only';
      final newStatus = isLocalAccount ? 'local_only' : 'pending';

      await db.into(db.users).insertOnConflictUpdate(
            user.toCompanion(syncStatus: newStatus),
          );
      await (db.update(db.users)..where((u) => u.id.equals(user.id))).write(
        UsersCompanion(
          version: Value(version),
          updatedAt: Value(now),
          syncStatus: Value(newStatus),
        ),
      );

      if (isLocalAccount) {
        // لا enqueue إطلاقًا: لا وجود للحساب في السحابة
        return;
      }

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

  /// حساب محلي صريح (وضع التطوير): sync_status = local_only وبدون أي
  /// عملية مزامنة — لا وجود لهذا الحساب في السحابة فلا يُرفع أبدًا.
  /// (لا يُخزَّن أي شيء عن كلمة المرور — لا توجد أعمدة كلمات مرور أصلًا)
  Future<void> saveLocalAccount(UserModel user) async {
    await db.transaction(() async {
      final existing =
          await (db.select(db.users)..where((u) => u.id.equals(user.id)))
              .getSingleOrNull();
      final now = DateTime.now().millisecondsSinceEpoch;

      await db.into(db.users).insertOnConflictUpdate(
            user.toCompanion(syncStatus: 'local_only'),
          );
      await (db.update(db.users)..where((u) => u.id.equals(user.id))).write(
        UsersCompanion(
          version: Value((existing?.version ?? 0) + 1),
          updatedAt: Value(now),
          syncStatus: const Value('local_only'),
        ),
      );
      // لا enqueue إطلاقًا: local_only صريح — رفع سحابي مستحيل بلا حساب Auth
    });
  }

  /// البحث عن حساب محلي (local_only) بالبريد — لتسجيل الدخول المحلي.
  /// الحسابات السحابية لا تظهر هنا: الدخول المحلي يخص حسابات الجهاز فقط.
  Future<UserModel?> findLocalByEmail(String email) async {
    final row = await (db.select(db.users)
          ..where((u) =>
              u.email.equals(email.trim()) &
              u.syncStatus.equals('local_only') &
              u.isDeleted.equals(false))
          ..limit(1))
        .getSingleOrNull();
    return row?.toModel();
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

  /// شعراء مخزَّنون محليًا — لـ«اكتشف الشعراء» دون اتصال.
  /// sort: 'new' = الأحدث انضمامًا، 'active' = الأكثر قصائد.
  Future<List<UserModel>> getPoets({
    String sort = 'new',
    String? school,
    int limit = 20,
    int offset = 0,
  }) async {
    final orderBy = sort == 'active'
        ? [(u) => OrderingTerm.desc(u.poemsCount)]
        : [(u) => OrderingTerm.desc(u.createdAt)];
    final schoolSafe =
        school?.replaceAll(RegExp(r'[%_]'), '').trim() ?? '';
    final rows = await (db.select(db.users)
          ..where((u) {
            var where = u.userType.equals('poet') & u.isDeleted.equals(false);
            if (schoolSafe.isNotEmpty) {
              where = where & u.poeticSchools.like('%$schoolSafe%');
            }
            return where;
          })
          ..orderBy(orderBy)
          ..limit(limit, offset: offset))
        .get();
    return rows.map((r) => r.toModel()).toList();
  }

  Future<void> softDeleteUser(String userId) async {
    await db.transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final existing =
          await (db.select(db.users)..where((u) => u.id.equals(userId)))
              .getSingleOrNull();
      // حساب محلي (local_only): حذف محلي فقط — بلا طابور مزامنة
      final isLocalAccount = existing?.syncStatus == 'local_only';

      await (db.update(db.users)..where((u) => u.id.equals(userId))).write(
        UsersCompanion(
          isDeleted: const Value(true),
          syncStatus: Value(isLocalAccount ? 'local_only' : 'pending'),
        ),
      );
      if (!isLocalAccount) {
        await enqueue(
          entityType: 'user',
          entityId: userId,
          operation: SyncOperation.delete,
          payload: {'id': userId},
          priority: SyncPriority.users,
          userId: userId,
        );
      }
      // ملاحظة: updated_at يُضبط في الاستعلام التالي لتفادي تحذير التحليل
      await (db.update(db.users)..where((u) => u.id.equals(userId)))
          .write(UsersCompanion(updatedAt: Value(now)));
    });
  }
}
