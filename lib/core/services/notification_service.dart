import 'package:qased/core/data/di/service_locator.dart';
import 'package:qased/core/database/app_database.dart';
import 'logger_service.dart';

enum NotificationType {
  like,
  comment,
  follow,
  message,
  mention,
  share,
  system,
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final String? imageUrl;
  final String? userId; // معرّف المستخدم الذي أرسل الإشعار
  final String? relatedPoemId; // معرّف القصيدة المتعلقة
  final DateTime createdAt;
  final bool isRead;
  final Map<String, dynamic>? data;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.imageUrl,
    this.userId,
    this.relatedPoemId,
    required this.createdAt,
    this.isRead = false,
    this.data,
  });

  /// تحويل إلى JSON للحفظ
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type.toString(),
        'imageUrl': imageUrl,
        'userId': userId,
        'relatedPoemId': relatedPoemId,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
        'data': data,
      };

  /// إنشاء من JSON
  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      type: _parseNotificationType(json['type']),
      imageUrl: json['imageUrl'],
      userId: json['userId'],
      relatedPoemId: json['relatedPoemId'],
      createdAt: json['createdAt'] is DateTime
          ? json['createdAt']
          : DateTime.parse(
              json['createdAt'] ?? DateTime.now().toIso8601String()),
      isRead: json['isRead'] ?? false,
      data: json['data'],
    );
  }

  static NotificationType _parseNotificationType(String? typeStr) {
    switch (typeStr) {
      case 'NotificationType.like':
        return NotificationType.like;
      case 'NotificationType.comment':
        return NotificationType.comment;
      case 'NotificationType.follow':
        return NotificationType.follow;
      case 'NotificationType.message':
        return NotificationType.message;
      case 'NotificationType.mention':
        return NotificationType.mention;
      case 'NotificationType.share':
        return NotificationType.share;
      default:
        return NotificationType.system;
    }
  }
}

/// خدمة الإشعارات — **داخل التطبيق فقط** (حُذف FCM نهائيًا — قرار صريح:
/// Supabase لا يملك خدمة دفع، والإشعارات تُدار من جدول `notifications`).
///
/// المصدر الوحيد: SQLite عبر [NotificationsRepository] —
/// `loadNotifications` يسحب من السحابة عند الإتاحة (repo.refresh يبتلع
/// أخطاء البوابة) ثم يقرأ محليًا دائمًا. لا Firestore، لا اتصال إلزامي.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final _logger = LoggerService();

  /// قائمة الإشعارات (ذاكرة عرض — تُملأ من SQLite)
  final List<AppNotification> _notifications = [];

  /// getter للإشعارات
  List<AppNotification> get notifications => List.from(_notifications);

  /// تهيئة خدمة الإشعارات — بلا دفع خارجي بعد حذف FCM
  Future<void> initialize() async {
    _logger.info('✅ تهيئة خدمة الإشعارات (داخل التطبيق فقط — بلا FCM)');
  }

  /// تحميل: سحب من Supabase عند الإتاحة + قراءة SQLite (الموثّق هنا)
  Future<void> loadNotifications(String userId) async {
    try {
      final repo = ServiceLocator.instance.notificationsRepository;
      await repo.refresh(); // لا يرمي أبدًا (يعمل محليًا عند غياب البوابة)
      final rows = await repo.getAll();
      _notifications.clear();
      for (final row in rows) {
        _notifications.add(await _enrichSenderAvatar(_fromEntity(row)));
      }
      _logger.info('📥 تم تحميل ${_notifications.length} إشعار');
    } catch (e) {
      _logger.error('❌ خطأ في تحميل الإشعارات', e);
    }
  }

  /// ترطيب صورة المُرسِل من المخزّن المحلي (SQLite) — لا استدعاء سحابي لكل
  /// إشعار؛ إن غاب المستخدم يُعرض الأيقونة بدل صورة مزروعة.
  Future<AppNotification> _enrichSenderAvatar(AppNotification n) async {
    if (n.imageUrl != null) return n;
    final senderId = n.userId;
    if (senderId == null || senderId.isEmpty) return n;
    try {
      final user =
          await ServiceLocator.instance.usersRepository.getUser(senderId);
      final avatar = user?.getValidAvatarUrl() ?? '';
      if (avatar.isEmpty) return n;
      return AppNotification(
        id: n.id,
        title: n.title,
        body: n.body,
        type: n.type,
        imageUrl: avatar,
        userId: n.userId,
        relatedPoemId: n.relatedPoemId,
        createdAt: n.createdAt,
        isRead: n.isRead,
        data: n.data,
      );
    } catch (_) {
      return n; // فشل صامت — العرض بالثبات
    }
  }

  /// تعليم إشعار كمقروء — محلي فورًا (SQLite) + تحديث الذاكرة
  void markNotificationAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index >= 0 && !_notifications[index].isRead) {
      final old = _notifications[index];
      _notifications[index] = AppNotification(
        id: old.id,
        title: old.title,
        body: old.body,
        type: old.type,
        imageUrl: old.imageUrl,
        userId: old.userId,
        relatedPoemId: old.relatedPoemId,
        createdAt: old.createdAt,
        isRead: true,
        data: old.data,
      );
    }
    ServiceLocator.instance.notificationsRepository.markRead(notificationId);
  }

  /// تعليم الكل كمقروء
  Future<void> markAllAsRead() async {
    for (var i = 0; i < _notifications.length; i++) {
      final n = _notifications[i];
      if (!n.isRead) {
        _notifications[i] = AppNotification(
          id: n.id,
          title: n.title,
          body: n.body,
          type: n.type,
          imageUrl: n.imageUrl,
          userId: n.userId,
          relatedPoemId: n.relatedPoemId,
          createdAt: n.createdAt,
          isRead: true,
          data: n.data,
        );
      }
    }
    await ServiceLocator.instance.notificationsRepository.markAllRead();
  }

  /// حذف إشعار (محلي)
  Future<void> deleteNotification(String notificationId) async {
    _notifications.removeWhere((n) => n.id == notificationId);
    await ServiceLocator.instance.notificationsRepository.delete(notificationId);
  }

  /// مسح كل الإشعارات (محلي)
  Future<void> clearAllNotifications() async {
    _notifications.clear();
    await ServiceLocator.instance.notificationsRepository.clearAll();
  }

  /// صف SQLite → نموذج العرض
  AppNotification _fromEntity(NotificationEntity e) => AppNotification(
        id: e.id,
        title: e.title,
        body: e.body,
        type: _typeFromDb(e.notificationType),
        imageUrl: null, // لا عمود صورة في الجدول — content يحمل النص
        userId: e.senderId,
        relatedPoemId: e.referenceId,
        createdAt: DateTime.fromMillisecondsSinceEpoch(e.createdAt),
        isRead: e.isRead,
        data: e.content == null ? null : {'content': e.content},
      );

  /// 'like' | 'comment' | ... (نفس قيد SQL)
  static NotificationType _typeFromDb(String v) {
    switch (v) {
      case 'like':
        return NotificationType.like;
      case 'comment':
        return NotificationType.comment;
      case 'follow':
        return NotificationType.follow;
      case 'message':
        return NotificationType.message;
      case 'mention':
        return NotificationType.mention;
      case 'share':
        return NotificationType.share;
      default:
        return NotificationType.system;
    }
  }
}
