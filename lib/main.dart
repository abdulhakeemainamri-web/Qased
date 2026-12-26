import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/services/supabase_service.dart';
import 'core/services/auth_service.dart';
import 'core/services/local_storage_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/app_logger.dart';
import 'core/data/di/service_locator.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/interactions_provider.dart';
import 'core/providers/settings_provider.dart';
import 'core/providers/search_provider.dart';
import 'core/providers/connectivity_provider.dart';
import 'core/providers/poetry_archive_provider.dart';
import 'features/splash/splash_screen.dart';
import 'features/auth/auth_screen.dart';
import 'features/home/home_screen.dart' show EnhancedHomeScreen;
import 'features/create_poem/create_poem_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/search/search_screen.dart';
import 'features/notifications/notifications_screen.dart';
import 'features/settings/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة التخزين المحلي
  try {
    await LocalStorageService().initialize();
    AppLogger.success('Local Storage initialized');
  } catch (e) {
    AppLogger.error('Local Storage initialization error: $e');
  }

  // تهيئة بوابة Supabase (مشروطة: بلا قيم → وضع محلي فقط، بلا اتصال)
  try {
    final supabaseReady = await SupabaseService().initialize();
    if (supabaseReady) {
      AppLogger.success('Supabase cloud layer active');
    }
  } catch (e) {
    AppLogger.error('Supabase initialization error (local mode continues): $e');
  }

  // تهيئة طبقة البيانات Local-First (SQLite + مستودعات + طابور مزامنة)
  try {
    await ServiceLocator.instance.init();
    AppLogger.success('Local-first data layer initialized');
  } catch (e) {
    AppLogger.error('Local-first data layer initialization error: $e');
  }

  // تهيئة خدمة الإشعارات (داخل التطبيق — بلا FCM)
  try {
    await NotificationService().initialize();
    AppLogger.success('Notifications initialized');
  } catch (e) {
    AppLogger.error('Notifications initialization error: $e');
  }

  // تعيين اللغة العربية لـ timeago
  timeago.setLocaleMessages('ar', timeago.ArMessages());

  //
  //
  // تعيين اتجاه النص من اليمين لليسار

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // تعيين لون شريط الحالة

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const QasedApp());
}

class QasedApp extends StatelessWidget {
  const QasedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider()..initializeAuth(),
        ),
        ChangeNotifierProvider<InteractionsProvider>(
          create: (_) => InteractionsProvider(),
        ),
        ChangeNotifierProvider<SearchProvider>(
          create: (_) => SearchProvider(),
        ),
        ChangeNotifierProvider<ConnectivityProvider>(
          create: (_) => ConnectivityProvider(),
        ),
        ChangeNotifierProvider<PoetryArchiveProvider>(
          create: (_) => PoetryArchiveProvider(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'اتحاد الشعراء - منصة الشعراء العرب',
            debugShowCheckedModeBanner: false,

            // الثيم
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,

            // اللغة والاتجاه
            locale: const Locale('ar', 'SA'),
            supportedLocales: const [
              Locale('ar', 'SA'),
              Locale('en', 'US'),
            ],

            // Localizations
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],

            // التوجيه من اليمين لليسار + أيقونات نظام متكيفة مع الثيم
            builder: (context, child) {
              final isDark =
                  Theme.of(context).brightness == Brightness.dark;
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness:
                      isDark ? Brightness.light : Brightness.dark,
                  statusBarBrightness:
                      isDark ? Brightness.dark : Brightness.light,
                  systemNavigationBarColor: Colors.transparent,
                  systemNavigationBarIconBrightness:
                      isDark ? Brightness.light : Brightness.dark,
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
              );
            },

            // الصفحة الأولى - تفحص حالة المصادقة
            home: const _RootPage(),

            // المسارات
            routes: {
              '/splash': (context) => const SplashScreen(),
              '/auth': (context) => const AuthScreen(),
              '/home': (context) => const EnhancedHomeScreen(),
              '/create-poem': (context) => const CreatePoemScreen(),
              '/profile': (context) => const ProfileScreen(),
              '/search': (context) => const SearchScreen(),
              '/notifications': (context) => const NotificationsScreen(),
              '/settings': (context) => const SettingsScreen(),
            },
          );
        },
      ),
    );
  }
}

/// صفحة الاختيار - تحدد ما إذا كان المستخدم مسجل دخول أم لا
class _RootPage extends StatelessWidget {
  const _RootPage();

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // إذا لم يتم تهيئة المزود بعد، عرض Loading
    if (!authProvider.isInitialized) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).primaryColor,
            ),
          ),
        ),
      );
    }

    // إذا كان المستخدم مسجل دخول، اعرض Home
    // إلا فعرض Auth
    return  authProvider.isAuthenticated
      ? const EnhancedHomeScreen()
      : const AuthScreen();


  }
}
