import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// سياسة التشغيل التلقائي للفيديو في التغذية — محلية على الجهاز فقط
/// (لا مزامنة سحابية — قرار استخدام الشبكة لكل جهاز على حدة).
///
/// الخيارات:
/// - `off` (الافتراضي): الفيديو لا يبدأ إلا بنقر المستخدم.
/// - `online`: بمجرد فتح التغذية يبدأ أول فيديو مرئي تلقائيًا أيًا كان نوع الشبكة.
/// - `wifi`: مثل `online` لكن فقط على Wi-Fi — لا يستهلك باقة بيانات الجوال.
///   عند تعذر تحديد الشبكة (استثناء من الإضافة) يُعامل الاتصال كأنه غير
///   Wi-Fi ولا يبدأ الفيديو تلقائيًا.
class VideoAutoplayService {
  VideoAutoplayService._();
  static final VideoAutoplayService instance = VideoAutoplayService._();

  static const String disabled = 'off';
  static const String online = 'online';
  static const String wifi = 'wifi';

  static const String defaultPolicy = disabled;
  static const String _key = 'video_autoplay_policy';

  String? _cached;

  /// السياسة الحالية (مخزّنة مؤقتًا بعد أول قراءة).
  Future<String> current() async {
    if (_cached != null) return _cached!;
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getString(_key);
      _cached = (value == disabled || value == online || value == wifi)
          ? value
          : defaultPolicy;
    } catch (_) {
      _cached = defaultPolicy;
    }
    return _cached!;
  }

  /// هل يبدأ الفيديو تلقائيًا وفق السياسة والشبكة الحالية؟
  Future<bool> shouldAutoplay() async {
    final policy = await current();
    if (policy == online) return true;
    if (policy != wifi) return false;
    try {
      final results = await Connectivity().checkConnectivity();
      return results.contains(ConnectivityResult.wifi) ||
          results.contains(ConnectivityResult.ethernet);
    } catch (_) {
      // تعذر اكتشاف نوع الشبكة — لا نفترض Wi-Fi
      return false;
    }
  }

  Future<void> set(String policy) async {
    if (policy != disabled && policy != online && policy != wifi) return;
    _cached = policy;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, policy);
    } catch (_) {}
  }

  /// للاختبارات: مسح الكاش الثابت.
  static void resetCacheForTesting() => instance._cached = null;
}
