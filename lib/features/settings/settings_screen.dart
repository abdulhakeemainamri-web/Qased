import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../../core/theme/app_semantic_colors.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/services/video_autoplay_service.dart';
import '../downloads/downloads_screen.dart';

/// صفحة الإعدادات
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ThemeProvider? _themeProvider;
  SettingsProvider? _settingsProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final settingsProvider = context.read<SettingsProvider>();
      final themeProvider = context.read<ThemeProvider>();
      _settingsProvider = settingsProvider;
      _themeProvider = themeProvider;
      settingsProvider.addListener(_syncThemeFromSettings);

      if (authProvider.currentUser != null) {
        settingsProvider.loadCloudSettings(authProvider.currentUser!.id);
      }
    });
  }

  @override
  void dispose() {
    _settingsProvider?.removeListener(_syncThemeFromSettings);
    super.dispose();
  }

  void _syncThemeFromSettings() {
    final settingsProvider = _settingsProvider;
    final themeProvider = _themeProvider;
    if (!mounted || settingsProvider == null || themeProvider == null) return;
    final target = switch (settingsProvider.themeMode) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    if (themeProvider.themeMode != target) {
      themeProvider.setThemeMode(target);
    }
  }

  String _themeModeName(ThemeMode mode) => switch (mode) {
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
        ThemeMode.light => 'light',
      };

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'الإعدادات',
            style: Theme.of(context).appBarTheme.titleTextStyle,
          ),
          centerTitle: true,
          elevation: 0,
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

                // اختيار المظهر: فاتح / داكن / تلقائي (النظام)
                FadeInUp(
                  duration: const Duration(milliseconds: 400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSettingCard(
                        icon: Icons.palette_outlined,
                        title: 'وضع العرض',
                        subtitle: 'فاتح، داكن، أو اتباع إعدادات النظام',
                        trailing: Icon(
                          themeProvider.isSystemTheme
                              ? Icons.brightness_auto_rounded
                              : themeProvider.isDarkMode
                                  ? Icons.dark_mode_rounded
                                  : Icons.light_mode_rounded,
                          color: context.brandTextColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<ThemeMode>(
                        showSelectedIcon: true,
                        segments: const [
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_rounded, size: 18),
                            label: Text('فاتح'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_rounded, size: 18),
                            label: Text('داكن'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_rounded, size: 18),
                            label: Text('تلقائي'),
                          ),
                        ],
                        selected: {themeProvider.themeMode},
                        onSelectionChanged: (selection) async {
                          final mode = selection.first;
                          await themeProvider.setThemeMode(mode);
                          await settingsProvider.setThemeMode(
                            _themeModeName(mode),
                          );
                          HapticFeedback.mediumImpact();
                        },
                      ),
                    ],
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
                                          ),
                  ),
                ),

                const SizedBox(height: 32),

                // قسم الوسائط
                FadeInUp(
                  duration: const Duration(milliseconds: 1250),
                  child: _buildSectionTitle(
                      'الوسائط', Icons.play_circle_outline_rounded),
                ),
                const SizedBox(height: 12),
                FadeInUp(
                  duration: const Duration(milliseconds: 1290),
                  child: _buildAutoplayCard(),
                ),
                const SizedBox(height: 12),
                FadeInUp(
                  duration: const Duration(milliseconds: 1310),
                  child: _buildSettingCard(
                    icon: Icons.download_rounded,
                    title: 'التنزيلات',
                    subtitle: 'الفيديوهات المنزّلة لمشاهدتها دون إنترنت',
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DownloadsScreen(),
                        ),
                      );
                    },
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
    showDialog(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final semantic = dialogContext.semanticColors;
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              AppLogo(
                size: 88,
                onDarkBackground: dialogContext.isDarkContent,
              ),
              const SizedBox(height: 16),
              Text(
                'اتحاد الشعراء',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: semantic.brandText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'منصة الشعراء العرب — الإصدار 1.0.0',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: semantic.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'منصة أدبية وثقافية تجمع الشعراء والمهتمين بالشعر العربي الفصيح والنبطي.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: semantic.textSecondary,
                  height: 1.6,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAutoplayCard() {
    return StatefulBuilder(
      builder: (context, setLocalState) {
        return FutureBuilder<String>(
          future: VideoAutoplayService.instance.current(),
          builder: (context, snapshot) {
            final policy =
                snapshot.data ?? VideoAutoplayService.defaultPolicy;
            final subtitle = policy == VideoAutoplayService.online
                ? 'يعمل أول فيديو في التغذية تلقائيًا عند توفر الاتصال'
                : policy == VideoAutoplayService.wifi
                    ? 'يعمل أول فيديو في التغذية تلقائيًا على Wi-Fi فقط'
                    : 'معطلة — الفيديو لا يبدأ إلا بنقرك';
            return _buildSettingCard(
              icon: Icons.smart_display_outlined,
              title: 'التشغيل التلقائي للفيديو',
              subtitle: subtitle,
              onTap: () => _showAutoplayDialog(context, policy, setLocalState),
            );
          },
        );
      },
    );
  }

  Future<void> _showAutoplayDialog(
    BuildContext context,
    String currentPolicy,
    void Function(void Function()) setLocalState,
  ) async {
    final semantic = context.semanticColors;
    var selected = currentPolicy;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: semantic.cardSurface,
          title: Text(
            'التشغيل التلقائي للفيديو',
            style: TextStyle(color: semantic.textPrimary, fontSize: 17),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RadioListTile<String>(
                value: VideoAutoplayService.disabled,
                groupValue: selected,
                onChanged: (v) => setDialogState(() => selected = v!),
                title: const Text('معطلة (افتراضي)'),
                subtitle: const Text('لا يستهلك الفيديو بيانات دون نقر'),
                activeColor: semantic.brand,
              ),
              RadioListTile<String>(
                value: VideoAutoplayService.online,
                groupValue: selected,
                onChanged: (v) => setDialogState(() => selected = v!),
                title: const Text('عند توفر الاتصال'),
                subtitle: const Text('يبدأ أول فيديو في التغذية تلقائيًا'),
                activeColor: semantic.brand,
              ),
              RadioListTile<String>(
                value: VideoAutoplayService.wifi,
                groupValue: selected,
                onChanged: (v) => setDialogState(() => selected = v!),
                title: const Text('عند Wi-Fi فقط'),
                subtitle: const Text('يبدأ أول فيديو فقط على Wi-Fi — لا يستهلك باقة الجوال'),
                activeColor: semantic.brand,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () async {
                await VideoAutoplayService.instance.set(selected);
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                setLocalState(() {});
                HapticFeedback.selectionClick();
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: semantic.brandText, size: 20),
          const SizedBox(width: 12),
          Text(title, style: theme.textTheme.titleMedium),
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
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final radius = BorderRadius.circular(16);

    return Container(
      decoration: BoxDecoration(
        color: semantic.cardSurface,
        borderRadius: radius,
        border: Border.all(color: semantic.borderSubtle),
        boxShadow: [context.subtleShadow],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: semantic.brandContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: semantic.onBrandContainer, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.textSecondary,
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final radius = BorderRadius.circular(16);

    return Container(
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: radius,
        border: Border.all(color: scheme.error.withValues(alpha: 0.35)),
        boxShadow: [context.subtleShadow],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            HapticFeedback.mediumImpact();
            _showLogoutDialog(context);
          },
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.logout_rounded,
                    color: scheme.onErrorContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تسجيل الخروج',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'سيتم حذف بيانات الدخول',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.textSecondary,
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
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final semantic = dialogContext.semanticColors;
        return AlertDialog(
          title: const Text('تسجيل الخروج'),
          content: const Text('هل تريد فعلاً تسجيل الخروج؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'إلغاء',
                style: TextStyle(color: semantic.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                final authProvider = context.read<AuthProvider>();
                await authProvider.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/auth',
                    (route) => false,
                  );
                }
              },
              child: Text(
                'تسجيل الخروج',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          ],
        );
      },
    );
  }
}
