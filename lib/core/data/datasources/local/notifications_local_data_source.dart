import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/data/datasources/local/base_local_data_source.dart';

/// مصدر البيانات المحلية للإشعارات (طبقة محلية + FCM عند الوصول)
class NotificationsLocalDataSource extends BaseLocalDataSource {
  NotificationsLocalDataSource(super.db);

  Stream<List<NotificationEntity>> watch(String userId) {
    return (db.select(db.notifications)
          ..where((n) => n.recipientId.equals(userId))
          ..orderBy([(n) => OrderingTerm.desc(n.createdAt)]))
        .watch();
  }

  Future<void> upsertFromPull(List<NotificationEntity> items) async {
    for (final item in items) {
      await db.into(db.notifications).insertOnConflictUpdate(item);
    }
  }

  /// إشعار وصل من الخارج (FCM) — يُخزَّن محليًا فقط.
  /// الإشعارات server-authored: لا طابور رفع (موثق في DATABASE_ARCHITECTURE).
  Future<void> insertLocal(NotificationEntity item) async {
    await db.into(db.notifications).insertOnConflictUpdate(item);
  }

  Future<void> markRead(String notificationId) async {
    await (db.update(db.notifications)
          ..where((n) => n.id.equals(notificationId)))
        .write(const NotificationsCompanion(isRead: Value(true)));
    // حالة القراءة لا تُرفع كعملية مستقلة — تُوحَّد عند السحب القادم
  }

  Future<void> markAllRead(String userId) async {
    await (db.update(db.notifications)
          ..where((n) => n.recipientId.equals(userId)))
        .write(const NotificationsCompanion(isRead: Value(true)));
  }

  Future<void> delete(String notificationId) async {
    await (db.delete(db.notifications)
          ..where((n) => n.id.equals(notificationId)))
        .go();
  }

  Future<void> clearAll(String userId) async {
    await (db.delete(db.notifications)
          ..where((n) => n.recipientId.equals(userId)))
        .go();
  }

  /// كل إشعارات المستخدم مرة واحدة (للعرض المؤقت في خدمة الإشعارات)
  Future<List<NotificationEntity>> getAll(String userId) {
    return (db.select(db.notifications)
          ..where((n) => n.recipientId.equals(userId))
          ..orderBy([(n) => OrderingTerm.desc(n.createdAt)]))
        .get();
  }

  Future<int> unreadCount(String userId) async {
    final count = db.notifications.id.count();
    final q = db.selectOnly(db.notifications)
      ..addColumns([count])
      ..where(db.notifications.recipientId.equals(userId) &
          db.notifications.isRead.equals(false));
    final row = await q.getSingle();
    return row.read(count) ?? 0;
  }
}
