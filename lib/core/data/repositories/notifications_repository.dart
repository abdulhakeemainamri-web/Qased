import 'package:qased/core/data/datasources/local/notifications_local_data_source.dart';
import 'package:qased/core/data/datasources/remote/remote_data_sources.dart';
import 'package:qased/core/data/repositories/base_repository.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/services/connectivity_service.dart';

/// مستودع الإشعارات: قراءة محلية + سحب من السحابة.
/// الإشعارات server-authored — لا طابور رفع (موثق).
class NotificationsRepository extends BaseRepository {
  NotificationsRepository({
    required super.db,
    required super.sync,
    required this.local,
    required this.remote,
    required this.connectivity,
  });

  final NotificationsLocalDataSource local;
  final NotificationsRemoteDataSource remote;
  final ConnectivityService connectivity;

  Stream<List<NotificationEntity>> watch() {
    final uid = currentUserId;
    if (uid == null) return const Stream.empty();
    return local.watch(uid);
  }

  Future<int> unreadCount() async {
    final uid = currentUserId;
    if (uid == null) return 0;
    return local.unreadCount(uid);
  }

  /// سحب الإشعارات من السحابة عند التوفر
  Future<void> refresh() async {
    final uid = currentUserId;
    if (uid == null || !connectivity.isOnline) return;
    try {
      final items = await remote.getNotifications(uid);
      final entities = items
          .map((n) => NotificationEntity(
                id: n.id,
                recipientId: n.recipientId,
                senderId: n.senderId,
                notificationType: n.type,
                referenceId: n.referenceId,
                title: n.title,
                body: n.body,
                content: n.content,
                isRead: n.isRead,
                createdAt: n.createdAt.millisecondsSinceEpoch,
                syncStatus: 'synced',
              ))
          .toList();
      await local.upsertFromPull(entities);
    } catch (_) {}
  }

  /// إشعار وصل عبر FCM — يُخزَّن محليًا فورًا
  /// كل إشعارات المستخدم الحالي مرة واحدة (للعرض المؤقت — خدمة الإشعارات)
  Future<List<NotificationEntity>> getAll() async {
    final uid = currentUserId;
    if (uid == null) return const [];
    return local.getAll(uid);
  }

  Future<void> insertLocal(NotificationEntity item) => local.insertLocal(item);

  Future<void> markRead(String notificationId) =>
      local.markRead(notificationId);

  Future<void> markAllRead() async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.markAllRead(uid);
  }

  Future<void> delete(String notificationId) => local.delete(notificationId);

  Future<void> clearAll() async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.clearAll(uid);
  }
}
