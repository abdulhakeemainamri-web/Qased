import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/config/supabase_config.dart';

/// حماية قاعدة "لا مفاتيح وهمية": بدون --dart-define لا يكون التطبيق
/// مفعّلًا أبدًا، وensureConfigured يرفض صراحة بدل الاتصال الصامت.
void main() {
  group('SupabaseConfig', () {
    test('بدون قيم بيئية: غير مفعّل', () {
      expect(SupabaseConfig.supabaseUrl, isEmpty,
          reason: 'لا URL افتراضي — لا مفاتيح في الكود');
      expect(SupabaseConfig.supabaseAnonKey, isEmpty,
          reason: 'لا مفتاح افتراضي — لا مفاتيح في الكود');
      expect(SupabaseConfig.isConfigured, isFalse);
    });

    test('ensureConfigured يرفض بوضوح قبل التفعيل (لا اتصال صامت)', () {
      expect(
        () => SupabaseConfig.ensureConfigured(),
        throwsStateError,
        reason: 'يجب أن يرمي StateError وشرح كيفية التفعيل',
      );
    });
  });
}
