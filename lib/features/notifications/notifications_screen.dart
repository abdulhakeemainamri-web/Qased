import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:provider/provider.dart';
import '../../core/theme/app_semantic_colors.dart';
import '../../core/services/notification_service.dart';
import '../../core/navigation/profile_navigation.dart';
import '../../core/data/di/service_locator.dart';
import '../../core/models/poem_source.dart';
import '../poem_details/poem_details_screen.dart';
import '../../core/providers/auth_provider.dart';
import 'package:qased/core/widgets/user_avatar.dart';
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

  /// النقر على الإشعار يحدده كمقروء **وينتقل لهدفه**:
  /// follow ⇒ الملف الشخصي للمرسل؛ like/comment ⇒ تفاصيل القصيدة المرتبطة.
  void _handleTap(AppNotification notification) {
    _markAsRead(notification);
    if (notification.type == NotificationType.follow &&
        notification.userId != null &&
        notification.userId!.isNotEmpty) {
      openProfile(context, notification.userId!);
      return;
    }
    final poemId = notification.relatedPoemId;
    if ((notification.type == NotificationType.like ||
            notification.type == NotificationType.comment ||
            notification.type == NotificationType.mention ||
            notification.type == NotificationType.share) &&
        poemId != null &&
        poemId.isNotEmpty) {
      _openPoem(poemId);
    }
  }

  Future<void> _openPoem(String poemId) async {
    try {
      final poem = await ServiceLocator.instance.poemsRepository.getPoem(poemId);
      if (!mounted) return;
      if (poem == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('القصيدة لم تعد متاحة')),
        );
        return;
      }
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PoemDetailsScreen(poem: PoemModelSource(poem)),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح القصيدة — تحقق من الاتصال')),
      );
    }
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
    final semantic = context.semanticColors;
    switch (type) {
      case NotificationType.like:
        return semantic.like;
      case NotificationType.comment:
        return semantic.commentAction;
      case NotificationType.follow:
        return semantic.brandText;
      case NotificationType.mention:
        return Theme.of(context).colorScheme.tertiary;
      case NotificationType.share:
        return semantic.share;
      default:
        return semantic.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {

    if (_isLoading) {
      return Scaffold(
        body: const Center(
          child: CircularProgressIndicator.adaptive(),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 80, color: context.errorColor),
              const SizedBox(height: 20),
              Text(
                _errorMessage ?? 'خطأ غير معروف',
                style: TextStyle(
                  color: context.primaryText,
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
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              pinned: true,
              backgroundColor: context.brandTextColor,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: context.brandGradient,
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
                              Icon(
                                Icons.notifications,
                                size: 32,
                                color: context.brandOnGradientColor,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'الإشعارات',
                                style: TextStyle(
                                  color: context.brandOnGradientColor,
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
                                    color: Theme.of(context).colorScheme.errorContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '$unreadCount',
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.onErrorContainer,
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
                        backgroundColor: context.cardSurfaceColor,
                        foregroundColor: context.brandTextColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: context.brandTextColor),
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
        return InkWell(
          onTap: () => _handleTap(notification),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: notification.isRead
                  ? context.cardSurfaceColor
                  : context.brandContainerColor.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: notification.isRead
                    ? context.borderSubtleColor
                    : context.brandTextColor.withValues(alpha: 0.35),
                width: notification.isRead ? 1 : 2,
              ),
              boxShadow: [
                if (!notification.isRead) context.cardShadow,
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    if (notification.imageUrl != null)
                      UserAvatar(
                        radius: 28,
                        imageRef: notification.imageUrl,
                        name: notification.title,
                        userId: notification.userId,
                      )
                    else
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: context.brandContainerColor,
                        child: Icon(
                          Icons.person,
                          color: context.onBrandContainerColor,
                        ),
                      ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: _getNotificationColor(notification.type)
                              .withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(color: context.cardSurfaceColor, width: 2),
                        ),
                        child: Icon(
                          _getNotificationIcon(notification.type),
                          size: 12,
                          color: _getNotificationColor(notification.type),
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
                                  color: context.primaryText,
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
                                color: context.brandTextColor,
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
                          color: context.secondaryText,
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
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeIn(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    gradient: context.poetryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_off,
                    size: 80,
                    color: context.brandTextColor,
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
                    color: context.primaryText,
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
                    color: context.secondaryText,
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
