import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';
import 'mock_auth_service.dart';
import 'auth_error_handler.dart';
import 'package:qased/core/services/app_logger.dart';

/// خدمة المصادقة والتحقق من المستخدمين
/// تحتوي على fallback إلى MockAuthService عند فشل الشبكة في وضع التطوير
class AuthService {
  static final AuthService _instance = AuthService._internal();

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  final FirebaseAuth _auth = FirebaseService().auth;
  final FirebaseFirestore _firestore = FirebaseService().firestore;
  final MockAuthService _mockAuth = MockAuthService();
  
  // يمكن تفعيل هذا في وضع التطوير فقط
  static const bool _useMockAuthInDevelopment = true;

  /// Stream للاستماع لتغييرات حالة المستخدم
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// الحصول على المستخدم الحالي
  User? get currentUser => _auth.currentUser;

  /// التحقق من تسجيل الدخول
  bool get isAuthenticated => _auth.currentUser != null;

  /// تسجيل دخول بـ Email و Password
  Future<UserModel?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credentials = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // جلب بيانات المستخدم من Firestore
      final userDoc =
          await _firestore.collection('users').doc(credentials.user!.uid).get();

      if (userDoc.exists) {
        AppLogger.info('✅ Sign in successful: ${credentials.user!.email}');
        return UserModel.fromJson(userDoc.data()!);
      }
      
      return null;
    } on FirebaseAuthException catch (e) {
      // عند فشل الشبكة في وضع التطوير، استخدم Mock Auth
      if (AuthErrorHandler.isNetworkError(e) && _useMockAuthInDevelopment) {
        AppLogger.info('⚠️ Network error detected. Falling back to Mock Auth for development...');
        try {
          return await _mockAuth.signInWithEmail(
            email: email,
            password: password,
          );
        } catch (mockError) {
          AppLogger.info('❌ Mock sign in error: $mockError');
          throw Exception(AuthErrorHandler.getErrorMessage(mockError));
        }
      }
      
      AppLogger.info('❌ Sign in error: ${e.message}');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    } catch (e) {
      AppLogger.info('❌ Unexpected error: $e');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    }
  }

  /// إنشاء حساب جديد بـ Email و Password
  Future<UserModel?> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String userType, // "poet" أو "reader"
    String? country,
    String? bio,
  }) async {
    try {
      // إنشاء المستخدم
      final credentials = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final userId = credentials.user!.uid;

      // تحويل userType النصي إلى Enum
      final userTypeEnum =
          userType.toLowerCase() == 'poet' ? UserType.poet : UserType.reader;

      // إنشاء بيانات المستخدم
      final newUser = UserModel(
        id: userId,
        name: fullName,
        email: email,
        avatar: '',
        userType: userTypeEnum,
        country: country ?? '',
        bio: bio ?? '',
        createdAt: DateTime.now(),
      );

      // حفظ البيانات في Firestore
      await _firestore.collection('users').doc(userId).set(newUser.toJson());

      AppLogger.info('✅ Sign up successful: $email');
      return newUser;
    } on FirebaseAuthException catch (e) {
      // عند فشل الشبكة في وضع التطوير، استخدم Mock Auth
      if (AuthErrorHandler.isNetworkError(e) && _useMockAuthInDevelopment) {
        AppLogger.info('⚠️ Network error detected. Falling back to Mock Auth for development...');
        try {
          return await _mockAuth.signUpWithEmail(
            email: email,
            password: password,
            fullName: fullName,
            userType: userType,
            country: country,
            bio: bio,
          );
        } catch (mockError) {
          AppLogger.info('❌ Mock sign up error: $mockError');
          throw Exception(AuthErrorHandler.getErrorMessage(mockError));
        }
      }
      
      AppLogger.info('❌ Sign up error: ${e.message}');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    } catch (e) {
      AppLogger.info('❌ Unexpected error: $e');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    }
  }

  /// تسجيل الخروج
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _mockAuth.signOut();
      AppLogger.info('✅ User signed out');
    } catch (e) {
      AppLogger.info('❌ Sign out error: $e');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    }
  }

  /// إعادة تعيين كلمة المرور
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      AppLogger.info('✅ Password reset email sent to: $email');
    } on FirebaseAuthException catch (e) {
      // عند فشل الشبكة في وضع التطوير، استخدم Mock Auth
      if (AuthErrorHandler.isNetworkError(e) && _useMockAuthInDevelopment) {
        AppLogger.info('⚠️ Network error detected. Falling back to Mock Auth for development...');
        try {
          return await _mockAuth.resetPassword(email);
        } catch (mockError) {
          AppLogger.info('❌ Mock reset password error: $mockError');
          throw Exception(AuthErrorHandler.getErrorMessage(mockError));
        }
      }
      
      AppLogger.info('❌ Reset password error: ${e.message}');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    } catch (e) {
      AppLogger.info('❌ Unexpected error: $e');
      throw Exception(AuthErrorHandler.getErrorMessage(e));
    }
  }

  /// تحديث بيانات المستخدم
  Future<void> updateUserProfile({
    required String userId,
    String? fullName,
    String? bio,
    String? country,
    String? avatar,
    List<String>? poeticSchools,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (fullName != null) updates['name'] = fullName; // Note: Model uses 'name', Firestore likely 'name' or 'fullName'. Check Model.
      if (bio != null) updates['bio'] = bio;
      if (country != null) updates['country'] = country;
      if (avatar != null) updates['avatar'] = avatar;
      if (poeticSchools != null) updates['poeticSchools'] = poeticSchools;

      await _firestore.collection('users').doc(userId).update(updates);
      AppLogger.info('✅ Profile updated');
    } catch (e) {
      AppLogger.info('❌ Update profile error: $e');
      rethrow;
    }
  }

  /// جلب بيانات المستخدم
  Future<UserModel?> getUserData(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();

      if (userDoc.exists) {
        return UserModel.fromJson(userDoc.data()!);
      }
    } catch (e) {
      AppLogger.info('❌ Get user error: $e');
      rethrow;
    }
    return null;
  }

  /// حذف الحساب
  Future<void> deleteAccount() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('No user logged in');

      // حذف بيانات المستخدم من Firestore
      await _firestore.collection('users').doc(userId).delete();

      // حذف الحساب
      await _auth.currentUser?.delete();
      AppLogger.info('✅ Account deleted');
    } catch (e) {
      AppLogger.info('❌ Delete account error: $e');
      rethrow;
    }
  }
}
