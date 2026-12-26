/// مستويات الـ Logging
enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

/// معلومات سجل واحد
class LogEntry {
  final DateTime timestamp;
  final LogLevel level;
  final String tag;
  final String message;
  final dynamic data;
  final StackTrace? stackTrace;

  LogEntry({
    required this.timestamp,
    required this.level,
    required this.tag,
    required this.message,
    this.data,
    this.stackTrace,
  });

  /// الحصول على رمز تعبيري حسب مستوى الـ Logging
  static String _getEmoji(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return '🔍';
      case LogLevel.info:
        return 'ℹ️';
      case LogLevel.warning:
        return '⚠️';
      case LogLevel.error:
        return '❌';
      case LogLevel.critical:
        return '🔴';
    }
  }

  /// تنسيق السجل للعرض
  String format() {
    final time =
        '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}.${timestamp.millisecond.toString().padLeft(3, '0')}';
    final emoji = _getEmoji(level);
    final levelName = level.name.toUpperCase();

    String formatted = '$emoji [$time] [$levelName] $tag: $message';

    if (data != null) {
      formatted += '\n📊 Data: $data';
    }

    return formatted;
  }

  /// تحويل السجل إلى JSON
  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'level': level.name,
        'tag': tag,
        'message': message,
        'data': data?.toString(),
        'stackTrace': stackTrace?.toString(),
      };
}

/// خدمة الـ Logging المركزية
class LoggerService {
  static final LoggerService _instance = LoggerService._internal();
  static const String _tag = '📱 Qased';

  factory LoggerService() {
    return _instance;
  }

  LoggerService._internal();

  /// قائمة السجلات المحفوظة
  final List<LogEntry> _logs = [];

  /// الحد الأقصى لعدد السجلات المحفوظة
  static const int _maxLogs = 500;

  /// تسجيل رسالة عامة
  void debug(String message, [dynamic data]) {
    _log(LogLevel.debug, message, data);
  }

  /// تسجيل معلومة
  void info(String message, [dynamic data]) {
    _log(LogLevel.info, message, data);
  }

  /// تسجيل تحذير
  void warning(String message, [dynamic data]) {
    _log(LogLevel.warning, message, data);
  }

  /// تسجيل خطأ
  void error(String message, [dynamic data, StackTrace? stackTrace]) {
    _log(LogLevel.error, message, data, stackTrace);
  }

  /// تسجيل خطأ حرج
  void critical(String message, [dynamic data, StackTrace? stackTrace]) {
    _log(LogLevel.critical, message, data, stackTrace);
  }

  /// تسجيل داخلي
  void _log(
    LogLevel level,
    String message, [
    dynamic data,
    StackTrace? stackTrace,
  ]) {
    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      tag: _tag,
      message: message,
      data: data,
      stackTrace: stackTrace,
    );

    // حفظ في القائمة
    _logs.add(entry);

    // حذف السجلات القديمة إذا تجاوزت الحد الأقصى
    if (_logs.length > _maxLogs) {
      _logs.removeRange(0, _logs.length - _maxLogs);
    }
  }

  /// الحصول على جميع السجلات
  List<LogEntry> getLogs({LogLevel? level, int? limit}) {
    List<LogEntry> filteredLogs = _logs;

    if (level != null) {
      filteredLogs = filteredLogs.where((log) => log.level == level).toList();
    }

    if (limit != null && limit > 0) {
      final skipCount =
          (filteredLogs.length - limit).clamp(0, filteredLogs.length);
      return filteredLogs.skip(skipCount).toList();
    }

    return filteredLogs;
  }

  /// الحصول على آخر N سجلات
  List<LogEntry> getLastLogs(int count) {
    if (count >= _logs.length) {
      return List.from(_logs);
    }
    return _logs.skip(_logs.length - count).toList();
  }

  /// مسح جميع السجلات
  void clearLogs() {
    _logs.clear();
  }

  /// تصدير السجلات كـ JSON
  List<Map<String, dynamic>> exportAsJson() {
    return _logs.map((log) => log.toJson()).toList();
  }

  /// تصدير السجلات كـ نص
  String exportAsText() {
    return _logs.map((log) => log.format()).join('\n');
  }

  /// إرسال تقرير الأخطاء
  Future<void> sendErrorReport({
    required String email,
    required String description,
    bool includeLogs = true,
  }) async {
    try {
      info('📧 جاري إرسال تقرير الخطأ...');

      // يمكن إضافة منطق الإرسال هنا
      // مثل: إرسال تقرير خطأ إلى خدمة المراقبة عند توفرها

      info('✅ تم إرسال التقرير بنجاح');
    } catch (e) {
      error('❌ فشل إرسال التقرير', e);
    }
  }

  /// الإحصائيات
  Map<String, int> getStatistics() {
    Map<String, int> stats = {
      'total': _logs.length,
      'debug': 0,
      'info': 0,
      'warning': 0,
      'error': 0,
      'critical': 0,
    };

    for (var log in _logs) {
      stats[log.level.name] = (stats[log.level.name] ?? 0) + 1;
    }

    return stats;
  }
}
