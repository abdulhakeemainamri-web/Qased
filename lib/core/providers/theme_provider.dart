import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';
import '../services/logger_service.dart';

/// Provider لإدارة المظهر (Light/Dark Mode)
class ThemeProvider extends ChangeNotifier {
  late LocalStorageService _storageService;
  late LoggerService _logger;

  ThemeMode _themeMode = ThemeMode.light;

  /// getter للمظهر الحالي
  ThemeMode get themeMode => _themeMode;

  /// التحقق من الوضع الليلي
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// تهيئة الـ Provider
  ThemeProvider() {
    _storageService = LocalStorageService();
    _logger = LoggerService();
    _loadThemePreference();
  }

  /// تحميل تفضيل المظهر من التخزين المحلي
  Future<void> _loadThemePreference() async {
    try {
      final isDark =
          _storageService.getBool('dark_mode', defaultValue: false) ?? false;
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
      _logger.info('🌙 تم تحميل تفضيل المظهر: ${isDark ? "ليلي" : "نهاري"}');
    } catch (e) {
      _logger.error('❌ خطأ في تحميل تفضيل المظهر', e);
    }
  }

  /// تبديل المظهر
  Future<void> toggleTheme() async {
    try {
      _themeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
      await _storageService.saveBool('dark_mode', isDarkMode);
      notifyListeners();
      _logger.info(
        '🌓 تم تبديل المظهر إلى: ${isDarkMode ? "ليلي" : "نهاري"}',
      );
    } catch (e) {
      _logger.error('❌ خطأ في تبديل المظهر', e);
    }
  }

  /// تعيين الوضع الليلي
  Future<void> setDarkMode(bool isDark) async {
    try {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      await _storageService.saveBool('dark_mode', isDark);
      notifyListeners();
      _logger.info('🌙 تم تعيين الوضع إلى: ${isDark ? "ليلي" : "نهاري"}');
    } catch (e) {
      _logger.error('❌ خطأ في تعيين الوضع', e);
    }
  }

  /// تعيين الوضع التلقائي (حسب إعدادات النظام)
  void setAutoTheme() {
    _themeMode = ThemeMode.system;
    _storageService.saveBool('dark_mode', false); // حفظ أنه تلقائي
    notifyListeners();
    _logger.info('⚙️ تم تعيين المظهر على التلقائي');
  }
}
