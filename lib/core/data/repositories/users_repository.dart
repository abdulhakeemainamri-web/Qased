import 'package:qased/core/data/datasources/local/settings_local_data_source.dart';
import 'package:qased/core/data/datasources/local/users_local_data_source.dart';
import 'package:qased/core/data/datasources/remote/remote_data_sources.dart';
import 'package:qased/core/data/repositories/base_repository.dart';
import 'package:qased/core/models/user_model.dart';
import 'package:qased/core/services/connectivity_service.dart';

/// مستودع المستخدمين + إعداداتهم.
class UsersRepository extends BaseRepository {
  UsersRepository({
    required super.db,
    required super.sync,
    required this.local,
    required this.settingsLocal,
    required this.remote,
    required this.settingsRemote,
    required this.connectivity,
  });

  final UsersLocalDataSource local;
  final SettingsLocalDataSource settingsLocal;
  final UsersRemoteDataSource remote;
  final SettingsRemoteDataSource settingsRemote;
  final ConnectivityService connectivity;

  // ==================== المستخدمون ====================

  Stream<UserModel?> watchUser(String userId) => local.watchUser(userId);

  Future<UserModel?> getUser(String userId) => local.getUser(userId);

  /// سحب بيانات مستخدم من السحابة
  Future<UserModel?> refreshUser(String userId) async {
    if (connectivity.isOnline) {
      try {
        final remoteUser = await remote.getUser(userId);
        if (remoteUser != null) await local.upsertFromPull(remoteUser);
      } catch (_) {}
    }
    return local.getUser(userId);
  }

  /// حفظ/تعديل ملف شخصي — محلي فورًا + رفع تلقائي
  Future<void> saveProfile(UserModel user) async {
    await local.saveUser(user, isProfileEdit: true);
    await requestDrain();
  }

  /// إنشاء سجل مستخدم جديد (بعد تسجيل دخول ناجح)
  Future<void> createUser(UserModel user) async {
    await local.saveUser(user, isProfileEdit: false);
    await requestDrain();
  }

  /// إنشاء حساب محلي صريح (وضع التطوير) — يُحفظ في SQLite فقط بحالة
  /// `local_only` بدون أي عملية رفع للسحابة. الاختيار صريح من المستخدم،
  /// والحالة النهائية في الواجهة `localOnly` وليست authenticated.
  Future<void> createLocalAccount(UserModel user) async {
    await local.saveLocalAccount(user);
  }

  /// البحث عن حساب محلي بالبريد لتسجيل الدخول المحلي (بلا كلمة مرور سحابية)
  Future<UserModel?> findLocalAccountByEmail(String email) =>
      local.findLocalByEmail(email);

  /// حذف حساب محلي محليًا فقط (local_only) — بلا طابور مزامنة
  Future<void> deleteLocalAccount(String userId) async {
    await local.softDeleteUser(userId);
  }

  /// بحث مستخدمين — السحابة هي مصدر الحقيقة للاسم/الشهرة
  Future<List<UserModel>> searchUsers(String query, {int limit = 20}) async {
    if (query.trim().isEmpty) return [];
    if (!connectivity.isOnline) {
      // دون إنترنت: بحث محلي في المخزّن فقط
      final all = await local.getSearchable(limit: limit);
      final q = query.toLowerCase();
      return all
          .where((u) =>
              u.name.toLowerCase().contains(q) ||
              u.email.toLowerCase().contains(q))
          .take(limit)
          .toList();
    }
    try {
      final results = await remote.searchUsers(query, limit: limit);
      await local.upsertManyFromPull(results);
      return results;
    } catch (_) {
      return [];
    }
  }

  // ==================== الإعدادات ====================

  Stream<Map<String, String>> watchSettings(String userId) =>
      settingsLocal.watchSettings(userId);

  Future<Map<String, String>> getSettings(String userId) =>
      settingsLocal.getSettings(userId);

  /// سحب الإعدادات من السحابة (localOnly offline)
  Future<void> refreshSettings(String userId) async {
    if (!connectivity.isOnline) return;
    try {
      final remoteSettings = await settingsRemote.getSettings(userId);
      if (remoteSettings.isNotEmpty) {
        await settingsLocal.putAll(userId, remoteSettings, fromPull: true);
      }
    } catch (_) {}
  }

  /// تحديث إعداد واحد — محلي فورًا + رفع تلقائي
  Future<void> putSetting(String userId, String key, String value) async {
    await settingsLocal.putSetting(userId, key, value);
    await requestDrain();
  }

  /// حفظ دفعة إعدادات (من واجهة الإعدادات الحالية)
  Future<void> putSettings(String userId, Map<String, String> settings) async {
    await settingsLocal.putAll(userId, settings, fromPull: false);
    await requestDrain();
  }
}
