import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'logger_service.dart';

/// أنواع الإشعارات
enum NotificationType {
  like,
  comment,
  follow,
  message,
  mention,
  share,
  system,
}

/// معلومات الإشعار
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

/// خدمة الإشعارات
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final _logger = LoggerService();
  final _messaging = FirebaseMessaging.instance;
  final _firestore = FirebaseFirestore.instance;

  /// قائمة الإشعارات
  final List<AppNotification> _notifications = [];

  /// getter للإشعارات
  List<AppNotification> get notifications => List.from(_notifications);

  /// تهيئة خدمة الإشعارات
  Future<void> initialize() async {
    try {
      // طلب صلاحيات الإشعارات
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      _logger.info(
        '🔔 صلاحيات الإشعارات: ${settings.authorizationStatus.name}',
      );

      // معالجة الإشعارات الأمامية
      FirebaseMessaging.onMessage.listen(_handleForegroundNotification);

      // معالجة الإشعارات عند الضغط عليها
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      // الحصول على FCM Token
      final token = await _messaging.getToken();
      _logger.info('📱 FCM Token: ${token?.substring(0, 20)}...');

      _logger.info('✅ تم تهيئة خدمة الإشعارات');
    } catch (e) {
      _logger.error('❌ خطأ في تهيئة خدمة الإشعارات', e);
    }
  }

  /// معالجة الإشعار في الأمام
  void _handleForegroundNotification(RemoteMessage message) {
    try {
      _logger.info('📬 إشعار جديد من الأمام: ${message.notification?.title}');

      final notification = AppNotification(
        id: message.messageId ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: message.notification?.title ?? '',
        body: message.notification?.body ?? '',
        type: _parseNotificationType(message.data['type']),
        imageUrl: message.notification?.android?.imageUrl ??
            message.notification?.apple?.imageUrl,
        userId: message.data['userId'],
        relatedPoemId: message.data['relatedPoemId'],
        createdAt: DateTime.now(),
        data: message.data,
      );

      _notifications.insert(0, notification);
      _saveNotificationLocally(notification);

      // يمكن إضافة صوت أو اهتزاز هنا
    } catch (e) {
      _logger.error('❌ خطأ في معالجة الإشعار الأمامي', e);
    }
  }

  /// معالجة الضغط على الإشعار
  void _handleNotificationTap(RemoteMessage message) {
    try {
      _logger.info('👆 تم الضغط على الإشعار: ${message.notification?.title}');

      // يمكن إضافة منطق التنقل هنا
      // مثل: Navigator.pushNamed(context, '/poem/${message.data['relatedPoemId']}');

      // وضع علامة قراءة
      markNotificationAsRead(
        message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      );
    } catch (e) {
      _logger.error('❌ خطأ في معالجة الضغط على الإشعار', e);
    }
  }

  /// تحليل نوع الإشعار
  NotificationType _parseNotificationType(String? type) {
    switch (type) {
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

  /// إرسال إشعار محلي (للاختبار)
  Future<void> sendLocalNotification({
    required String title,
    required String body,
    required NotificationType type,
    String? imageUrl,
    String? userId,
    String? relatedPoemId,
  }) async {
    try {
      final notification = AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: body,
        type: type,
        imageUrl: imageUrl,
        userId: userId,
        relatedPoemId: relatedPoemId,
        createdAt: DateTime.now(),
      );

      _notifications.insert(0, notification);
      _saveNotificationLocally(notification);

      _logger.info('✅ تم إرسال إشعار محلي: $title');
    } catch (e) {
      _logger.error('❌ خطأ في إرسال الإشعار المحلي', e);
    }
  }

  /// حفظ الإشعار محليًا
  Future<void> _saveNotificationLocally(AppNotification notification) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notification.id)
          .set(notification.toJson());
    } catch (e) {
      _logger.error('❌ خطأ في حفظ الإشعار محليًا', e);
    }
  }

  /// وضع علامة قراءة على إشعار
  void markNotificationAsRead(String notificationId) {
    try {
      final index = _notifications.indexWhere((n) => n.id == notificationId);

      if (index != -1) {
        _notifications[index] = AppNotification(
          id: _notifications[index].id,
          title: _notifications[index].title,
          body: _notifications[index].body,
          type: _notifications[index].type,
          imageUrl: _notifications[index].imageUrl,
          userId: _notifications[index].userId,
          relatedPoemId: _notifications[index].relatedPoemId,
          createdAt: _notifications[index].createdAt,
          isRead: true,
          data: _notifications[index].data,
        );

        // تحديث في Firestore
        _firestore
            .collection('notifications')
            .doc(notificationId)
            .update({'isRead': true});
      }
    } catch (e) {
      _logger.error('❌ خطأ في وضع علامة قراءة', e);
    }
  }

  /// وضع علامة قراءة على جميع الإشعارات
  Future<void> markAllAsRead() async {
    try {
      for (var notification in _notifications) {
        if (!notification.isRead) {
          markNotificationAsRead(notification.id);
        }
      }

      _logger.info('✅ تم وضع علامة قراءة على جميع الإشعارات');
    } catch (e) {
      _logger.error('❌ خطأ في وضع علامة قراءة على جميع الإشعارات', e);
    }
  }

  /// حذف إشعار
  Future<void> deleteNotification(String notificationId) async {
    try {
      _notifications.removeWhere((n) => n.id == notificationId);

      await _firestore.collection('notifications').doc(notificationId).delete();

      _logger.info('🗑️ تم حذف الإشعار');
    } catch (e) {
      _logger.error('❌ خطأ في حذف الإشعار', e);
    }
  }

  /// حذف جميع الإشعارات
  Future<void> clearAllNotifications() async {
    try {
      for (var notification in _notifications) {
        await _firestore
            .collection('notifications')
            .doc(notification.id)
            .delete();
      }

      _notifications.clear();

      _logger.info('🗑️ تم حذف جميع الإشعارات');
    } catch (e) {
      _logger.error('❌ خطأ في حذف جميع الإشعارات', e);
    }
  }

  /// عدد الإشعارات غير المقروءة
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  /// تحميل الإشعارات من Firestore
  Future<void> loadNotifications(String userId) async {
    try {
      _logger.info('📥 جاري تحميل الإشعارات...');

      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      _notifications.clear();

      for (var doc in snapshot.docs) {
        _notifications.add(AppNotification.fromJson(doc.data()));
      }

      _logger.info('✅ تم تحميل ${_notifications.length} إشعار');
    } catch (e) {
      _logger.error('❌ خطأ في تحميل الإشعارات', e);
    }
  }
}
