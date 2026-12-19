import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'firebase_options.dart';
import 'package:qased/core/services/app_logger.dart';

/// خدمة Firebase الرئيسية - تهيئة وإدارة الاتصالات
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();

  factory FirebaseService() {
    return _instance;
  }

  FirebaseService._internal();

  // الحصول على instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Getters للوصول للـ instances
  FirebaseAuth get auth => _auth;
  FirebaseFirestore get firestore => _firestore;
  FirebaseStorage get storage => _storage;

  /// تهيئة Firebase
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      AppLogger.info('✅ Firebase initialized successfully');

      // تهيئة Firebase App Check
      await FirebaseAppCheck.instance.activate(
        androidProvider: AndroidProvider.playIntegrity,
        appleProvider: AppleProvider.appAttest,
      );
      AppLogger.info('✅ Firebase App Check activated');
    } catch (e) {
      AppLogger.info('❌ Firebase initialization error: $e');
      rethrow;
    }
  }

  /// الحصول على المستخدم الحالي
  User? get currentUser => _auth.currentUser;

  /// التحقق من تسجيل الدخول
  bool get isAuthenticated => _auth.currentUser != null;

  /// تسجيل خروج
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      AppLogger.info('✅ User signed out');
    } catch (e) {
      AppLogger.info('❌ Sign out error: $e');
      rethrow;
    }
  }

  /// حذف الحساب
  Future<void> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
      AppLogger.info('✅ Account deleted');
    } catch (e) {
      AppLogger.info('❌ Delete account error: $e');
      rethrow;
    }
  }
}
