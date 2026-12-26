import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';
import '../services/logger_service.dart';

/// Owns the app-wide [ThemeMode] and persists the user's appearance choice.
///
/// Storage format:
/// - `theme_mode`: authoritative string (`light`, `dark`, or `system`).
/// - `dark_mode`: legacy boolean kept in sync for older settings/migration
///   code. For `system`, it stores the platform brightness resolved at the
///   moment of selection; the string value remains authoritative on every
///   future launch.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({
    LocalStorageService? storageService,
    LoggerService? logger,
  })  : _storageService = storageService ?? LocalStorageService(),
        _logger = logger ?? LoggerService() {
    _loadThemePreference();
  }

  final LocalStorageService _storageService;
  final LoggerService _logger;

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  bool get isSystemTheme => _themeMode == ThemeMode.system;
  bool get isExplicitDark => _themeMode == ThemeMode.dark;
  bool get isExplicitLight => _themeMode == ThemeMode.light;

  /// Kept for existing call sites: true only for an explicit dark selection.
  /// Use [resolveIsDark] with the current platform brightness when a
  /// system-theme selection must be displayed as on/off.
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  bool resolveIsDark(Brightness platformBrightness) {
    return switch (_themeMode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => platformBrightness == Brightness.dark,
    };
  }

  static String _storageValue(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }

  static ThemeMode? _parseStorageValue(String? value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => null,
    };
  }

  bool _resolveLegacyBool(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system =>
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark,
    };
  }

  Future<void> _loadThemePreference() async {
    try {
      final storedMode = _parseStorageValue(
        _storageService.getString('theme_mode'),
      );
      if (storedMode != null) {
        _themeMode = storedMode;
      } else {
        final isDark =
            _storageService.getBool('dark_mode', defaultValue: false) ??
                false;
        _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      }
      notifyListeners();
      _logger.info('تم تحميل تفضيل المظهر: ${_storageValue(_themeMode)}');
    } catch (e) {
      _logger.error('خطأ في تحميل تفضيل المظهر', e);
    }
  }

  Future<void> _persist(ThemeMode mode) async {
    await _storageService.saveString('theme_mode', _storageValue(mode));
    await _storageService.saveBool('dark_mode', _resolveLegacyBool(mode));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    try {
      await _persist(mode);
      _logger.info('تم تعيين المظهر إلى: ${_storageValue(mode)}');
    } catch (e) {
      _logger.error('خطأ في حفظ تفضيل المظهر', e);
    }
  }

  Future<void> toggleTheme() async {
    final platformDark =
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark;
    final currentlyDark = resolveIsDark(
      platformDark ? Brightness.dark : Brightness.light,
    );
    await setThemeMode(
      currentlyDark ? ThemeMode.light : ThemeMode.dark,
    );
    _logger.info('تم تبديل المظهر');
  }

  Future<void> setDarkMode(bool isDark) {
    return setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> setAutoTheme() {
    return setThemeMode(ThemeMode.system);
  }
}
