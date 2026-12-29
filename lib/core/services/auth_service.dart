import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/mappers/supabase_row_mappers.dart';
import '../models/user_model.dart';
import 'auth_error_handler.dart';
import 'supabase_service.dart';
import 'package:qased/core/services/app_logger.dart';

/// خدمة المصادقة والتحقق من المستخدمين — عبر Supabase Auth + جدول `users`.
///
/// سياسة أمنية صارمة (مواصفة Local-First):
/// - لا أي fallback إلى مصادقة وهمية (Mock) — فشل البوابة/الشبكة يُعيد
///   خطأً صريحًا، والحالة تُدار في AuthProvider (offline/expired/localOnly)
/// - لا تُخزَّن كلمات مرور محليًا إطلاقًا (الجلسات المحلية بلا كلمات مرور)
/// - البوابة: قبل تفعيل Supabase يرمي [SupabaseNotConfiguredException]
///   — والواجهة تعرض خيار الحساب المحلي الصريح للمستخدم
class AuthService {
  static final AuthService _instance = AuthService._internal();

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  /// العميل — يرمي SupabaseNotConfiguredException قبل التفعيل (البوابة)
  SupabaseClient get _c => SupabaseService().client;

  /// تسجيل دخول بـ Email و Password (Supabase Auth)
  Future<UserModel?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _c.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final uid = res.user?.id;
      if (uid == null || uid.isEmpty) {
        throw Exception('فشل تسجيل الدخول — تحقق من البيانات');
      }

      // جلب صف المستخدم من PostgreSQL
      final row = await _c.from('users').select().eq('id', uid).maybeSingle();
      if (row == null) {
        AppLogger.info('⚠️ Auth OK but users row missing: $uid');
        return null;
      }

      AppLogger.info('✅ Sign in successful: ${email.trim()}');
      return userFromRow(Map<String, dynamic>.from(row));
    } on AuthException catch (e) {
      // لا محاكاة هنا: خطأ صريح — AuthProvider يعرض الحالة والخيار المحلي
      AppLogger.info('❌ Sign in error: ${e.code} ${e.message}');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    } catch (e) {
      AppLogger.info('❌ Unexpected error: $e');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    }
  }

  /// إنشاء حساب جديد بـ Email و Password (Supabase Auth + صف users)
  Future<UserModel?> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String userType, // "poet" أو "reader"
    String? country,
    String? bio,
  }) async {
    try {
      final res = await _c.auth.signUp(
        email: email.trim(),
        password: password,
      );

      final uid = res.user?.id;
      if (uid == null || uid.isEmpty) {
        throw Exception('فشل إنشاء الحساب السحابي');
      }

      // تفعيل البريد مفعّل في مشروعك؟ → لا جلسة بعد (راجع الدليل: قسم Auth)
      if (res.session == null) {
        throw Exception(
          'تم إنشاء الحساب لكنه يحتاج تفعيلًا من البريد الإلكتروني — '
          'افتح رابط التفعيل أولًا، أو عطّل تأكيد البريد في إعدادات '
          'Supabase Auth (راجع SUPABASE_SETUP_GUIDE.md)',
        );
      }

      // تحويل userType النصي إلى Enum
      final userTypeEnum =
          userType.toLowerCase() == 'poet' ? UserType.poet : UserType.reader;

      final newUser = UserModel(
        id: uid,
        name: fullName,
        email: email.trim(),
        avatar: '',
        userType: userTypeEnum,
        country: country ?? '',
        bio: bio ?? '',
        createdAt: DateTime.now(),
      );

      // حفظ بيانات المستخدم في PostgreSQL (idempotent)
      await _c
          .from('users')
          .upsert(userToRow(newUser), onConflict: 'id', ignoreDuplicates: true)
          .select('id');

      AppLogger.info('✅ Sign up successful: ${email.trim()}');
      return newUser;
    } on AuthException catch (e) {
      AppLogger.info('❌ Sign up error: ${e.code} ${e.message}');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    } catch (e) {
      AppLogger.info('❌ Unexpected error: $e');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    }
  }

  /// تسجيل الخروج (جلسة Supabase + يُمسح محليًا في AuthProvider دائمًا)
  Future<void> signOut() async {
    try {
      await _c.auth.signOut();
      AppLogger.info('✅ User signed out');
    } catch (e) {
      AppLogger.info('❌ Sign out error: $e');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    }
  }

  /// إعادة تعيين كلمة المرور عبر البريد
  Future<void> resetPassword(String email) async {
    try {
      await _c.auth.resetPasswordForEmail(email.trim());
      AppLogger.info('✅ Password reset email sent to: $email');
    } on AuthException catch (e) {
      AppLogger.info('❌ Reset password error: ${e.code} ${e.message}');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    } catch (e) {
      AppLogger.info('❌ Unexpected error: $e');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    }
  }

  /// تحديث بيانات المستخدم في PostgreSQL
  Future<void> updateUserProfile({
    required String userId,
    String? fullName,
    String? bio,
    String? country,
    String? avatar,
    List<String>? poeticSchools,
    String? username,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (fullName != null) updates['name'] = fullName;
      if (bio != null) updates['bio'] = bio;
      if (country != null) updates['country'] = country;
      if (avatar != null) updates['avatar'] = avatar;
      if (poeticSchools != null) {
        updates['poetic_schools'] = _encodeSchools(poeticSchools);
      }
      if (username != null) {
        // القيمة الفارغة تمسح الحقل؛ NULL مسموح (القيد UNIQUE: حسابات قديمة)
        updates['username'] = username.trim().isEmpty ? null : username.trim();
      }
      if (updates.isEmpty) return;
      updates['updated_at'] = DateTime.now().millisecondsSinceEpoch;
      updates['sync_status'] = 'synced';

      await _c.from('users').update(updates).eq('id', userId);
      AppLogger.info('✅ Profile updated');
    } catch (e) {
      AppLogger.info('❌ Update profile error: $e');
      rethrow;
    }
  }

  /// جلب بيانات المستخدم من PostgreSQL
  Future<UserModel?> getUserData(String userId) async {
    try {
      final row =
          await _c.from('users').select().eq('id', userId).maybeSingle();
      if (row == null) return null;
      return userFromRow(Map<String, dynamic>.from(row));
    } catch (e) {
      AppLogger.info('❌ Get user error: $e');
      rethrow;
    }
  }

  /// حذف الحساب: منطقي للصف + خروج كامل.
  /// ملاحظة موثقة: حذف مستخدم Auth نفسه (حذف فعلي من جدول الهوية) يتطلب
  /// Edge Function بservice_role — لا يُوضع مفتاح service_role في التطبيق.
  /// (راجع SUPABASE_SETUP_GUIDE.md — بند الحذف)
  Future<void> deleteAccount() async {
    try {
      final uid = _c.auth.currentUser?.id;
      if (uid == null) throw Exception('No user logged in');

      final now = DateTime.now().millisecondsSinceEpoch;
      await _c.from('users').update({
        'is_deleted': true,
        'deleted_at': now,
        'updated_at': now,
        'sync_status': 'synced',
      }).eq('id', uid);

      await _c.auth.signOut();
      AppLogger.info('✅ Account removed (soft) + signed out');
    } catch (e) {
      AppLogger.info('❌ Delete account error: $e');
      rethrow;
    }
  }

  String _encodeSchools(List<String> schools) {
    // JSON array — نفس صياغة مخطط SQL (نص)
    return '[${schools.map((s) => '"${s.replaceAll('"', r'\"')}"').join(',')}]';
  }
}
