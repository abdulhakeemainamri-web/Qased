import 'package:flutter/foundation.dart';

/// مدير تشغيل الوسائط — يمنع تداخل الصوت بين عدة مشغّلات على الشاشة الواحدة.
///
/// التصميم: أبسط بنية ممكنة (بلا فئات مستمدة، بلا Streams عالمية):
/// كل مشغّل يسجّل دالة «إيقاف» باسمه، وعند بدء تشغيل مشغّل يُفعّل
/// [activate] فيستدعي إيقاف كل المسجلين الآخرين. صفحة التغذية تتضمن
/// عشرات المشغّلات الكسولة — هذا يضمن أن صوتاً واحداً فقط يعمل في أي لحظة.
///
/// ملاحظة: تسجيل/إلغاء التسجيل يحدث في initState/dispose لكل مشغّل؛
/// والمسجّل المتوقّف لا يُستدعى (يُحذف من الخريطة عند dispose).
class MediaPlaybackManager {
  MediaPlaybackManager._();

  static final MediaPlaybackManager instance = MediaPlaybackManager._();

  static int _seq = 0;

  /// معرّف فريد لكل نسخة مشغّل (لأغراض التسجيل الداخلي فقط).
  String newPlayerId() => 'media-player-${++_seq}';

  final Map<String, VoidCallback> _pauseCallbacks = <String, VoidCallback>{};
  String? _activeId;

  /// المعرّف النشط حالياً (null إن لم يكن هناك شيء قيد التشغيل).
  String? get activeId => _activeId;

  /// يسجّل دالة توقف لمشغّل — تُستدعى عند تفعيل مشغّل آخر.
  void register(String id, VoidCallback onPause) {
    _pauseCallbacks[id] = onPause;
  }

  /// يلغي تسجيل مشغّل (عند dispose) ويُفرغ النشاط إن كان هو النشط.
  void unregister(String id) {
    _pauseCallbacks.remove(id);
    if (_activeId == id) _activeId = null;
  }

  /// يوقف كل المشغّلات المسجّلة دون تغيير «النشط» — يُستدعى عند فتح
  /// صفحة تغطّي الخلاصة كاملة (صفحة تفاصيل القصيدة) فيتوقف صوت
  /// الفيديو التلقائي خلفها حتى لو لم تُشغّل التفاصيل وسائط.
  void pauseAll() {
    for (final entry in _pauseCallbacks.entries) {
      try {
        entry.value();
      } catch (_) {
        // مشغّل متعثر لا يجب أن يسكت الباقي
      }
    }
    _activeId = null;
  }

  /// يُعلّم [id] كمشغّل نشط ويوقف كل الآخرين المسجلين.
  void activate(String id) {
    if (_activeId == id) return;
    _activeId = id;
    for (final entry in _pauseCallbacks.entries) {
      if (entry.key == id) continue;
      try {
        entry.value();
      } catch (_) {
        // مشغّل واحد متعثر لا يجب أن يسكت الآخرين — نتجاهل خطأه
      }
    }
  }

  /// يُفرغ النشاط إذا كان [id] هو المشغّل النشط (إيقاف/اكتمال).
  void deactivate(String id) {
    if (_activeId == id) _activeId = null;
  }
}
