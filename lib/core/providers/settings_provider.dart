import 'package:flutter/material.dart';
import '../data/di/service_locator.dart';
import '../data/repositories/users_repository.dart';
import '../services/local_storage_service.dart';
import '../services/connectivity_service.dart';
import 'package:qased/core/services/app_logger.dart';

/// نموذج بيانات الإعدادات
class SettingsModel {
  /// Legacy/resolved boolean kept for compatibility with existing cloud data.
  final bool isDarkMode;

  /// Authoritative appearance selection: `light`, `dark`, or `system`.
  final String themeMode;
  final bool notificationsComments;
  final bool notificationsLikes;
  final bool notificationsFollows;
  final bool isProfilePublic;
  final bool showEmail;

  SettingsModel({
    this.isDarkMode = false,
    this.themeMode = 'light',
    this.notificationsComments = true,
    this.notificationsLikes = true,
    this.notificationsFollows = true,
    this.isProfilePublic = true,
    this.showEmail = false,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    final storedThemeMode = json['themeMode'] as String?;
    final legacyDark = json['isDarkMode'] as bool? ?? false;
    return SettingsModel(
      isDarkMode: legacyDark,
      themeMode: storedThemeMode == 'dark' || storedThemeMode == 'system'
          ? storedThemeMode!
          : storedThemeMode == 'light'
              ? 'light'
              : legacyDark
                  ? 'dark'
                  : 'light',
      notificationsComments: json['notificationsComments'] as bool? ?? true,
      notificationsLikes: json['notificationsLikes'] as bool? ?? true,
      notificationsFollows: json['notificationsFollows'] as bool? ?? true,
      isProfilePublic: json['isProfilePublic'] as bool? ?? true,
      showEmail: json['showEmail'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isDarkMode': isDarkMode,
      'themeMode': themeMode,
      'notificationsComments': notificationsComments,
      'notificationsLikes': notificationsLikes,
      'notificationsFollows': notificationsFollows,
      'isProfilePublic': isProfilePublic,
      'showEmail': showEmail,
    };
  }

  SettingsModel copyWith({
    bool? isDarkMode,
    String? themeMode,
    bool? notificationsComments,
    bool? notificationsLikes,
    bool? notificationsFollows,
    bool? isProfilePublic,
    bool? showEmail,
  }) {
    return SettingsModel(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      themeMode: themeMode ?? this.themeMode,
      notificationsComments: notificationsComments ?? this.notificationsComments,
      notificationsLikes: notificationsLikes ?? this.notificationsLikes,
      notificationsFollows: notificationsFollows ?? this.notificationsFollows,
      isProfilePublic: isProfilePublic ?? this.isProfilePublic,
      showEmail: showEmail ?? this.showEmail,
    );
  }
}

/// مزود الإعدادات — Local-First:
/// 1. قراءة فورية من التخزين المحلي (الثيم عند الإقلاع)
/// 2. دورة حياة المزود: قراءة SQLite + سحب السحاب عند التوفر
/// 3. الكتابة: تحديث فوري + SQLite (user_settings) + طابور مزامنة تلقائي
/// — لا Firestore مباشر بعد الآن. الواجهة العامة مطابقة للنسخة السابقة.
class SettingsProvider extends ChangeNotifier {
  late LocalStorageService _storageService;
  late UsersRepository _repo;
  late ConnectivityService _connectivity;

  SettingsModel _settings = SettingsModel();
  bool _isLoading = false;
  String? _userId;

  /// getters
  SettingsModel get settings => _settings;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _settings.isDarkMode;
  String get themeMode => _settings.themeMode;
  bool get isSystemTheme => _settings.themeMode == 'system';
  bool get notificationsComments => _settings.notificationsComments;
  bool get notificationsLikes => _settings.notificationsLikes;
  bool get notificationsFollows => _settings.notificationsFollows;
  bool get isProfilePublic => _settings.isProfilePublic;
  bool get showEmail => _settings.showEmail;

  SettingsProvider({UsersRepository? repository}) {
    _storageService = LocalStorageService();
    _repo = repository ?? ServiceLocator.instance.usersRepository;
    _connectivity = ConnectivityService();
    _initialize();
    _connectivity.startListening(_onConnectivityChanged);
  }

  void _onConnectivityChanged(bool isOnline) {
    if (isOnline) {
      // عودة الاتصال → إفراغ طابور المزامنة (إن كان هناك ما ينتظر)
      ServiceLocator.instance.syncManager.requestDrain();
    }
    notifyListeners();
  }

  /// تهيئة Provider وتحميل الإعدادات
  Future<void> _initialize() async {
    try {
      _isLoading = true;
      notifyListeners();

      // تحميل من التخزين المحلي أولًا (أسرع — للثيم عند الإقلاع)
      await _loadLocalSettings();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Error initializing settings: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// تحميل الإعدادات من التخزين المحلي (Bootstrap فوري)
  Future<void> _loadLocalSettings() async {
    try {
      final storedThemeMode = _storageService.getString('theme_mode');
      final isDark = _storageService.getBool('dark_mode', defaultValue: false) ?? false;
      final mode = storedThemeMode == 'dark' || storedThemeMode == 'system'
          ? storedThemeMode!
          : storedThemeMode == 'light'
              ? 'light'
              : isDark
                  ? 'dark'
                  : 'light';
      final notifComments =
          _storageService.getBool('notif_comments', defaultValue: true) ?? true;
      final notifLikes =
          _storageService.getBool('notif_likes', defaultValue: true) ?? true;
      final notifFollows =
          _storageService.getBool('notif_follows', defaultValue: true) ?? true;
      final isPublic =
          _storageService.getBool('profile_public', defaultValue: true) ?? true;
      final showEmail =
          _storageService.getBool('show_email', defaultValue: false) ?? false;

      _settings = SettingsModel(
        isDarkMode: mode == 'system' ? isDark : mode == 'dark',
        themeMode: mode,
        notificationsComments: notifComments,
        notificationsLikes: notifLikes,
        notificationsFollows: notifFollows,
        isProfilePublic: isPublic,
        showEmail: showEmail,
      );

      AppLogger.info('✅ Settings loaded from local storage');
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Error loading local settings: $e');
    }
  }

  /// تحميل الإعدادات: سحب من السحابة (Supabase) إلى SQLite ثم قراءة محلية
  Future<void> loadCloudSettings(String userId) async {
    try {
      _userId = userId;
      _isLoading = true;
      notifyListeners();

      await _repo.refreshSettings(userId);
      final map = await _repo.getSettings(userId);

      if (map.isNotEmpty) {
        _settings = _settingsFromMap(map);
        // مزامنة نسخة Bootstrap المحلية أيضًا
        await _persistLocal();
        AppLogger.info('✅ Settings loaded (SQLite ← cloud pull)');
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      AppLogger.info('⚠️ Error loading settings: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  SettingsModel _settingsFromMap(Map<String, String> map) {
    bool pick(String key, bool fallback) {
      final v = map[key];
      if (v == null) return fallback;
      return v == 'true' || v == '1';
    }

    final legacyDark = pick('isDarkMode', _settings.isDarkMode);
    final storedMode = map['themeMode'];
    final mode = storedMode == 'dark' || storedMode == 'system'
        ? storedMode!
        : storedMode == 'light'
            ? 'light'
            : legacyDark
                ? 'dark'
                : 'light';
    return SettingsModel(
      isDarkMode: mode == 'system' ? legacyDark : mode == 'dark',
      themeMode: mode,
      notificationsComments:
          pick('notificationsComments', _settings.notificationsComments),
      notificationsLikes: pick('notificationsLikes', _settings.notificationsLikes),
      notificationsFollows:
          pick('notificationsFollows', _settings.notificationsFollows),
      isProfilePublic: pick('isProfilePublic', _settings.isProfilePublic),
      showEmail: pick('showEmail', _settings.showEmail),
    );
  }

  // ==================== الكتابة (فوري + SQLite + طابور) ====================

  bool _legacyDarkForMode(String mode) {
    if (mode == 'dark') return true;
    if (mode == 'light') return false;
    try {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    } catch (_) {
      return _settings.isDarkMode;
    }
  }

  Future<void> setThemeMode(String mode) async {
    final normalized =
        mode == 'dark' || mode == 'system' ? mode : 'light';
    final legacyDark = _legacyDarkForMode(normalized);
    _settings = _settings.copyWith(
      themeMode: normalized,
      isDarkMode: legacyDark,
    );
    await _persistLocal();
    await _saveSetting('isDarkMode', legacyDark);
    await _saveTextSetting('themeMode', normalized);
    notifyListeners();
    AppLogger.info('🌙 Theme mode updated: $normalized');
  }

  Future<void> setDarkMode(bool isDark) {
    return setThemeMode(isDark ? 'dark' : 'light');
  }

  Future<void> setNotificationComments(bool value) async {
    _settings = _settings.copyWith(notificationsComments: value);
    await _persistLocal();
    await _saveSetting('notificationsComments', value);
    notifyListeners();
    AppLogger.info('💬 Comments notifications: $value');
  }

  Future<void> setNotificationLikes(bool value) async {
    _settings = _settings.copyWith(notificationsLikes: value);
    await _persistLocal();
    await _saveSetting('notificationsLikes', value);
    notifyListeners();
    AppLogger.info('❤️ Likes notifications: $value');
  }

  Future<void> setNotificationFollows(bool value) async {
    _settings = _settings.copyWith(notificationsFollows: value);
    await _persistLocal();
    await _saveSetting('notificationsFollows', value);
    notifyListeners();
    AppLogger.info('👥 Follows notifications: $value');
  }

  Future<void> setProfilePublic(bool isPublic) async {
    _settings = _settings.copyWith(isProfilePublic: isPublic);
    await _persistLocal();
    await _saveSetting('isProfilePublic', isPublic);
    notifyListeners();
    AppLogger.info('👁️ Profile public: $isPublic');
  }

  Future<void> setShowEmail(bool show) async {
    _settings = _settings.copyWith(showEmail: show);
    await _persistLocal();
    await _saveSetting('showEmail', show);
    notifyListeners();
    AppLogger.info('📧 Show email: $show');
  }

  /// حفظ إعداد واحد: SQLite (مع طابور) — يعمل دون إنترنت
  Future<void> _saveSetting(String key, bool value) async {
    final uid = _userId;
    if (uid == null) return;
    try {
      await _repo.putSetting(uid, key, value.toString());
    } catch (e) {
      AppLogger.info('⚠️ Error saving setting $key: $e');
    }
  }

  Future<void> _saveTextSetting(String key, String value) async {
    final uid = _userId;
    if (uid == null) return;
    try {
      await _repo.putSetting(uid, key, value);
    } catch (e) {
      AppLogger.info('⚠️ Error saving setting $key: $e');
    }
  }

  /// حفظ نسخة Bootstrap المحلية (ثيم/إشعارات عند الإقلاع)
  Future<void> _persistLocal() async {
    try {
      await _storageService.saveString('theme_mode', _settings.themeMode);
      await _storageService.saveBool('dark_mode', _settings.isDarkMode);
      await _storageService.saveBool(
          'notif_comments', _settings.notificationsComments);
      await _storageService.saveBool(
          'notif_likes', _settings.notificationsLikes);
      await _storageService.saveBool(
          'notif_follows', _settings.notificationsFollows);
      await _storageService.saveBool(
          'profile_public', _settings.isProfilePublic);
      await _storageService.saveBool('show_email', _settings.showEmail);
    } catch (e) {
      AppLogger.info('⚠️ Error persisting local settings: $e');
    }
  }

  /// إعادة تعيين الإعدادات إلى الافتراضية (محلي + طابور)
  Future<void> resetSettings() async {
    try {
      _settings = SettingsModel();
      // Remove only settings-owned bootstrap keys. Clearing all
      // SharedPreferences would also erase the local session.
      await _persistLocal();

      final uid = _userId;
      if (uid != null) {
        await _repo.putSettings(uid, {
          'isDarkMode': 'false',
          'themeMode': 'light',
          'notificationsComments': 'true',
          'notificationsLikes': 'true',
          'notificationsFollows': 'true',
          'isProfilePublic': 'true',
          'showEmail': 'false',
        });
      }

      notifyListeners();
      AppLogger.info('🔄 Settings reset to defaults');
    } catch (e) {
      AppLogger.info('❌ Error resetting settings: $e');
    }
  }
}
