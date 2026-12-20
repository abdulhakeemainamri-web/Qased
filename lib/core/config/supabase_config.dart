/// إعداد Supabase — جاهز للتفعيل لاحقًا بقيم حقيقية من مشروعك.
///
/// قواعد أمان صارمة (مثبتة في المواصفة):
/// - **لا مفاتيح وهمية أو تجريبية في الكود أبدًا.**
/// - القيم الحقيقية تأتي من متغيرات البيئة عند البناء:
///   ```sh
///   flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///               --dart-define=SUPABASE_ANON_KEY=eyJ...
///   ```
/// - المفتاح السري (service_role) **لا يُوضع في التطبيق أبدًا** — يبقى في
///   الخادم/CI فقط.
///
/// التفعيل الكامل (بعد مراجعة `SUPABASE_SETUP_GUIDE.md`):
/// 1. إنشاء مشروع Supabase + تشغيل ملفات `supabase/migrations/*.sql`.
/// 2. تمرير القيم عبر `--dart-define` (أو CI secrets).
/// 3. تنفيذ `isConfigured == true` ثم تبديل تنفيذ `RemoteDataSource`
///    من Firebase إلى Supabase خلف نفس الواجهات (طبقة المستودعات لا تتغير).
class SupabaseConfig {
  SupabaseConfig._();

  /// رابط المشروع — يُمرَّر عند البناء، فارغ افتراضيًا (غير مفعّل)
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  /// المفتاح العام (anon) — يُمرَّر عند البناء، فارغ افتراضيًا (غير مفعّل)
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  /// هل التفعيل مكتمل؟ (بلا قيم حقيقية → لا يتصل بشيء أبدًا)
  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// رفض صريح لأي استخدام قبل التفعيل — لا اتصال صامت ولا محاولة وهمية
  static void ensureConfigured() {
    if (!isConfigured) {
      throw StateError(
        'Supabase غير مفعّل: مرّر SUPABASE_URL و SUPABASE_ANON_KEY عبر '
        '--dart-define (راجع SUPABASE_SETUP_GUIDE.md). '
        'لا تضع مفاتيح في الكود.',
      );
    }
  }
}
