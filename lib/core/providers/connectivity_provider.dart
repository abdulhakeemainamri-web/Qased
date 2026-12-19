import 'package:flutter/material.dart';
import '../services/connectivity_service.dart';

class ConnectivityProvider extends ChangeNotifier {
  final ConnectivityService _connectivityService = ConnectivityService();
  
  bool _isOnline = true;
  
  ConnectivityProvider() {
    _initializeConnectivity();
  }
  
  bool get isOnline => _isOnline;
  bool get isOffline => !_isOnline;
  
  Future<void> _initializeConnectivity() async {
    _isOnline = await _connectivityService.checkConnectivity();
    notifyListeners();
    
    _connectivityService.startListening((isOnline) {
      _isOnline = isOnline;
      notifyListeners();
    });
  }
  
  Future<void> checkConnection() async {
    final wasOnline = _isOnline;
    _isOnline = await _connectivityService.checkConnectivity();
    
    if (wasOnline != _isOnline) {
      notifyListeners();
    }
  }
}
