import 'dart:async';
import 'dart:io';
import 'package:qased/core/services/app_logger.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  
  bool _isOnline = true;
  StreamController<bool>? _connectivityController;
  
  factory ConnectivityService() {
    return _instance;
  }
  
  ConnectivityService._internal();
  
  bool get isOnline => _isOnline;
  bool get isOffline => !_isOnline;

  /// ضبط يدوي للحالة (الاختبارات/وضع الطيران اليدوي) — لا يستدعي الشبكة.
  /// `checkConnectivity()` يعيد للوضع الحقيقي في أي فحص لاحق.
  set isOnline(bool value) {
    if (_isOnline != value) {
      _isOnline = value;
      _connectivityController?.add(value);
    }
  }
  
  Stream<bool> get connectivityStream => _connectivityController?.stream ?? Stream.value(_isOnline);
  
  Future<bool> checkConnectivity() async {
    try {
      final internet = await _tryPing();
      if (_isOnline != internet) {
        _isOnline = internet;
        _connectivityController?.add(_isOnline);
      }
      return _isOnline;
    } catch (e) {
      AppLogger.info('❌ Connectivity check error: $e');
      _isOnline = false;
      _connectivityController?.add(false);
      return false;
    }
  }
  
  Future<bool> _tryPing() async {
    try {
      final result = await Future.wait([
        _checkGoogle(),
        _checkCloudflare(),
      ], eagerError: true);
      return result.any((element) => element);
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> _checkGoogle() async {
    try {
      final socket = await Socket.connect('8.8.8.8', 53,
          timeout: const Duration(seconds: 3));
      socket.destroy();
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> _checkCloudflare() async {
    try {
      final socket = await Socket.connect('1.1.1.1', 53,
          timeout: const Duration(seconds: 3));
      socket.destroy();
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Timer? _watchdog;

  StreamSubscription<bool> startListening(Function(bool) onChanged) {
    _connectivityController ??= StreamController<bool>.broadcast();
    final sub = connectivityStream.listen(onChanged);

    // مؤقّت مراقبة واحد فقط (سابقًا: مؤقّت جديد مع كل مستمع = تسريب)
    _watchdog ??= Timer.periodic(const Duration(seconds: 10), (_) {
      checkConnectivity();
    });
    return sub;
  }

  void dispose() {
    _watchdog?.cancel();
    _watchdog = null;
    _connectivityController?.close();
    _connectivityController = null;
  }
}
