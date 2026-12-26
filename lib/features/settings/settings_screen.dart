import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../../core/theme/app_colors.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/widgets/app_logo.dart';

/// صفحة الإعدادات
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final settingsProvider = context.read<SettingsProvider>();
      
      if (authProvider.currentUser != null) {
        settingsProvider.loadCloudSettings(authProvider.currentUser!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text(
            'الإعدادات',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Consumer2<ThemeProvider, SettingsProvider>(
          builder: (context, themeProvider, settingsProvider, child) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // قسم المظهر
                FadeInUp(
                  duration: const Duration(milliseconds: 300),
                  child: _buildSectionTitle('المظهر', Icons.palette_outlined),
                ),
                const SizedBox(height: 12),

                // خيار الوضع الليلي
                FadeInUp(
                  duration: const Duration(milliseconds: 400),
                  child: _buildSettingCard(
                    icon: Icons.dark_mode_rounded,
                    title: 'الوضع الليلي',
                    subtitle: 'تفعيل أو إلغاء الوضع الليلي',
                    trailing: Transform.scale(
                      scale: 1.2,
                      child: Switch(
                        value: themeProvider.isDarkMode,
                        onChanged: (value) async {
                          await themeProvider.setDarkMode(value);
                          await settingsProvider.setDarkMode(value);
                          HapticFeedback.mediumImpact();
                        },
                        activeColor: AppColors.primaryGold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // خيار الوضع التلقائي
                FadeInUp(
                  duration: const Duration(milliseconds: 500),
                  child: _buildSettingCard(
                    icon: Icons.brightness_auto_rounded,
                    title: 'الوضع التلقائي',
                    subtitle: 'اتبع إعدادات النظام',
                    onTap: () {
                      themeProvider.setAutoTheme();
                      HapticFeedback.lightImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم تفعيل الوضع التلقائي'),
                          duration: Duration(milliseconds: 2000),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 32),

                // قسم الإشعارات
                FadeInUp(
                  duration: const Duration(milliseconds: 600),
                  child: _buildSectionTitle(
                      'الإشعارات', Icons.notifications_outlined),
                ),
                const SizedBox(height: 12),

                // إشعارات التعليقات
                FadeInUp(
                  duration: const Duration(milliseconds: 700),
                  child: _buildSettingCard(
                    icon: Icons.comment_outlined,
                    title: 'إشعارات التعليقات',
                    subtitle: 'تنبيهات عن التعليقات الجديدة',
                    trailing: Switch(
                      value: settingsProvider.notificationsComments,
                      onChanged: (value) async {
                        await settingsProvider.setNotificationComments(value);
                        HapticFeedback.mediumImpact();
                      },
                      activeColor: AppColors.primaryGold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // إشعارات الإعجابات
                FadeInUp(
                  duration: const Duration(milliseconds: 800),
                  child: _buildSettingCard(
                    icon: Icons.favorite_outline_rounded,
                    title: 'إشعارات الإعجابات',
                    subtitle: 'تنبيهات عن الإعجابات الجديدة',
                    trailing: Switch(
                      value: settingsProvider.notificationsLikes,
                      onChanged: (value) async {
                        await settingsProvider.setNotificationLikes(value);
                        HapticFeedback.mediumImpact();
                      },
                      activeColor: AppColors.primaryGold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // إشعارات المتابعين
                FadeInUp(
                  duration: const Duration(milliseconds: 900),
                  child: _buildSettingCard(
                    icon: Icons.people_outline_rounded,
                    title: 'إشعارات المتابعين',
                    subtitle: 'تنبيهات عن المتابعين الجدد',
                    trailing: Switch(
                      value: settingsProvider.notificationsFollows,
                      onChanged: (value) async {
                        await settingsProvider.setNotificationFollows(value);
                        HapticFeedback.mediumImpact();
                      },
                      activeColor: AppColors.primaryGold,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // قسم الخصوصية
                FadeInUp(
                  duration: const Duration(milliseconds: 1000),
                  child: _buildSectionTitle(
                      'الخصوصية والأمان', Icons.security_rounded),
                ),
                const SizedBox(height: 12),

                // ملف شخصي عام
                FadeInUp(
                  duration: const Duration(milliseconds: 1100),
                  child: _buildSettingCard(
                    icon: Icons.visibility_rounded,
                    title: 'ملف شخصي عام',
                    subtitle: 'السماح للآخرين برؤية ملفك',
                    trailing: Switch(
                      value: settingsProvider.isProfilePublic,
                      onChanged: (value) async {
                        await settingsProvider.setProfilePublic(value);
                        HapticFeedback.mediumImpact();
                      },
                      activeColor: AppColors.primaryGold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // عرض البريد الإلكتروني
                FadeInUp(
                  duration: const Duration(milliseconds: 1200),
                  child: _buildSettingCard(
                    icon: Icons.email_rounded,
                    title: 'عرض البريد الإلكتروني',
                    subtitle: 'إظهار بريدك الإلكتروني في الملف',
                    trailing: Switch(
                      value: settingsProvider.showEmail,
                      onChanged: (value) async {
                        await settingsProvider.setShowEmail(value);
                        HapticFeedback.mediumImpact();
                      },
                      activeColor: AppColors.primaryGold,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // قسم التطبيق
                FadeInUp(
                  duration: const Duration(milliseconds: 1300),
                  child: _buildSectionTitle(
                      'عن التطبيق', Icons.info_outline_rounded),
                ),
                const SizedBox(height: 12),

                // الإصدار
                FadeInUp(
                  duration: const Duration(milliseconds: 1400),
                  child: _buildSettingCard(
                    icon: Icons.apps_rounded,
                    title: 'إصدار التطبيق',
                    subtitle: 'v1.0.0',
                  ),
                ),
                const SizedBox(height: 12),

                // معلومات التطبيق
                FadeInUp(
                  duration: const Duration(milliseconds: 1450),
                  child: _buildSettingCard(
                    icon: Icons.auto_stories_outlined,
                    title: 'معلومات التطبيق',
                    subtitle: 'اتحاد الشعراء — منصة الشعراء العرب',
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _showAboutAppDialog(context);
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // سياسة الخصوصية
                FadeInUp(
                  duration: const Duration(milliseconds: 1500),
                  child: _buildSettingCard(
                    icon: Icons.description_outlined,
                    title: 'سياسة الخصوصية',
                    subtitle: 'اقرأ سياسة خصوصيتنا',
                    onTap: () {
                      HapticFeedback.lightImpact();
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // شروط الخدمة
                FadeInUp(
                  duration: const Duration(milliseconds: 1600),
                  child: _buildSettingCard(
                    icon: Icons.note_rounded,
                    title: 'شروط الخدمة',
                    subtitle: 'اقرأ شروط الخدمة',
                    onTap: () {
                      HapticFeedback.lightImpact();
                    },
                  ),
                ),

                const SizedBox(height: 32),

                // قسم الحساب
                FadeInUp(
                  duration: const Duration(milliseconds: 1700),
                  child: _buildSectionTitle(
                      'الحساب', Icons.account_circle_outlined),
                ),
                const SizedBox(height: 12),

                // تسجيل الخروج
                FadeInUp(
                  duration: const Duration(milliseconds: 1800),
                  child: _buildLogoutButton(context),
                ),

                const SizedBox(height: 32),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showAboutAppDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            AppLogo(
              size: 88,
              onDarkBackground: isDark,
            ),
            const SizedBox(height: 16),
            Text(
              'اتحاد الشعراء',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.primaryGold : AppColors.neutralBrown,
                fontFamily: 'Amiri',
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'منصة الشعراء العرب — الإصدار 1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'منصة أدبية وثقافية تجمع الشعراء والمهتمين بالشعر العربي الفصيح والنبطي.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'Cairo',
                height: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'إغلاق',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primaryGold,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.titleMedium?.color,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.cardBackgroundDark
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.grey.shade800
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 
              Theme.of(context).brightness == Brightness.dark ? 0.2 : 0.05,
            ),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGold.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.primaryGold,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.titleMedium?.color,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            HapticFeedback.mediumImpact();
            _showLogoutDialog(context);
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تسجيل الخروج',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'سيتم حذف بيانات الدخول',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'تسجيل الخروج',
          style: TextStyle(fontFamily: 'Cairo'),
        ),
        content: const Text(
          'هل تريد فعلاً تسجيل الخروج؟',
          style: TextStyle(fontFamily: 'Cairo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'إلغاء',
              style: TextStyle(fontFamily: 'Cairo', color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final authProvider = context.read<AuthProvider>();
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/auth',
                  (route) => false,
                );
              }
            },
            child: const Text(
              'تسجيل الخروج',
              style: TextStyle(fontFamily: 'Cairo', color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
