import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/database/database_constants.dart';
import 'package:qased/core/data/datasources/local/base_local_data_source.dart';

/// مصدر البيانات المحلية لإعدادات المستخدم (key-value مع مزامنة)
class SettingsLocalDataSource extends BaseLocalDataSource {
  SettingsLocalDataSource(super.db);

  Future<Map<String, String>> getSettings(String userId) async {
    final rows = await (db.select(db.userSettings)
          ..where((s) => s.userId.equals(userId)))
        .get();
    return {for (final r in rows) r.key: r.value};
  }

  Stream<Map<String, String>> watchSettings(String userId) {
    return (db.select(db.userSettings)
          ..where((s) => s.userId.equals(userId)))
        .watch()
        .map((rows) => {for (final r in rows) r.key: r.value});
  }

  /// إعداد واحد: محلي فورًا + طابور مزامنة
  Future<void> putSetting(String userId, String key, String value) async {
    await db.transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.into(db.userSettings).insertOnConflictUpdate(
            UserSettingsCompanion(
              userId: Value(userId),
              key: Value(key),
              value: Value(value),
              updatedAt: Value(now),
              syncStatus: const Value('pending'),
            ),
          );
      await enqueue(
        entityType: 'settings',
        entityId: '$userId:$key',
        operation: SyncOperation.update,
        payload: {'userId': userId, 'key': key, 'value': value},
        priority: SyncPriority.settings,
        userId: userId,
      );
    });
  }

  /// دفعة إعدادات من الخادم (أو حفظ جماعي محلي)
  Future<void> putAll(String userId, Map<String, String> settings,
      {bool fromPull = false}) async {
    await db.transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      for (final entry in settings.entries) {
        await db.into(db.userSettings).insertOnConflictUpdate(
              UserSettingsCompanion(
                userId: Value(userId),
                key: Value(entry.key),
                value: Value(entry.value),
                updatedAt: Value(now),
                syncStatus: Value(fromPull ? 'synced' : 'pending'),
              ),
            );
      }
      if (!fromPull) {
        await enqueue(
          entityType: 'settings',
          entityId: '$userId:*',
          operation: SyncOperation.update,
          payload: {'userId': userId, 'all': settings},
          priority: SyncPriority.settings,
          userId: userId,
        );
      }
    });
  }
}
