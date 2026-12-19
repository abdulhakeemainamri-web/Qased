import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/logger_service.dart';

/// أنواع الأخطاء في التطبيق
enum ErrorType {
  network,
  authentication,
  validation,
  notFound,
  unauthorized,
  serverError,
  unknown,
}

/// فئة تمثل خطأ في التطبيق
class AppError implements Exception {
  final String message;
  final String? code;
  final ErrorType type;
  final Exception? originalException;
  final StackTrace? stackTrace;

  AppError({
    required this.message,
    this.code,
    this.type = ErrorType.unknown,
    this.originalException,
    this.stackTrace,
  });

  @override
  String toString() => message;

  /// معلومات تفصيلية عن الخطأ للـ Logging
  Map<String, dynamic> toJson() => {
        'message': message,
        'code': code,
        'type': type.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
}

/// خدمة معالجة الأخطاء والـ Retry Logic
class ErrorHandler {
  static final ErrorHandler _instance = ErrorHandler._internal();

  factory ErrorHandler() {
    return _instance;
  }

  ErrorHandler._internal();

  final _logger = LoggerService();

  /// تحويل استثناء Firebase إلى AppError
  AppError handleFirebaseError(Exception exception, [StackTrace? stackTrace]) {
    String message = 'حدث خطأ غير متوقع';
    String? code;
    ErrorType type = ErrorType.unknown;

    if (exception is FirebaseAuthException) {
      code = exception.code;
      type = ErrorType.authentication;

      switch (exception.code) {
        case 'user-not-found':
          message = 'المستخدم غير موجود';
          break;
        case 'wrong-password':
          message = 'كلمة المرور غير صحيحة';
          break;
        case 'email-already-in-use':
          message = 'البريد الإلكتروني مستخدم بالفعل';
          break;
        case 'invalid-email':
          message = 'البريد الإلكتروني غير صحيح';
          break;
        case 'weak-password':
          message = 'كلمة المرور ضعيفة جداً';
          break;
        case 'user-disabled':
          message = 'الحساب معطل';
          break;
        case 'too-many-requests':
          message = 'محاولات كثيرة جداً، حاول لاحقاً';
          break;
        default:
          message = exception.message ?? message;
      }
    } else if (exception is FirebaseException) {
      code = exception.code;
      type = ErrorType.serverError;

      switch (exception.code) {
        case 'not-found':
          type = ErrorType.notFound;
          message = 'البيانات غير موجودة';
          break;
        case 'permission-denied':
          type = ErrorType.unauthorized;
          message = 'ليس لديك صلاحيات كافية';
          break;
        case 'unavailable':
          message = 'الخدمة غير متاحة حالياً';
          break;
        case 'unauthenticated':
          type = ErrorType.authentication;
          message = 'يرجى تسجيل الدخول أولاً';
          break;
        default:
          message = exception.message ?? message;
      }
    }

    final appError = AppError(
      message: message,
      code: code,
      type: type,
      originalException: exception,
      stackTrace: stackTrace,
    );

    _logger.error('Firebase Error: ${exception.runtimeType}', appError);
    return appError;
  }

  /// معالجة خطأ الشبكة
  AppError handleNetworkError(Exception exception, [StackTrace? stackTrace]) {
    String message = 'خطأ في الاتصال بالشبكة';

    final appError = AppError(
      message: message,
      type: ErrorType.network,
      originalException: exception,
      stackTrace: stackTrace,
    );

    _logger.error('Network Error', appError);
    return appError;
  }

  /// معالجة خطأ التحقق من البيانات
  AppError handleValidationError(String fieldName, String reason) {
    String message = 'خطأ في $fieldName: $reason';

    final appError = AppError(
      message: message,
      type: ErrorType.validation,
    );

    _logger.warning('Validation Error', appError);
    return appError;
  }

  /// إعادة محاولة عملية مع Retry Logic
  Future<T> retry<T>({
    required Future<T> Function() operation,
    int maxAttempts = 3,
    Duration delayBetweenAttempts = const Duration(seconds: 2),
    bool Function(Exception)? shouldRetry,
  }) async {
    Exception? lastException;

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        _logger.info('محاولة #$attempt من $maxAttempts');
        return await operation();
      } on Exception catch (e) {
        lastException = e;

        // التحقق من ما إذا كان يجب إعادة المحاولة
        if (shouldRetry != null && !shouldRetry(e)) {
          rethrow;
        }

        if (attempt < maxAttempts) {
          _logger.warning(
              'فشلت المحاولة #$attempt، انتظار ${delayBetweenAttempts.inSeconds} ثانية...');
          await Future.delayed(delayBetweenAttempts);
        }
      }
    }

    if (lastException != null) {
      throw lastException;
    }

    throw AppError(message: 'فشلت جميع المحاولات');
  }

  /// التعامل مع أي استثناء عام
  AppError handleGenericError(
    dynamic error, [
    StackTrace? stackTrace,
  ]) {
    if (error is AppError) {
      return error;
    } else if (error is FirebaseAuthException || error is FirebaseException) {
      return handleFirebaseError(error as Exception, stackTrace);
    } else if (error is Exception) {
      String message = error.toString();
      if (message.contains('Connection')) {
        return handleNetworkError(error, stackTrace);
      }
    }

    final appError = AppError(
      message: 'حدث خطأ: ${error.toString()}',
      type: ErrorType.unknown,
      originalException: error is Exception ? error : null,
      stackTrace: stackTrace,
    );

    _logger.error('Generic Error', appError);
    return appError;
  }
}
