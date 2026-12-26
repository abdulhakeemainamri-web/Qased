import 'package:supabase_flutter/supabase_flutter.dart';

/// معالج أخطاء المصادقة — تحويل أخطاء Supabase Auth إلى رسائل عربية واضحة.
/// (سابقًا كان firebase_auth — نُقل بالكامل مع مرحلة S2).
class AuthErrorHandler {
  /// تحويل أي خطأ مصادقة إلى رسالة عربية مناسبة للمستخدم
  static String getErrorMessage(dynamic error) {
    // خطأ Supabase Auth
    if (error is AuthException) {
      return _handleSupabaseAuth(error);
    }

    // خطأ البوابة (Supabase غير مفعّل) أو استثناءات أخرى برسالة عربية
    if (error is Exception) {
      final message = error.toString();

      if (message.contains('Supabase غير مفعّل')) {
        return message; // رسالة البوابة نفسها — واضحة وعربية
      }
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
      if (message.contains('تفعيل')) {
        return message.replaceFirst('Exception: ', '');
      }

      // الرسالة الأصلية إذا لم تطابق أي شيء
      return message.replaceFirst('Exception: ', '');
    }

    // خطأ غير متوقع
    return 'حدث خطأ غير متوقع. يرجى المحاولة مجدداً.';
  }

  /// رسالة تقنية للمطوّر (سجلات AppLogger) — بلا تهذيب للعرض
  static String getDeveloperMessage(dynamic error) {
    if (error is AuthException) {
      return 'AuthException(${error.code ?? 'unknown'}): ${error.message}';
    }
    return error.toString();
  }

  /// معالجة أخطاء Supabase Auth (أكواد gotrue)
  static String _handleSupabaseAuth(AuthException e) {
    final code = (e.code ?? '').toLowerCase();

    switch (code) {
      case 'invalid_credentials':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة. يرجى المحاولة مجدداً.';

      case 'user_already_exists':
        return 'هذا البريد الإلكتروني مسجل بالفعل. يرجى استخدام بريد آخر أو تسجيل الدخول.';

      case 'email_not_confirmed':
        return 'البريد الإلكتروني غير مفعل. تحقق من بريدك وافتح رابط التفعيل أولًا.';

      case 'weak_password':
        return 'كلمة المرور ضعيفة جداً. استخدم 8 أحرف على الأقل مع أحرف كبيرة وأرقام.';

      case 'validation_failed':
        return 'البيانات المدخلة غير صحيحة. يرجى التحقق والمحاولة مجدداً.';

      case 'overdue_send_rate_limit':
      case 'rate_limit_exceeded':
      case 'email_rate_limit_exceeded':
        return 'عدد محاولات كثير جداً. يرجى الانتظار قليلاً قبل المحاولة مجدداً.';

      case 'provider_email_needs_verification':
      case 'session_not_found':
        return 'انتهت الجلسة أو تحتاج التحقق. يرجى تسجيل الدخول مجدداً.';

      case 'unexpected_failure':
      case 'request_timeout':
        return 'تعذر الاتصال بخادم المصادقة. تحقق من اتصالك وحاول مجدداً.';

      default:
        if (e.message.isNotEmpty) {
          return 'تعذر إتمام العملية: ${e.message}';
        }
        return 'حدث خطأ في المصادقة. يرجى المحاولة مجدداً.';
    }
  }
}
