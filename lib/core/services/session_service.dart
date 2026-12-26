import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'package:qased/core/services/app_logger.dart';

/// SessionService - إدارة جلسات المستخدم المحلية
class SessionService {
  static final SessionService _instance = SessionService._internal();

  factory SessionService() {
    return _instance;
  }

  SessionService._internal();

  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';
  static const String _userTypeKey = 'user_type';
  static const String _userAvatarKey = 'user_avatar';
  static const String _userCountryKey = 'user_country';
  static const String _userBioKey = 'user_bio';
  static const String _sessionTimestampKey = 'session_timestamp';
  static const String _isAuthenticatedKey = 'is_authenticated';
  static const String _sessionLocalKey = 'session_is_local';

  late SharedPreferences _prefs;
  bool _initialized = false;

  /// تهيئة الخدمة
  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  /// حفظ جلسة المستخدم
  Future<void> saveUserSession(UserModel user, {bool isLocal = false}) async {
    try {
      await init();
      await Future.wait([
        _prefs.setString(_userIdKey, user.id),
        _prefs.setString(_userNameKey, user.name),
        _prefs.setString(_userEmailKey, user.email),
        _prefs.setString(_userTypeKey, user.userType.toString()),
        _prefs.setString(_userAvatarKey, user.avatar),
        _prefs.setString(_userCountryKey, user.country),
        _prefs.setString(_userBioKey, user.bio),
        _prefs.setInt(
            _sessionTimestampKey, DateTime.now().millisecondsSinceEpoch),
        _prefs.setBool(_isAuthenticatedKey, true),
        _prefs.setBool(_sessionLocalKey, isLocal),
      ]);
      AppLogger.info('✅ Session saved for user: ${user.email}');
    } catch (e) {
      AppLogger.info('❌ Error saving session: $e');
      rethrow;
    }
  }

  /// هل الجلسة الحالية محلية صريحة؟ (حساب أُنشئ على الجهاز دون سحابة —
  /// الحالة النهائية للتطبيق هي localOnly وليست authenticated)
  Future<bool> isLocalSession() async {
    try {
      await init();
      return _prefs.getBool(_sessionLocalKey) ?? false;
    } catch (e) {
      return false;
    }
  }

  /// جلب جلسة المستخدم
  Future<UserModel?> getUserSession() async {
    try {
      await init();

      final isAuthenticated = _prefs.getBool(_isAuthenticatedKey) ?? false;
      if (!isAuthenticated) return null;

      final userId = _prefs.getString(_userIdKey);
      if (userId == null || userId.isEmpty) return null;

      final userName = _prefs.getString(_userNameKey) ?? '';
      final userEmail = _prefs.getString(_userEmailKey) ?? '';
      final userType = _prefs.getString(_userTypeKey) ?? 'UserType.reader';
      final userAvatar = _prefs.getString(_userAvatarKey) ?? '';
      final userCountry = _prefs.getString(_userCountryKey) ?? '';
      final userBio = _prefs.getString(_userBioKey) ?? '';

      final userTypeEnum =
          userType.contains('poet') ? UserType.poet : UserType.reader;

      return UserModel(
        id: userId,
        name: userName,
        email: userEmail,
        avatar: userAvatar,
        userType: userTypeEnum,
        country: userCountry,
        bio: userBio,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      AppLogger.info('❌ Error retrieving session: $e');
      return null;
    }
  }

  /// الحصول على معرف المستخدم الحالي (UID)
  Future<String?> getCurrentUserId() async {
    try {
      await init();
      final isAuthenticated = _prefs.getBool(_isAuthenticatedKey) ?? false;
      if (!isAuthenticated) return null;
      return _prefs.getString(_userIdKey);
    } catch (e) {
      AppLogger.info('❌ Error getting user ID: $e');
      return null;
    }
  }

  /// التحقق من تسجيل الدخول
  Future<bool> isAuthenticated() async {
    try {
      await init();
      return _prefs.getBool(_isAuthenticatedKey) ?? false;
    } catch (e) {
      AppLogger.info('❌ Error checking authentication: $e');
      return false;
    }
  }

  /// مسح الجلسة (تسجيل الخروج)
  Future<void> clearSession() async {
    try {
      await init();
      await _prefs.remove(_userIdKey);
      await _prefs.remove(_userNameKey);
      await _prefs.remove(_userEmailKey);
      await _prefs.remove(_userTypeKey);
      await _prefs.remove(_userAvatarKey);
      await _prefs.remove(_userCountryKey);
      await _prefs.remove(_userBioKey);
      await _prefs.remove(_sessionTimestampKey);
      await _prefs.remove(_isAuthenticatedKey);
      await _prefs.remove(_sessionLocalKey);
      AppLogger.info('✅ Session cleared');
    } catch (e) {
      AppLogger.info('❌ Error clearing session: $e');
      rethrow;
    }
  }

  /// الحصول على وقت الجلسة (بحثاً عن انتهاء صلاحيتها)
  Future<DateTime?> getSessionTimestamp() async {
    try {
      await init();
      final timestamp = _prefs.getInt(_sessionTimestampKey);
      if (timestamp == null) return null;
      return DateTime.fromMillisecondsSinceEpoch(timestamp);
    } catch (e) {
      AppLogger.info('❌ Error getting session timestamp: $e');
      return null;
    }
  }

  /// التحقق من صلاحية الجلسة (24 ساعة)
  Future<bool> isSessionValid() async {
    try {
      // الجلسة المحلية (حساب جهاز في وضع التطوير) لا تنتهي صلاحيتها تلقائيًا
      if (await isLocalSession()) return true;

      final timestamp = await getSessionTimestamp();
      if (timestamp == null) return false;

      final now = DateTime.now();
      final duration = now.difference(timestamp);
      final isValid = duration.inHours < 24;

      if (!isValid) {
        await clearSession();
        AppLogger.info('⚠️ Session expired');
      }

      return isValid;
    } catch (e) {
      AppLogger.info('❌ Error validating session: $e');
      return false;
    }
  }
}
