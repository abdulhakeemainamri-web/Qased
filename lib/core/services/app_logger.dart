// ignore_for_file: avoid_print

class AppLogger {
  static const String _prefix = 'Qased';

  static void debug(String message) {
    print('$_prefix [DEBUG] $message');
  }

  static void info(String message) {
    print('$_prefix [INFO] $message');
  }

  static void warning(String message) {
    print('$_prefix [WARNING] $message');
  }

  static void error(String message, [StackTrace? stackTrace]) {
    print('$_prefix [ERROR] $message');
    if (stackTrace != null) {
      print('StackTrace: $stackTrace');
    }
  }

  static void success(String message) {
    print('$_prefix [SUCCESS] $message');
  }
}
