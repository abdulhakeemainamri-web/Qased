import 'package:flutter/foundation.dart';
import 'dart:async';
import 'offline_data_service.dart';
import 'connectivity_service.dart';
import 'firestore_service.dart';
import 'interactions_service.dart';
import 'package:qased/core/services/app_logger.dart';

class SyncService extends ChangeNotifier {
  final OfflineDataService _offlineData = OfflineDataService();
  final ConnectivityService _connectivity = ConnectivityService();
  final FirestoreService _firestore = FirestoreService();
  final InteractionsService _interactions = InteractionsService();
  
  bool _isSyncing = false;
  String? _syncError;
  int _syncedItems = 0;
  
  int _retryCount = 0;
  static const int _maxRetries = 5;
  Timer? _retryTimer;
  
  bool get isSyncing => _isSyncing;
  String? get syncError => _syncError;
  int get syncedItems => _syncedItems;
  int get retryCount => _retryCount;
  
  SyncService() {
    _connectivity.startListening(_onConnectivityChanged);
  }
  
  void _onConnectivityChanged(bool isOnline) {
    if (isOnline && !_isSyncing) {
      _retryTimer?.cancel();
      _retryCount = 0;
      syncAll();
    }
  }
  
  Future<void> syncAll({String? userId}) async {
    if (_isSyncing) return;
    
    try {
      _isSyncing = true;
      _syncError = null;
      _syncedItems = 0;
      notifyListeners();
      
      AppLogger.info('🔄 بدء المزامنة الشاملة... (محاولة ${_retryCount + 1})');
      
      await Future.wait([
        _syncLikes(userId),
        _syncSaves(userId),
        _syncComments(userId),
        _syncSettings(userId),
      ]);
      
      _retryCount = 0;
      AppLogger.info('✅ اكتملت المزامنة: $_syncedItems عنصر');
    } catch (e) {
      _syncError = 'خطأ في المزامنة: $e';
      AppLogger.info('❌ خطأ في المزامنة: $e');
      
      if (_retryCount < _maxRetries) {
        await _scheduleRetry();
      } else {
        _syncError = 'فشلت المزامنة بعد $_maxRetries محاولات. الرجاء التحقق من الاتصال.';
        AppLogger.info('❌ فشل الجدول الزمني للإعادة بعد $_maxRetries محاولات');
      }
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }
  
  Future<void> _scheduleRetry() async {
    _retryCount++;
    final delaySec = (1 << _retryCount).clamp(1, 60);
    AppLogger.info('⏳ إعادة محاولة المزامنة بعد $delaySec ثانية (محاولة $_retryCount من $_maxRetries)');
    
    _retryTimer?.cancel();
    _retryTimer = Timer(Duration(seconds: delaySec), () {
      if (!_isSyncing) {
        syncAll();
      }
    });
  }
  
  Future<void> _syncLikes(String? userId) async {
    try {
      final pending = await _offlineData.getPendingLikes();
      if (pending.isEmpty) return;
      
      final synced = <String>[];
      
      for (final item in pending) {
        try {
          final parts = item.split(':');
          final poemId = parts[0];
          final user = parts[1];
          final isLike = parts.length > 2 ? parts[2] == 'true' : true;
          
          if (userId != null && user != userId) continue;
          
          if (isLike) {
            await _interactions.likePoem(poemId, user);
          } else {
            await _interactions.unlikePoem(poemId, user);
          }
          
          synced.add(item);
          _syncedItems++;
        } catch (e) {
          AppLogger.info('⚠️ خطأ في مزامنة الإعجاب: $item - $e');
        }
      }
      
      await _offlineData.clearPendingLikes(synced);
      AppLogger.info('✅ تم مزامنة ${synced.length} إعجاب');
    } catch (e) {
      AppLogger.info('❌ خطأ في مزامنة الإعجابات: $e');
      rethrow;
    }
  }
  
  Future<void> _syncSaves(String? userId) async {
    try {
      final pending = await _offlineData.getPendingSaves();
      if (pending.isEmpty) return;
      
      final synced = <String>[];
      
      for (final item in pending) {
        try {
          final parts = item.split(':');
          final poemId = parts[0];
          final user = parts[1];
          final isSave = parts.length > 2 ? parts[2] == 'true' : true;
          
          if (userId != null && user != userId) continue;
          
          if (isSave) {
            await _interactions.savePoem(poemId, user);
          } else {
            await _interactions.unsavePoem(poemId, user);
          }
          
          synced.add(item);
          _syncedItems++;
        } catch (e) {
          AppLogger.info('⚠️ خطأ في مزامنة الحفظ: $item - $e');
        }
      }
      
      await _offlineData.clearPendingSaves(synced);
      AppLogger.info('✅ تم مزامنة ${synced.length} حفظ');
    } catch (e) {
      AppLogger.info('❌ خطأ في مزامنة الحفظ: $e');
      rethrow;
    }
  }
  
  Future<void> _syncComments(String? userId) async {
    try {
      final pending = await _offlineData.getPendingComments();
      if (pending.isEmpty) return;
      
      final syncedIds = <String>[];
      
      for (final comment in pending) {
        try {
          final poemId = comment['poemId'] as String;
          final user = comment['userId'] as String;
          final commentId = comment['id'] as String?;
          
          if (userId != null && user != userId) continue;
          
          await _interactions.addComment(
            poemId: poemId,
            userId: user,
            userName: comment['userName'] as String,
            userImage: comment['userImage'] as String?,
            content: comment['content'] as String,
          );
          
          if (commentId != null) {
            syncedIds.add(commentId);
          }
          _syncedItems++;
        } catch (e) {
          AppLogger.info('⚠️ خطأ في مزامنة التعليق: $e');
        }
      }
      
      if (syncedIds.isNotEmpty) {
        await _offlineData.clearPendingComments(syncedIds);
        AppLogger.info('✅ تم مزامنة ${syncedIds.length} تعليق');
      }
    } catch (e) {
      AppLogger.info('❌ خطأ في مزامنة التعليقات: $e');
      rethrow;
    }
  }
  
  Future<void> _syncSettings(String? userId) async {
    try {
      final pending = await _offlineData.getPendingSettings();
      if (pending.isEmpty) return;
      
      if (userId != null) {
        await _firestore.updateUserProfile(userId, pending);
        await _offlineData.clearPendingSettings();
        _syncedItems++;
        AppLogger.info('✅ تم مزامنة الإعدادات');
      }
    } catch (e) {
      AppLogger.info('❌ خطأ في مزامنة الإعدادات: $e');
      rethrow;
    }
  }
  
  Future<bool> isConnected() async {
    return await _connectivity.checkConnectivity();
  }
  
  @override
  void dispose() {
    _retryTimer?.cancel();
    _connectivity.dispose();
    super.dispose();
  }
}
