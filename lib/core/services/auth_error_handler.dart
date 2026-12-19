import 'package:firebase_auth/firebase_auth.dart';

/// معالج أخطاء المصادقة - تحويل أخطاء Firebase إلى رسائل عربية واضحة
class AuthErrorHandler {
  /// تحويل أخطاء Firebase إلى رسائل عربية
  static String getErrorMessage(dynamic error) {
    // إذا كان الخطأ FirebaseAuthException
    if (error is FirebaseAuthException) {
      return _handleFirebaseAuthException(error);
    }

    // إذا كان خطأ عام
    if (error is Exception) {
      final message = error.toString();

      // البحث عن رسائل الخطأ المحددة مسبقاً
      if (message.contains('البريد الإلكتروني غير صحيح')) {
        return 'البريد الإلكتروني المدخل غير صحيح. يرجى التحقق من الصيغة.';
      }
      if (message.contains('مسجل بالفعل')) {
        return 'هذا البريد الإلكتروني مسجل بالفعل. يرجى استخدام بريد آخر أو تسجيل الدخول.';
      }
      if (message.contains('كلمة المرور ضعيفة')) {
        return 'كلمة المرور ضعيفة جداً. استخدم 8 أحرف على الأقل مع أحرف كبيرة وأرقام.';
      }
      if (message.contains('غير صحيحة')) {
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة. يرجى المحاولة مجدداً.';
      }

      // الرسالة الأصلية إذا لم تطابق أي شيء
      return message.replaceFirst('Exception: ', '');
    }

    // خطأ غير متوقع
    return 'حدث خطأ غير متوقع. يرجى المحاولة مجدداً.';
  }

  /// معالجة أخطاء FirebaseAuthException
  static String _handleFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً. استخدم 8 أحرف على الأقل مع أحرف كبيرة وأرقام وعلامات ترقيم.';

      case 'email-already-in-use':
        return 'هذا البريد الإلكتروني مسجل بالفعل. يرجى استخدام بريد آخر أو تسجيل الدخول.';

      case 'invalid-email':
        return 'البريد الإلكتروني المدخل غير صحيح. يرجى التحقق من الصيغة.';

      case 'user-disabled':
        return 'تم تعطيل هذا الحساب. يرجى التواصل مع الدعم الفني.';

      case 'user-not-found':
        return 'لم يتم العثور على حساب بهذا البريد الإلكتروني. يرجى التحقق أو إنشاء حساب جديد.';

      case 'wrong-password':
        return 'كلمة المرور غير صحيحة. يرجى المحاولة مجدداً.';

      case 'invalid-credential':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة. يرجى المحاولة مجدداً.';

      case 'account-exists-with-different-credential':
        return 'حساب بهذا البريد موجود بطريقة تسجيل مختلفة.';

      case 'requires-recent-login':
        return 'يجب تسجيل الدخول مرة أخرى لإتمام هذه العملية.';

      case 'credential-already-in-use':
        return 'بيانات المصادقة مستخدمة بالفعل.';

      case 'too-many-requests':
        return 'عدد محاولات كثير جداً. يرجى الانتظار قليلاً قبل المحاولة مجدداً.';

      case 'network-request-failed':
        return 'فشل الاتصال بالإنترنت. يرجى التحقق من اتصالك وحاول مجدداً.';

      case 'operation-not-allowed':
        return 'هذه الطريقة في التسجيل غير متاحة حالياً.';

      case 'cancelled-popup-request':
        return 'تم إلغاء طلب التسجيل.';

      case 'popup-blocked':
        return 'تم حظر نافذة التسجيل المنبثقة. يرجى السماح بالنوافذ المنبثقة.';

      case 'provider-already-linked':
        return 'طريقة التسجيل هذه مرتبطة بالفعل.';

      case 'auth-domain-config-required':
        return 'خطأ في إعداد المصادقة. يرجى التواصل مع الدعم.';

      case 'app-not-authorized':
        return 'التطبيق غير مصرح للعمل مع Firebase.';

      case 'keychain-error':
        return 'خطأ في نظام تخزين المفاتيح. يرجى إعادة محاولة التسجيل.';

      case 'internal-error':
        return 'خطأ داخلي. يرجى محاولة العملية مجدداً.';

      default:
        return 'حدث خطأ في المصادقة: ${e.message ?? e.code}';
    }
  }

  /// التحقق من أن الخطأ متعلق بالشبكة
  static bool isNetworkError(dynamic error) {
    if (error is FirebaseAuthException) {
      return error.code == 'network-request-failed';
    }

    final message = error.toString().toLowerCase();
    return message.contains('network') ||
        message.contains('timeout') ||
        message.contains('unreachable') ||
        message.contains('connection');
  }

  /// التحقق من أن الخطأ متعلق بالبيانات المدخلة
  static bool isValidationError(dynamic error) {
    if (error is FirebaseAuthException) {
      return ['invalid-email', 'weak-password'].contains(error.code);
    }

    final message = error.toString().toLowerCase();
    return message.contains('غير صحيح') ||
        message.contains('ضعيفة') ||
        message.contains('مطلوب');
  }

  /// الحصول على رسالة تطوير (للمطورين فقط)
  static String getDeveloperMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      return 'FirebaseAuthException [${error.code}]: ${error.message}';
    }
    return error.toString();
  }
}
