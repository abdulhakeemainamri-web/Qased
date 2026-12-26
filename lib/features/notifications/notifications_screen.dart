import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/notification_service.dart';
import '../../core/providers/auth_provider.dart';
import 'package:qased/core/services/app_logger.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late NotificationService _notificationService;
  List<AppNotification> notifications = [];
  int unreadCount = 0;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _notificationService = NotificationService();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      setState(() => _isLoading = true);
      
      final authProvider = context.read<AuthProvider>();
      if (authProvider.currentUser == null) {
        setState(() {
          _errorMessage = 'يجب تسجيل الدخول أولاً';
          _isLoading = false;
        });
        return;
      }

      // سحب من السحابة عند الإتاحة + قراءة SQLite (المصدر الموثّق)
      await _notificationService
          .loadNotifications(authProvider.currentUser!.id);
      final allNotifications = _notificationService.notifications;
      
      setState(() {
        notifications = allNotifications;
        unreadCount = notifications.where((n) => !n.isRead).length;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'خطأ في تحميل الإشعارات: $e';
        _isLoading = false;
      });
      AppLogger.info('❌ Error loading notifications: $e');
    }
  }

  void _markAsRead(AppNotification notification) {
    _notificationService.markNotificationAsRead(notification.id);
    setState(() {
      unreadCount = notifications.where((n) => !n.isRead).length;
    });
  }

  void _markAllAsRead() {
    for (final notification in notifications) {
      if (!notification.isRead) {
        _notificationService.markNotificationAsRead(notification.id);
      }
    }
    setState(() {
      unreadCount = 0;
    });
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.like:
        return Icons.favorite;
      case NotificationType.comment:
        return Icons.comment;
      case NotificationType.follow:
        return Icons.person_add;
      case NotificationType.mention:
        return Icons.alternate_email;
      case NotificationType.share:
        return Icons.share;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.like:
        return Colors.red;
      case NotificationType.comment:
        return Colors.blue;
      case NotificationType.follow:
        return AppColors.primary;
      case NotificationType.mention:
        return Colors.purple;
      case NotificationType.share:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark ? Color(0xFF0F0F1E) : AppColors.background,
        body: const Center(
          child: CircularProgressIndicator.adaptive(),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: isDark ? Color(0xFF0F0F1E) : AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 80, color: Colors.red[400]),
              const SizedBox(height: 20),
              Text(
                _errorMessage ?? 'خطأ غير معروف',
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loadNotifications,
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? Color(0xFF0F0F1E) : AppColors.background,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              pinned: true,
              backgroundColor: AppColors.primary,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                  ),
                  child: Center(
                    child: FadeInDown(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.notifications,
                                size: 32,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'الإشعارات',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (unreadCount > 0) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '$unreadCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            if (unreadCount > 0)
              SliverToBoxAdapter(
                child: FadeInDown(
                  delay: const Duration(milliseconds: 100),
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    child: ElevatedButton.icon(
                      onPressed: _markAllAsRead,
                      icon: const Icon(Icons.done_all),
                      label: const Text('تحديد الكل كمقروء'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: AppColors.primary),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            if (notifications.isEmpty)
              SliverFillRemaining(
                child: _buildEmptyState(),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final notification = notifications[index];
                    return FadeInUp(
                      delay: Duration(milliseconds: 50 * index),
                      child: _buildNotificationItem(notification),
                    );
                  },
                  childCount: notifications.length,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem(AppNotification notification) {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return InkWell(
          onTap: () => _markAsRead(notification),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: notification.isRead
                  ? (isDark ? Color(0xFF1E1E2E) : Colors.white)
                  : AppColors.primary.withValues(alpha: isDark ? 0.1 : 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: notification.isRead
                    ? (isDark ? Colors.grey[700]! : Colors.grey.withValues(alpha: 0.2))
                    : AppColors.primary.withValues(alpha: 0.3),
                width: notification.isRead ? 1 : 2,
              ),
              boxShadow: [
                if (!notification.isRead) AppColors.cardShadow,
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    if (notification.imageUrl != null)
                      CircleAvatar(
                        radius: 28,
                        backgroundImage: NetworkImage(notification.imageUrl!),
                      )
                    else
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                        child: Icon(
                          Icons.person,
                          color: AppColors.primary,
                        ),
                      ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: _getNotificationColor(notification.type),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          _getNotificationIcon(notification.type),
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 15,
                                  color: isDark ? Colors.white : AppColors.textDark,
                                  height: 1.5,
                                ),
                                children: [
                                  TextSpan(
                                    text: notification.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(text: '\n${notification.body}'),
                                ],
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        timeago.format(notification.createdAt, locale: 'ar'),
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.grey[500] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
        },
      );
  }

  Widget _buildEmptyState() {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeIn(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    gradient: isDark ? AppColors.darkPoeticGradient : AppColors.poeticGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_off,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: Text(
                  'لا توجد إشعارات',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FadeInUp(
                delay: const Duration(milliseconds: 300),
                child: Text(
                  'سنخبرك عندما يحدث شيء جديد',
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
        );
      }
    );
  }
}
