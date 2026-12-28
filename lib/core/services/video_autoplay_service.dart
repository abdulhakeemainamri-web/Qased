import 'package:shared_preferences/shared_preferences.dart';

/// سياسة التشغيل التلقائي للفيديو في التغذية — محلية على الجهاز فقط
/// (لا مزامنة سحابية — قرار استخدام الشبكة لكل جهاز على حدة).
///
/// الخيارات الحالية:
/// - `off` (الافتراضي): الفيديو لا يبدأ إلا بنقر المستخدم.
/// - `online`: بمجرد فتح التغذية يبدأ أول فيديو مرئي تلقائيًا.
///
/// **قيد موثق**: خيار «عند Wi-Fi فقط» يتطلب حزمة تكشف نوع الشبكة
/// (مثل connectivity_plus) غير المثبتة في المشروع، ولا تُضاف دون موافقة
/// صريحة و`pub get` ناجح على جهاز المستخدم. إلى حينها الخياران
/// الصادقان هما أعلاه — لا نعامل أي اتصال كـ Wi-Fi ولا ندّعي خلاف ذلك.
class VideoAutoplayService {
  VideoAutoplayService._();
  static final VideoAutoplayService instance = VideoAutoplayService._();

  static const String disabled = 'off';
  static const String online = 'online';

  static const String defaultPolicy = disabled;
  static const String _key = 'video_autoplay_policy';

  String? _cached;

  /// السياسة الحالية (مخزّنة مؤقتًا بعد أول قراءة).
  Future<String> current() async {
    if (_cached != null) return _cached!;
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_key);
      _cached = (value == disabled || value == online) ? value : defaultPolicy;
    } catch (_) {
      _cached = defaultPolicy;
    }
    return _cached!;
  }

  /// هل يبدأ الفيديو تلقائيًا عند توفر الاتصال؟
  Future<bool> shouldAutoplay() async => (await current()) == online;

  Future<void> set(String policy) async {
    if (policy != disabled && policy != online) return;
    _cached = policy;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, policy);
    } catch (_) {}
  }

  /// للاختبارات: مسح الكاش الثابت.
  static void resetCacheForTesting() => instance._cached = null;
}
