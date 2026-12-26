import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import 'app_logger.dart';

/// استثناء صريح: Supabase غير مفعّل — لا اتصال صامت ولا محاولة وهمية.
/// تُعرض رسالته للمستخدم كما هي (أو عبر AuthErrorHandler).
class SupabaseNotConfiguredException implements Exception {
  const SupabaseNotConfiguredException();

  @override
  String toString() =>
      'Supabase غير مفعّل: مرّر SUPABASE_URL و SUPABASE_ANON_KEY عبر '
      '--dart-define (راجع SUPABASE_SETUP_GUIDE.md). لا تضع مفاتيح في الكود.';
}

/// بوابة عميل Supabase — تهيئة مشروطة بـ [SupabaseConfig].
///
/// - غير مفعّل (بلا قيم حقيقية): التطبيق يعمل محليًا بالكامل، وأي نداء
///   سحابي يرمي [SupabaseNotConfiguredException] — طابور المزامنة يعيد
///   المحاولة لاحقًا، وطبقة المستودعات لا تتأثر (تعمل على SQLite).
/// - مفعّل: نفس الواجهات تتحدث مع PostgreSQL/Storage/Auth عبر العميل.
class SupabaseService {
  SupabaseService._();

  static final SupabaseService instance = SupabaseService._();

  factory SupabaseService() => instance;

  bool _initialized = false;

  /// هل العميل جاهز للاستعمال فعلًا؟
  bool get isReady => _initialized && SupabaseConfig.isConfigured;

  /// العميل — يرمي [SupabaseNotConfiguredException] قبل التفعيل.
  SupabaseClient get client {
    if (!SupabaseConfig.isConfigured) {
      throw const SupabaseNotConfiguredException();
    }
    if (!_initialized) {
      throw StateError('Supabase.initialize() لم يُستدعَّ بعد في main()');
    }
    return Supabase.instance.client;
  }

  /// تهيئة عند الإقلاع — صامتة عند عدم التفعيل (وضع محلي فقط).
  /// تُستدعى من main() بعد تهيئة الطبقة المحلية.
  Future<bool> initialize() async {
    if (_initialized) return true;
    if (!SupabaseConfig.isConfigured) {
      AppLogger.info(
          'ℹ️ Supabase not configured — local-only mode (no cloud calls)');
      return false;
    }
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      // المفتاح العام نفسه (المسمى الجديد في supabase_flutter ≥2.15)
      publishableKey: SupabaseConfig.supabaseAnonKey,
    );
    _initialized = true;
    AppLogger.success('Supabase initialized (cloud layer active)');
    return true;
  }
}
