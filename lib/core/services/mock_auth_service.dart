import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import 'package:qased/core/services/app_logger.dart';

/// MockAuthService - محاكاة المصادقة للتطوير والاختبار
/// يحاكي سلوك Firebase Auth بدون الاتصال بالإنترنت
class MockAuthService {
  static final MockAuthService _instance = MockAuthService._internal();

  factory MockAuthService() {
    return _instance;
  }

  MockAuthService._internal();

  final Map<String, MockUser> _mockUsers = {};
  MockUser? _currentUser;

  /// الحصول على المستخدم الحالي
  UserModel? get currentUser => _currentUser?.toUserModel();

  /// التحقق من تسجيل الدخول
  bool get isAuthenticated => _currentUser != null;

  /// تسجيل دخول بـ Email و Password (محاكاة)
  Future<UserModel?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(milliseconds: 800));

    final trimmedEmail = email.trim().toLowerCase();

    // التحقق من صحة البيانات
    if (!_isValidEmail(trimmedEmail)) {
      throw Exception('البريد الإلكتروني غير صحيح');
    }

    if (password.isEmpty) {
      throw Exception('كلمة المرور مطلوبة');
    }

    // البحث عن المستخدم في التخزين المؤقت
    if (!_mockUsers.containsKey(trimmedEmail)) {
      throw Exception('البريد الإلكتروني أو كلمة المرور غير صحيحة');
    }

    final user = _mockUsers[trimmedEmail]!;

    if (user.password != password) {
      throw Exception('البريد الإلكتروني أو كلمة المرور غير صحيحة');
    }

    _currentUser = user;
    AppLogger.info('✅ Mock Sign in successful: $trimmedEmail');
    return user.toUserModel();
  }

  /// إنشاء حساب جديد بـ Email و Password (محاكاة)
  Future<UserModel?> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String userType, // "poet" أو "reader"
    String? country,
    String? bio,
  }) async {
    // محاكاة تأخير الشبكة
    await Future.delayed(const Duration(milliseconds: 800));

    final trimmedEmail = email.trim().toLowerCase();

    // التحقق من صحة البيانات
    if (!_isValidEmail(trimmedEmail)) {
      throw Exception('البريد الإلكتروني غير صحيح');
    }

    if (password.length < 8) {
      throw Exception('كلمة المرور ضعيفة جداً (8 أحرف على الأقل)');
    }

    if (fullName.trim().isEmpty) {
      throw Exception('الاسم مطلوب');
    }

    if (_mockUsers.containsKey(trimmedEmail)) {
      throw Exception('البريد الإلكتروني مسجل بالفعل');
    }

    // إنشاء مستخدم جديد
    final userId = const Uuid().v4();
    final userTypeEnum =
        userType.toLowerCase() == 'poet' ? UserType.poet : UserType.reader;

    final newMockUser = MockUser(
      id: userId,
      name: fullName.trim(),
      email: trimmedEmail,
      password: password,
      avatar: '',
      userType: userTypeEnum,
      bio: bio ?? '',
      country: country ?? '',
      createdAt: DateTime.now(),
    );

    _mockUsers[trimmedEmail] = newMockUser;
    _currentUser = newMockUser;

    AppLogger.info('✅ Mock Sign up successful: $trimmedEmail');
    return newMockUser.toUserModel();
  }

  /// تسجيل الخروج
  Future<void> signOut() async {
    _currentUser = null;
    AppLogger.info('✅ Mock User signed out');
  }

  /// إعادة تعيين كلمة المرور (محاكاة)
  Future<void> resetPassword(String email) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final trimmedEmail = email.trim().toLowerCase();

    if (!_isValidEmail(trimmedEmail)) {
      throw Exception('البريد الإلكتروني غير صحيح');
    }

    if (!_mockUsers.containsKey(trimmedEmail)) {
      throw Exception('البريد الإلكتروني غير مسجل');
    }

    // محاكاة إرسال رسالة إعادة تعيين
    AppLogger.info('✅ Mock Password reset email sent to: $trimmedEmail');
  }

  /// تحديث بيانات المستخدم
  Future<void> updateUserProfile({
    required String userId,
    String? fullName,
    String? bio,
    String? country,
  }) async {
    if (_currentUser?.id != userId) {
      throw Exception('لا يمكن تحديث بيانات مستخدم آخر');
    }

    if (fullName != null) {
      _currentUser = _currentUser!.copyWith(name: fullName);
    }
    if (bio != null) {
      _currentUser = _currentUser!.copyWith(bio: bio);
    }
    if (country != null) {
      _currentUser = _currentUser!.copyWith(country: country);
    }

    AppLogger.info('✅ Mock Profile updated');
  }

  /// جلب بيانات المستخدم
  Future<UserModel?> getUserData(String userId) async {
    final user = _mockUsers.values.firstWhere(
      (u) => u.id == userId,
      orElse: () => null as dynamic,
    );
    return (user as MockUser?)?.toUserModel();
  }

  /// حذف الحساب
  Future<void> deleteAccount() async {
    if (_currentUser == null) {
      throw Exception('لا يوجد مستخدم مسجل دخول');
    }

    _mockUsers.removeWhere((key, value) => value.id == _currentUser!.id);
    _currentUser = null;
    AppLogger.info('✅ Mock Account deleted');
  }

  /// التحقق من صحة البريد الإلكتروني
  bool _isValidEmail(String email) {
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    return emailRegex.hasMatch(email);
  }

  /// إضافة مستخدم نموذجي للاختبار
  void addMockUser({
    required String email,
    required String password,
    required String name,
    String userType = 'poet',
  }) {
    final trimmedEmail = email.trim().toLowerCase();
    if (!_mockUsers.containsKey(trimmedEmail)) {
      final userTypeEnum =
          userType.toLowerCase() == 'poet' ? UserType.poet : UserType.reader;
      _mockUsers[trimmedEmail] = MockUser(
        id: const Uuid().v4(),
        name: name,
        email: trimmedEmail,
        password: password,
        avatar: '',
        userType: userTypeEnum,
        bio: '',
        country: '',
        createdAt: DateTime.now(),
      );
    }
  }
}

/// نموذج المستخدم الوهمي
class MockUser {
  final String id;
  final String name;
  final String email;
  final String password;
  final String avatar;
  final UserType userType;
  final String bio;
  final String country;
  final DateTime createdAt;

  MockUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.avatar,
    required this.userType,
    required this.bio,
    required this.country,
    required this.createdAt,
  });

  /// تحويل إلى نموذج المستخدم الفعلي
  UserModel toUserModel() {
    return UserModel(
      id: id,
      name: name,
      email: email,
      avatar: avatar,
      userType: userType,
      bio: bio,
      country: country,
      createdAt: createdAt,
    );
  }

  /// نسخ مع تحديثات اختيارية
  MockUser copyWith({
    String? name,
    String? bio,
    String? country,
    String? avatar,
  }) {
    return MockUser(
      id: id,
      name: name ?? this.name,
      email: email,
      password: password,
      avatar: avatar ?? this.avatar,
      userType: userType,
      bio: bio ?? this.bio,
      country: country ?? this.country,
      createdAt: createdAt,
    );
  }
}
