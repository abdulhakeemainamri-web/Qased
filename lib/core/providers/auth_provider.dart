import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import '../services/auth_error_handler.dart';
import '../services/offline_data_service.dart';
import '../services/connectivity_service.dart';
import '../services/media_storage_service.dart';
import '../services/storage_upload_service.dart';
import '../models/user_model.dart';
import '../data/di/service_locator.dart';
import 'package:qased/core/services/app_logger.dart';

/// حالات المصادقة الصريحة (بدون محاكاة أو جلسات وهمية):
/// - authenticated: جلسة موثّقة على الخادم
/// - offlineAuthenticated: جلسة محفوظة لكن لم تُتحقق (لا اتصال)
/// - localOnly: بيانات محلية فقط WITHOUT جلسة — ليست إثبات مصادقة
/// - expired: الجلسة انتهت ويجب إعادة تسجيل الدخول
/// - unauthenticated / initializing
enum AuthStatus {
  initializing,
  authenticated,
  offlineAuthenticated,
  localOnly,
  expired,
  unauthenticated,
}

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
  bool _avatarSyncInFlight = false;

  AuthStatus _status = AuthStatus.initializing;

  AuthStatus get status => _status;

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

      if (savedUser != null && await _sessionService.isLocalSession()) {
        // جلسة محلية صريحة (localOnly) — لا تُطالَب السحابة ولا تُعرض
        // كمصادقة سحابية مهما كان وضع الاتصال
        _currentUser = savedUser;
        _status = AuthStatus.localOnly;
        await _activateUser(savedUser);
        AppLogger.info('✅ Local session restored: ${savedUser.email}');
      } else if (savedUser != null) {
        if (_isOnline) {
          final isValid = await _sessionService.isSessionValid();
          if (isValid) {
            _currentUser = savedUser;
            _status = AuthStatus.authenticated;
            await _offlineData.cacheUser(savedUser);
            await _activateUser(savedUser);
            AppLogger.info('✅ Session restored for: ${savedUser.email}');
          } else {
            await _sessionService.clearSession();
            _currentUser = null;
            _status = AuthStatus.expired;
            _deactivateUser();
            AppLogger.info('⚠️ Session expired, cleared');
          }
        } else {
          _currentUser = savedUser;
          _status = AuthStatus.offlineAuthenticated;
          await _activateUser(savedUser);
          AppLogger.info('⏳ Using offline session for: ${savedUser.email}');
        }
      } else {
        final cachedUser = await _offlineData.getCachedUser(savedUser?.id ?? '');
        if (cachedUser != null && !_isOnline) {
          // بيانات محلية فقط — ليست إثبات مصادقة (localOnly صريح)
          _currentUser = cachedUser;
          _status = AuthStatus.localOnly;
          await _activateUser(cachedUser);
          AppLogger.info(
              '✅ Local-only user (no server session): ${cachedUser.email}');
        } else {
          _status = AuthStatus.unauthenticated;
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
    final wasOffline = !_isOnline;
    _isOnline = isOnline;
    notifyListeners();
    if (isOnline && wasOffline) {
      // مهمة خلفية: رفع الصورة الشخصية المحلية المعلقة ثم إعادة إدراج
      // التحديث بطابور المزامنة — الفشل لا يفقد الصورة ولا الجلسة،
      // وتُعاد المحاولة مع كل عودة اتصال (محلية أولًا).
      unawaited(_syncPendingAvatar());
    }
  }

  /// رفع الصورة الشخصية المحلية المعلقة للسحابة عند عودة الاتصال.
  Future<void> _syncPendingAvatar() async {
    if (_avatarSyncInFlight) return;
    final user = _currentUser;
    if (user == null) return;
    if (_status == AuthStatus.localOnly) return; // حساب محلي صريح — لا سحابة
    final avatar = user.avatar;
    if (MediaStorageService.classifyRef(avatar) != MediaRefKind.localFile) {
      return; // صورة شبكة أو لا شيء — لا حاجة لرفع
    }
    _avatarSyncInFlight = true;
    try {
      final file = File(MediaStorageService.stripFileScheme(avatar));
      if (!await file.exists()) {
        AppLogger.info('⚠️ Local avatar file missing — بقاء المسار المحلي للعرض');
        return;
      }
      final remoteUrl =
          await StorageUploadService().uploadProfilePhoto(file, user.id);
      // حفظ محلي + طابور مزامنة (payload مدمج) — بلا فقدان أو تكرار
      await updateProfile(avatar: remoteUrl);
      AppLogger.info('✅ Local profile avatar synced to cloud');
    } catch (e) {
      AppLogger.info('⚠️ Profile avatar sync deferred (offline/failure): $e');
    } finally {
      _avatarSyncInFlight = false;
    }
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
        _status = AuthStatus.authenticated;
        await _sessionService.saveUserSession(user);
        await _offlineData.cacheUser(user);
        await _activateUser(user);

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
        _status = AuthStatus.authenticated;
        await _sessionService.saveUserSession(user);
        await _offlineData.cacheUser(user);
        await _activateUser(user);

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

  /// إنشاء حساب محلي صريح (وضع التطوير) — يُحفظ في SQLite فقط بحالة
  /// `local_only` بدون أي رفع للسحابة. تُستدعى هذه الطريقة فقط بعد موافقة
  /// المستخدم الصريحة على عرض الفشل السحابي (لا fallback تلقائي)، والحالة
  /// النهائية `localOnly` — ليست إثبات مصادقة سحابية. لا تُخزَّن كلمة مرور.
  Future<bool> signUpLocal({
    required String email,
    required String fullName,
    required String userType,
    String? country,
    String? bio,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = UserModel(
        id: 'local_${const Uuid().v4()}',
        name: fullName,
        email: email.trim(),
        avatar: '',
        userType:
            userType.toLowerCase() == 'poet' ? UserType.poet : UserType.reader,
        country: country ?? '',
        bio: bio ?? '',
        createdAt: DateTime.now(),
      );

      await ServiceLocator.instance.usersRepository.createLocalAccount(user);
      await _sessionService.saveUserSession(user, isLocal: true);
      await _offlineData.cacheUser(user);

      _currentUser = user;
      _status = AuthStatus.localOnly;
      await _activateUser(user);

      AppLogger.info('✅ Local account created (dev): ${user.email}');
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = AuthErrorHandler.getErrorMessage(e);
      AppLogger.info('❌ Local sign up error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// تسجيل دخول محلي بحساب موجود على هذا الجهاز — بلا كلمة مرور سحابية
  /// (لا تُخزَّن كلمات مرور محلية). الحالة الناتجة `localOnly`.
  Future<bool> signInLocal(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await ServiceLocator.instance.usersRepository
          .findLocalAccountByEmail(email);

      if (user == null) {
        _errorMessage = 'لا يوجد حساب محلي بهذا البريد على هذا الجهاز';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await _sessionService.saveUserSession(user, isLocal: true);
      await _offlineData.cacheUser(user);

      _currentUser = user;
      _status = AuthStatus.localOnly;
      await _activateUser(user);

      AppLogger.info('✅ Local sign in: ${user.email}');
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = AuthErrorHandler.getErrorMessage(e);
      AppLogger.info('❌ Local sign in error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// تسجيل الخروج
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      final isLocal = await _sessionService.isLocalSession();
      if (!isLocal) {
        // جلسة سحابية — إلغاء الجلسة لدى Supabase. فشل السحابة (وضع التطوير)
        // لا يمنع الخروج المحلي أبدًا.
        try {
          await _authService.signOut();
        } catch (e) {
          AppLogger.info('⚠️ Cloud sign out failed, local logout continues: $e');
        }
      }

      // مسح الجلسة المحفوظة
      await _sessionService.clearSession();

      _currentUser = null;
      _status = AuthStatus.unauthenticated;
      _deactivateUser();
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
    String? username,
  }) async {
    if (_currentUser == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      // 1) محلي أولًا: SQLite (صف + طابور مزامنة) — يعمل دون إنترنت
      _currentUser = _currentUser!.copyWith(
        name: fullName,
        country: country,
        bio: bio,
        avatar: avatar,
        poeticSchools: poeticSchools,
        username: username,
      );
      await ServiceLocator.instance.usersRepository
          .saveProfile(_currentUser!);
      await _offlineData.cacheUser(_currentUser!);

      // 2) تحديث فوري للخادم عند التوفر (السلوك القديم محفوظ)
      // صورة محلية معلّقة بالمزامنة لا تُرسل للخادم أبدًا (مسار جهاز لا
      // يعني شيئًا لسيرفر) — تبقى محليًا وتُلتقط عند عودة الاتصال
      if (_isOnline) {
        final serverAvatar =
            (avatar != null && avatar.startsWith('http')) ? avatar : null;
        try {
          await _authService.updateUserProfile(
            userId: _currentUser!.id,
            fullName: fullName,
            bio: bio,
            country: country,
            avatar: serverAvatar,
            poeticSchools: poeticSchools,
            username: username,
          );
        } catch (e) {
          AppLogger.info(
              '⚠️ Server profile update deferred to sync queue: $e');
        }
      }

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
      final isLocal = await _sessionService.isLocalSession();
      if (isLocal) {
        // حساب محلي — حذف محلي كامل دون لمس السحابة (لا وجود له هناك)
        final userId = _currentUser?.id;
        if (userId != null) {
          await ServiceLocator.instance.usersRepository
              .deleteLocalAccount(userId);
        }
        await _sessionService.clearSession();
        _currentUser = null;
        _status = AuthStatus.unauthenticated;
        _deactivateUser();
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return true;
      }

      await _authService.deleteAccount();
      _currentUser = null;
      _status = AuthStatus.unauthenticated;
      _deactivateUser();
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

  // ==================== ربط المستودعات ====================

  /// تفعيل مستخدم: ربط المستودعات بمعرّفه + ضمان صف محلي (SQLite).
  /// البيانات المحلية وحدها لا تُثبت المصادقة — الحالة الصريحة `_status` هي
  /// المرجع، و`localOnly` لا تُعامل كـ authenticated.
  Future<void> _activateUser(UserModel user) async {
    try {
      final locator = ServiceLocator.instance;
      if (!locator.isInitialized) return;
      locator.poemsRepository.currentUserId = user.id;
      locator.socialRepository.currentUserId = user.id;
      locator.archiveRepository.currentUserId = user.id;
      locator.usersRepository.currentUserId = user.id;
      locator.notificationsRepository.currentUserId = user.id;
      locator.miscRepository.currentUserId = user.id;

      final existing = await locator.usersRepository.getUser(user.id);
      if (existing == null) {
        await locator.usersRepository.createUser(user);
      }

      // ترحيل أقسام التخزين القديم التي تحتاج معرّف المستخدم
      // (recent_searches + settings_sync_queue) — قابل للاستئناف
      locator.migrateLegacyData(userId: user.id);
    } catch (e) {
      AppLogger.info('⚠️ activateUser local binding error: $e');
    }
  }

  /// إلغاء ربط المستودعات (خروج) — البيانات المحلية تبقى للقراءة دون إنترنت
  void _deactivateUser() {
    try {
      final locator = ServiceLocator.instance;
      if (!locator.isInitialized) return;
      locator.poemsRepository.currentUserId = null;
      locator.socialRepository.currentUserId = null;
      locator.archiveRepository.currentUserId = null;
      locator.usersRepository.currentUserId = null;
      locator.notificationsRepository.currentUserId = null;
      locator.miscRepository.currentUserId = null;
    } catch (e) {
      AppLogger.info('⚠️ deactivateUser error: $e');
    }
  }

  /// مسح الخطأ
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
