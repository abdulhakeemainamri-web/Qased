import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'logger_service.dart';

/// خدمة التخزين المحلي
class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();

  factory LocalStorageService() {
    return _instance;
  }

  LocalStorageService._internal();

  static SharedPreferences? _prefs;
  static Box<dynamic>? _hiveBox;

  final _logger = LoggerService();

  /// تهيئة الخدمة
  Future<void> initialize() async {
    try {
      // تهيئة SharedPreferences
      _prefs = await SharedPreferences.getInstance();

      // تهيئة Hive
      await Hive.initFlutter();
      _hiveBox = await Hive.openBox('qased_storage');

      _logger.info('✅ تم تهيئة خدمة التخزين المحلي');
    } catch (e) {
      _logger.error('❌ خطأ في تهيئة التخزين المحلي', e);
    }
  }

  // ==================== SharedPreferences ====================

  /// حفظ قيمة نصية
  Future<bool> saveString(String key, String value) async {
    try {
      final result = await _prefs?.setString(key, value) ?? false;
      _logger.debug('💾 حفظ: $key = $value');
      return result;
    } catch (e) {
      _logger.error('❌ خطأ في حفظ القيمة النصية', e);
      return false;
    }
  }

  /// الحصول على قيمة نصية
  String? getString(String key, {String? defaultValue}) {
    try {
      return _prefs?.getString(key) ?? defaultValue;
    } catch (e) {
      _logger.error('❌ خطأ في الحصول على القيمة النصية', e);
      return defaultValue;
    }
  }

  /// حفظ قيمة رقمية
  Future<bool> saveInt(String key, int value) async {
    try {
      final result = await _prefs?.setInt(key, value) ?? false;
      _logger.debug('💾 حفظ: $key = $value');
      return result;
    } catch (e) {
      _logger.error('❌ خطأ في حفظ القيمة الرقمية', e);
      return false;
    }
  }

  /// الحصول على قيمة رقمية
  int? getInt(String key, {int? defaultValue}) {
    try {
      return _prefs?.getInt(key) ?? defaultValue;
    } catch (e) {
      _logger.error('❌ خطأ في الحصول على القيمة الرقمية', e);
      return defaultValue;
    }
  }

  /// حفظ قيمة عشرية
  Future<bool> saveDouble(String key, double value) async {
    try {
      final result = await _prefs?.setDouble(key, value) ?? false;
      _logger.debug('💾 حفظ: $key = $value');
      return result;
    } catch (e) {
      _logger.error('❌ خطأ في حفظ القيمة العشرية', e);
      return false;
    }
  }

  /// الحصول على قيمة عشرية
  double? getDouble(String key, {double? defaultValue}) {
    try {
      return _prefs?.getDouble(key) ?? defaultValue;
    } catch (e) {
      _logger.error('❌ خطأ في الحصول على القيمة العشرية', e);
      return defaultValue;
    }
  }

  /// حفظ قيمة منطقية
  Future<bool> saveBool(String key, bool value) async {
    try {
      final result = await _prefs?.setBool(key, value) ?? false;
      _logger.debug('💾 حفظ: $key = $value');
      return result;
    } catch (e) {
      _logger.error('❌ خطأ في حفظ القيمة المنطقية', e);
      return false;
    }
  }

  /// الحصول على قيمة منطقية
  bool? getBool(String key, {bool? defaultValue}) {
    try {
      return _prefs?.getBool(key) ?? defaultValue;
    } catch (e) {
      _logger.error('❌ خطأ في الحصول على القيمة المنطقية', e);
      return defaultValue;
    }
  }

  /// حفظ قائمة من القيم النصية
  Future<bool> saveStringList(String key, List<String> value) async {
    try {
      final result = await _prefs?.setStringList(key, value) ?? false;
      _logger.debug('💾 حفظ قائمة: $key بـ ${value.length} عنصر');
      return result;
    } catch (e) {
      _logger.error('❌ خطأ في حفظ قائمة القيم', e);
      return false;
    }
  }

  /// الحصول على قائمة من القيم النصية
  List<String>? getStringList(String key) {
    try {
      return _prefs?.getStringList(key);
    } catch (e) {
      _logger.error('❌ خطأ في الحصول على قائمة القيم', e);
      return null;
    }
  }

  /// حذف قيمة
  Future<bool> remove(String key) async {
    try {
      final result = await _prefs?.remove(key) ?? false;
      _logger.debug('🗑️ حذف: $key');
      return result;
    } catch (e) {
      _logger.error('❌ خطأ في حذف القيمة', e);
      return false;
    }
  }

  /// حذف جميع القيم
  Future<bool> clearAll() async {
    try {
      final result = await _prefs?.clear() ?? false;
      _logger.info('🗑️ تم حذف جميع القيم المحفوظة');
      return result;
    } catch (e) {
      _logger.error('❌ خطأ في حذف جميع القيم', e);
      return false;
    }
  }

  // ==================== Hive - للبيانات المعقدة ====================

  /// حفظ كائن في Hive
  Future<void> saveObject<T>(String key, T value) async {
    try {
      await _hiveBox?.put(key, value);
      _logger.debug('💾 حفظ كائن: $key');
    } catch (e) {
      _logger.error('❌ خطأ في حفظ الكائن', e);
    }
  }

  /// الحصول على كائن من Hive
  T? getObject<T>(String key) {
    try {
      return _hiveBox?.get(key) as T?;
    } catch (e) {
      _logger.error('❌ خطأ في الحصول على الكائن', e);
      return null;
    }
  }

  /// حفظ قائمة كائنات
  Future<void> saveObjectList<T>(String key, List<T> value) async {
    try {
      await _hiveBox?.put(key, value);
      _logger.debug('💾 حفظ قائمة: $key بـ ${value.length} عنصر');
    } catch (e) {
      _logger.error('❌ خطأ في حفظ قائمة الكائنات', e);
    }
  }

  /// الحصول على قائمة كائنات
  List<T>? getObjectList<T>(String key) {
    try {
      final result = _hiveBox?.get(key);
      if (result is List) {
        return result.cast<T>();
      }
      return null;
    } catch (e) {
      _logger.error('❌ خطأ في الحصول على قائمة الكائنات', e);
      return null;
    }
  }

  /// حذف كائن من Hive
  Future<void> deleteObject(String key) async {
    try {
      await _hiveBox?.delete(key);
      _logger.debug('🗑️ حذف الكائن: $key');
    } catch (e) {
      _logger.error('❌ خطأ في حذف الكائن', e);
    }
  }

  /// حذف جميع الكائنات
  Future<void> clearAllObjects() async {
    try {
      await _hiveBox?.clear();
      _logger.info('🗑️ تم حذف جميع الكائنات');
    } catch (e) {
      _logger.error('❌ خطأ في حذف جميع الكائنات', e);
    }
  }

  // ==================== بيانات المستخدم ====================

  /// حفظ بيانات المستخدم
  Future<bool> saveUserData(Map<String, dynamic> userData) async {
    try {
      for (final entry in userData.entries) {
        await saveString('user_${entry.key}', entry.value.toString());
      }
      _logger.info('✅ تم حفظ بيانات المستخدم');
      return true;
    } catch (e) {
      _logger.error('❌ خطأ في حفظ بيانات المستخدم', e);
      return false;
    }
  }

  /// الحصول على بيانات المستخدم
  Map<String, String> getUserData() {
    try {
      final data = <String, String>{};
      final keys = _prefs?.getKeys() ?? {};

      for (final key in keys) {
        if (key.startsWith('user_')) {
          final cleanKey = key.replaceFirst('user_', '');
          data[cleanKey] = getString(key) ?? '';
        }
      }

      return data;
    } catch (e) {
      _logger.error('❌ خطأ في الحصول على بيانات المستخدم', e);
      return {};
    }
  }

  /// حذف بيانات المستخدم
  Future<bool> clearUserData() async {
    try {
      final keys = _prefs?.getKeys() ?? {};

      for (final key in keys) {
        if (key.startsWith('user_')) {
          await remove(key);
        }
      }

      _logger.info('🗑️ تم حذف بيانات المستخدم');
      return true;
    } catch (e) {
      _logger.error('❌ خطأ في حذف بيانات المستخدم', e);
      return false;
    }
  }

  // ==================== Cache ====================

  /// حفظ بيانات مع صلاحية انتهاء
  Future<bool> saveWithExpiry(
      String key, String value, Duration duration) async {
    try {
      final expiryTime = DateTime.now().add(duration);
      await saveString('${key}_expiry', expiryTime.toIso8601String());
      await saveString(key, value);
      _logger
          .debug('💾 حفظ مؤقت: $key (ينتهي بعد ${duration.inMinutes} دقيقة)');
      return true;
    } catch (e) {
      _logger.error('❌ خطأ في حفظ البيانات المؤقتة', e);
      return false;
    }
  }

  /// الحصول على بيانات مؤقتة مع التحقق من الصلاحية
  String? getWithExpiry(String key) {
    try {
      final expiryTimeStr = getString('${key}_expiry');

      if (expiryTimeStr == null) {
        return getString(key);
      }

      final expiryTime = DateTime.parse(expiryTimeStr);

      if (DateTime.now().isAfter(expiryTime)) {
        _logger.debug('⏰ البيانات المؤقتة انتهت صلاحيتها: $key');
        remove(key);
        remove('${key}_expiry');
        return null;
      }

      return getString(key);
    } catch (e) {
      _logger.error('❌ خطأ في الحصول على البيانات المؤقتة', e);
      return null;
    }
  }

  /// حذف البيانات المنتهية الصلاحية
  Future<void> cleanExpiredData() async {
    try {
      final keys = _prefs?.getKeys() ?? {};

      for (final key in keys) {
        if (key.endsWith('_expiry')) {
          final cleanKey = key.replaceFirst('_expiry', '');
          getWithExpiry(cleanKey); // هذا سيحذف البيانات المنتهية الصلاحية
        }
      }

      _logger.info('🧹 تم تنظيف البيانات المنتهية الصلاحية');
    } catch (e) {
      _logger.error('❌ خطأ في تنظيف البيانات المنتهية الصلاحية', e);
    }
  }

  /// الإحصائيات
  Map<String, int> getStorageStats() {
    try {
      return {
        'total_keys': _prefs?.getKeys().length ?? 0,
        'hive_items': _hiveBox?.length ?? 0,
      };
    } catch (e) {
      _logger.error('❌ خطأ في الحصول على إحصائيات التخزين', e);
      return {};
    }
  }

  /// تنظيف الخدمة
  Future<void> dispose() async {
    try {
      await _hiveBox?.close();
      _logger.info('🧹 تم تنظيف خدمة التخزين المحلي');
    } catch (e) {
      _logger.error('❌ خطأ في تنظيف الخدمة', e);
    }
  }


  /// لقطة كاملة من التخزين القديم (SharedPreferences + صندوق Hive) —
  /// للترحيل إلى SQLite فقط (LegacyDataMigrator). لا يُحذف شيء.
  Map<String, Object?> dumpForMigration() {
    final out = <String, Object?>{};
    try {
      if (_prefs != null) {
        for (final k in _prefs!.getKeys()) {
          out[k] = _prefs!.get(k);
        }
      }
      if (_hiveBox != null) {
        _hiveBox!.toMap().forEach((k, v) {
          if (k is String) out[k] = v;
        });
      }
    } catch (e) {
      _logger.error('❌ خطأ في لقطة التخزين القديم', e);
    }
    return out;
  }
}
