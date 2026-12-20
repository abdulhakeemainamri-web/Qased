import 'package:qased/core/services/local_storage_service.dart';

/// مصدر البيانات القديمة (SharedPreferences + صندوق Hive) —
/// مُجرَّد ليمكن ترحيه بدون تهيئة Hive/SP في الاختبارات.
abstract class LegacyStore {
  /// لقطة كاملة: مفتاح → قيمة (نص / قائمة نصوص / منطقي / رقم / كائن)
  Map<String, Object?> dump();
}

/// لقطة من التخزين القديم الحقيقي (SP + Hive) عبر LocalStorageService
class LocalStorageLegacyStore implements LegacyStore {
  LocalStorageLegacyStore([LocalStorageService? storage])
      : _storage = storage ?? LocalStorageService();

  final LocalStorageService _storage;

  @override
  Map<String, Object?> dump() => _storage.dumpForMigration();
}

/// مصدر وهمي للاختبارات (لا Hive ولا SP)
class InMemoryLegacyStore implements LegacyStore {
  InMemoryLegacyStore([Map<String, Object?>? data]) : _data = data ?? {};

  final Map<String, Object?> _data;

  void put(String key, Object? value) => _data[key] = value;

  @override
  Map<String, Object?> dump() => Map<String, Object?>.of(_data);
}
