import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import '../services/auth_error_handler.dart';
import '../services/offline_data_service.dart';
import '../services/connectivity_service.dart';
import '../models/user_model.dart';
import 'package:qased/core/services/app_logger.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final SessionService _sessionService = SessionService();
  final OfflineDataService _offlineData = OfflineDataService();
  final ConnectivityService _connectivity = ConnectivityService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSignUp = false;
  bool _isInitialized = false;
  bool _isOnline = true;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;
  bool get isSignUp => _isSignUp;
  bool get isInitialized => _isInitialized;
  String? get currentUserId => _currentUser?.id;
  bool get isOnline => _isOnline;

  Future<void> initializeAuth() async {
    try {
      _isLoading = true;
      _isOnline = await _connectivity.checkConnectivity();
      notifyListeners();

      final savedUser = await _sessionService.getUserSession();

      if (savedUser != null) {
        if (_isOnline) {
          final isValid = await _sessionService.isSessionValid();
          if (isValid) {
            _currentUser = savedUser;
            await _offlineData.cacheUser(savedUser);
            AppLogger.info('✅ Session restored for: ${savedUser.email}');
          } else {
            await _sessionService.clearSession();
            _currentUser = null;
            AppLogger.info('⚠️ Session expired, cleared');
          }
        } else {
          _currentUser = savedUser;
          AppLogger.info('⏳ Using offline session for: ${savedUser.email}');
        }
      } else {
        final cachedUser = await _offlineData.getCachedUser(savedUser?.id ?? '');
        if (cachedUser != null && !_isOnline) {
          _currentUser = cachedUser;
          AppLogger.info('✅ Using cached user offline: ${cachedUser.email}');
        }
      }

      _isInitialized = true;
      _isLoading = false;
      _connectivity.startListening(_onConnectivityChanged);
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Error initializing auth: $e');
      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void _onConnectivityChanged(bool isOnline) {
    _isOnline = isOnline;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    _isSignUp = false;
    notifyListeners();

    try {
      final user = await _authService.signInWithEmail(
        email: email,
        password: password,
      );

      if (user != null) {
        _currentUser = user;
        await _sessionService.saveUserSession(user);
        await _offlineData.cacheUser(user);

        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = AuthErrorHandler.getErrorMessage(e);
      AppLogger.info('⚠️ Sign in error: ${AuthErrorHandler.getDeveloperMessage(e)}');
      
      if (!_isOnline) {
        _errorMessage = 'بدون اتصال - حاول لاحقاً عند الاتصال بالإنترنت';
      }
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String userType,
    String? country,
    String? bio,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _isSignUp = true;
    notifyListeners();

    try {
      final user = await _authService.signUpWithEmail(
        email: email,
        password: password,
        fullName: fullName,
        userType: userType,
        country: country,
        bio: bio,
      );

      if (user != null) {
        _currentUser = user;
        await _sessionService.saveUserSession(user);
        await _offlineData.cacheUser(user);

        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = AuthErrorHandler.getErrorMessage(e);
      AppLogger.info('⚠️ Sign up error: ${AuthErrorHandler.getDeveloperMessage(e)}');
      
      if (!_isOnline) {
        _errorMessage = 'بدون اتصال - حاول لاحقاً عند الاتصال بالإنترنت';
      }
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// تسجيل الخروج
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();

      // مسح الجلسة المحفوظة
      await _sessionService.clearSession();

      _currentUser = null;
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = AuthErrorHandler.getErrorMessage(e);
      AppLogger.info('❌ Sign out error: ${AuthErrorHandler.getDeveloperMessage(e)}');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// إعادة تعيين كلمة المرور
  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.resetPassword(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = AuthErrorHandler.getErrorMessage(e);
      AppLogger.info('❌ Reset password error: ${AuthErrorHandler.getDeveloperMessage(e)}');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// تحديث بيانات المستخدم
  Future<bool> updateProfile({
    String? fullName,
    String? bio,
    String? country,
    String? avatar,
    List<String>? poeticSchools,
  }) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      if (_isOnline) {
        await _authService.updateUserProfile(
          userId: _currentUser!.id,
          fullName: fullName,
          bio: bio,
          country: country,
          avatar: avatar,
          poeticSchools: poeticSchools,
        );
      } else {
        // Offline: Record pending sync
        final updates = <String, dynamic>{};
        if (fullName != null) updates['name'] = fullName;
        if (bio != null) updates['bio'] = bio;
        if (country != null) updates['country'] = country;
        if (avatar != null) updates['avatar'] = avatar;
        if (poeticSchools != null) updates['poeticSchools'] = poeticSchools;
        
        await _offlineData.recordPendingSettingsSync(updates);
        AppLogger.info('✅ Profile update queued offline');
      }

      // تحديث البيانات المحلية
      _currentUser = _currentUser!.copyWith(
        name: fullName,
        country: country,
        bio: bio,
        avatar: avatar,
        poeticSchools: poeticSchools,
      );
      
      // تحديث الكاش المحلي
      await _offlineData.cacheUser(_currentUser!);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = AuthErrorHandler.getErrorMessage(e);
      AppLogger.info('❌ Update profile error: ${AuthErrorHandler.getDeveloperMessage(e)}');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// حذف الحساب
  Future<bool> deleteAccount() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.deleteAccount();
      _currentUser = null;
      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = AuthErrorHandler.getErrorMessage(e);
      AppLogger.info('❌ Delete account error: ${AuthErrorHandler.getDeveloperMessage(e)}');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// مسح الخطأ
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
