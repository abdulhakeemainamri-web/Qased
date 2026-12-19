import 'dart:convert';
import '../models/poem_model.dart';
import '../models/user_model.dart';
import '../models/comment_model.dart';
import 'local_storage_service.dart';
import 'package:qased/core/services/app_logger.dart';

class OfflineDataService {
  static final OfflineDataService _instance = OfflineDataService._internal();
  final LocalStorageService _localStorage = LocalStorageService();
  
  static const String _cachedPoemsKey = 'cached_poems';
  static const String _cachedPoemsByPoetKey = 'cached_poems_by_poet_';
  static const String _cachedUserKey = 'cached_user_';
  static const String _cachedUsersKey = 'cached_users';
  static const String _cachedCommentsKey = 'cached_comments_';
  static const String _cacheTimestampKey = 'cache_timestamp_';
  static const String _pendingLikesKey = 'pending_likes';
  static const String _pendingSavesKey = 'pending_saves';
  static const String _pendingCommentsKey = 'pending_comments';
  static const String _settingsSyncKey = 'settings_sync_queue';
  static const int _cacheExpiryHours = 24;
  
  factory OfflineDataService() {
    return _instance;
  }
  
  OfflineDataService._internal();
  
  // ==================== القصائد ====================
  
  Future<void> cachePoems(List<PoemModel> poems) async {
    try {
      final jsonList = poems.map((p) => jsonEncode(p.toJson())).toList();
      await _localStorage.saveStringList(_cachedPoemsKey, jsonList);
      await _updateTimestamp(_cachedPoemsKey);
      AppLogger.info('✅ Cached ${poems.length} poems');
    } catch (e) {
      AppLogger.info('❌ Error caching poems: $e');
    }
  }
  
  Future<List<PoemModel>> getCachedPoems() async {
    try {
      if (!_isCacheValid(_cachedPoemsKey)) {
        return [];
      }
      
      final jsonList = _localStorage.getStringList(_cachedPoemsKey) ?? [];
      return jsonList
          .map((json) => PoemModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      AppLogger.info('❌ Error retrieving cached poems: $e');
      return [];
    }
  }
  
  Future<void> cachePoemsByPoet(String poetId, List<PoemModel> poems) async {
    try {
      final jsonList = poems.map((p) => jsonEncode(p.toJson())).toList();
      final key = _cachedPoemsByPoetKey + poetId;
      await _localStorage.saveStringList(key, jsonList);
      await _updateTimestamp(key);
      AppLogger.info('✅ Cached ${poems.length} poems for poet: $poetId');
    } catch (e) {
      AppLogger.info('❌ Error caching poems by poet: $e');
    }
  }
  
  Future<List<PoemModel>> getCachedPoemsByPoet(String poetId) async {
    try {
      final key = _cachedPoemsByPoetKey + poetId;
      if (!_isCacheValid(key)) {
        return [];
      }
      
      final jsonList = _localStorage.getStringList(key) ?? [];
      return jsonList
          .map((json) => PoemModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      AppLogger.info('❌ Error retrieving cached poems by poet: $e');
      return [];
    }
  }
  
  // ==================== المستخدمون ====================
  
  Future<void> cacheUser(UserModel user) async {
    try {
      final json = jsonEncode(user.toJson());
      await _localStorage.saveString(_cachedUserKey + user.id, json);
      await _updateTimestamp(_cachedUserKey + user.id);
      AppLogger.info('✅ Cached user: ${user.name}');
    } catch (e) {
      AppLogger.info('❌ Error caching user: $e');
    }
  }
  
  Future<UserModel?> getCachedUser(String userId) async {
    try {
      final key = _cachedUserKey + userId;
      if (!_isCacheValid(key)) {
        return null;
      }
      
      final json = _localStorage.getString(key);
      if (json == null) return null;
      return UserModel.fromJson(jsonDecode(json));
    } catch (e) {
      AppLogger.info('❌ Error retrieving cached user: $e');
      return null;
    }
  }
  
  Future<void> cacheUsers(List<UserModel> users) async {
    try {
      final jsonList = users.map((u) => jsonEncode(u.toJson())).toList();
      await _localStorage.saveStringList(_cachedUsersKey, jsonList);
      await _updateTimestamp(_cachedUsersKey);
      AppLogger.info('✅ Cached ${users.length} users');
    } catch (e) {
      AppLogger.info('❌ Error caching users: $e');
    }
  }
  
  Future<List<UserModel>> getCachedUsers() async {
    try {
      if (!_isCacheValid(_cachedUsersKey)) {
        return [];
      }
      
      final jsonList = _localStorage.getStringList(_cachedUsersKey) ?? [];
      return jsonList
          .map((json) => UserModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      AppLogger.info('❌ Error retrieving cached users: $e');
      return [];
    }
  }
  
  // ==================== التفاعلات ====================
  
  Future<void> recordPendingLike(String poemId, String userId, bool isLike) async {
    try {
      final prefix = '$poemId:$userId:';
      final pending = _localStorage.getStringList(_pendingLikesKey) ?? [];
      
      // Remove any existing pending action for this poem/user
      pending.removeWhere((item) => item.startsWith('$poemId:$userId'));
      
      // Add the new state
      pending.add('$prefix$isLike');
      
      await _localStorage.saveStringList(_pendingLikesKey, pending);
      AppLogger.info('✅ Recorded pending like state: $prefix$isLike');
    } catch (e) {
      AppLogger.info('❌ Error recording pending like: $e');
    }
  }
  
  Future<List<String>> getPendingLikes() async {
    try {
      return _localStorage.getStringList(_pendingLikesKey) ?? [];
    } catch (e) {
      AppLogger.info('❌ Error retrieving pending likes: $e');
      return [];
    }
  }
  
  Future<void> clearPendingLikes(List<String> synced) async {
    try {
      final pending = await getPendingLikes();
      pending.removeWhere((item) => synced.contains(item));
      await _localStorage.saveStringList(_pendingLikesKey, pending);
      AppLogger.info('✅ Cleared ${synced.length} synced likes');
    } catch (e) {
      AppLogger.info('❌ Error clearing pending likes: $e');
    }
  }
  
  Future<void> recordPendingSave(String poemId, String userId, bool isSave) async {
    try {
      final prefix = '$poemId:$userId:';
      final pending = _localStorage.getStringList(_pendingSavesKey) ?? [];
      
      // Remove any existing pending action for this poem/user
      pending.removeWhere((item) => item.startsWith('$poemId:$userId'));
      
      // Add the new state
      pending.add('$prefix$isSave');
      
      await _localStorage.saveStringList(_pendingSavesKey, pending);
      AppLogger.info('✅ Recorded pending save state: $prefix$isSave');
    } catch (e) {
      AppLogger.info('❌ Error recording pending save: $e');
    }
  }
  
  Future<List<String>> getPendingSaves() async {
    try {
      return _localStorage.getStringList(_pendingSavesKey) ?? [];
    } catch (e) {
      AppLogger.info('❌ Error retrieving pending saves: $e');
      return [];
    }
  }
  
  Future<void> clearPendingSaves(List<String> synced) async {
    try {
      final pending = await getPendingSaves();
      pending.removeWhere((item) => synced.contains(item));
      await _localStorage.saveStringList(_pendingSavesKey, pending);
      AppLogger.info('✅ Cleared ${synced.length} synced saves');
    } catch (e) {
      AppLogger.info('❌ Error clearing pending saves: $e');
    }
  }
  
  Future<void> recordPendingComment(String poemId, Map<String, dynamic> comment) async {
    try {
      final pending = _localStorage.getStringList(_pendingCommentsKey) ?? [];
      pending.add(jsonEncode({...comment, 'poemId': poemId}));
      await _localStorage.saveStringList(_pendingCommentsKey, pending);
      AppLogger.info('✅ Recorded pending comment for poem: $poemId');
    } catch (e) {
      AppLogger.info('❌ Error recording pending comment: $e');
    }
  }
  
  Future<List<Map<String, dynamic>>> getPendingComments() async {
    try {
      final pending = _localStorage.getStringList(_pendingCommentsKey) ?? [];
      return pending.map((item) => jsonDecode(item) as Map<String, dynamic>).toList();
    } catch (e) {
      AppLogger.info('❌ Error retrieving pending comments: $e');
      return [];
    }
  }
  
  Future<void> clearPendingComments(List<String> syncedIds) async {
    try {
      final pending = _localStorage.getStringList(_pendingCommentsKey) ?? [];
      
      pending.removeWhere((item) {
        try {
          final map = jsonDecode(item) as Map<String, dynamic>;
          // Check for 'id' or 'tempId' or however it's stored
          final id = map['id'] as String?;
          return id != null && syncedIds.contains(id);
        } catch (e) {
          return false;
        }
      });
      
      await _localStorage.saveStringList(_pendingCommentsKey, pending);
      AppLogger.info('✅ Cleared ${syncedIds.length} synced comments');
    } catch (e) {
      AppLogger.info('❌ Error clearing pending comments: $e');
    }
  }
  
  // ==================== تخزين التعليقات ====================
  
  Future<void> cacheComments(String poemId, List<CommentModel> comments) async {
    try {
      final jsonList = comments.map((c) => jsonEncode(c.toJson())).toList();
      await _localStorage.saveStringList(_cachedCommentsKey + poemId, jsonList);
      await _updateTimestamp(_cachedCommentsKey + poemId);
      AppLogger.info('✅ Cached ${comments.length} comments for poem: $poemId');
    } catch (e) {
      AppLogger.info('❌ Error caching comments: $e');
    }
  }
  
  Future<List<CommentModel>> getCachedComments(String poemId) async {
    try {
      final key = _cachedCommentsKey + poemId;
      if (!_isCacheValid(key)) {
        return [];
      }
      
      final jsonList = _localStorage.getStringList(key) ?? [];
      return jsonList
          .map((json) => CommentModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      AppLogger.info('❌ Error retrieving cached comments: $e');
      return [];
    }
  }
  
  // ==================== الإعدادات ====================
  
  Future<void> recordPendingSettingsSync(Map<String, dynamic> settings) async {
    try {
      final pending = _localStorage.getString(_settingsSyncKey) ?? '{}';
      final map = jsonDecode(pending) as Map<String, dynamic>;
      map.addAll(settings);
      await _localStorage.saveString(_settingsSyncKey, jsonEncode(map));
      AppLogger.info('✅ Recorded pending settings sync');
    } catch (e) {
      AppLogger.info('❌ Error recording pending settings: $e');
    }
  }
  
  Future<Map<String, dynamic>> getPendingSettings() async {
    try {
      final pending = _localStorage.getString(_settingsSyncKey) ?? '{}';
      return jsonDecode(pending) as Map<String, dynamic>;
    } catch (e) {
      AppLogger.info('❌ Error retrieving pending settings: $e');
      return {};
    }
  }
  
  Future<void> clearPendingSettings() async {
    try {
      await _localStorage.remove(_settingsSyncKey);
      AppLogger.info('✅ Cleared pending settings');
    } catch (e) {
      AppLogger.info('❌ Error clearing pending settings: $e');
    }
  }
  
  // ==================== تنظيف ====================
  
  Future<void> clearPoemCache() async {
    try {
      await _localStorage.remove(_cachedPoemsKey);
      await _localStorage.remove(_cacheTimestampKey + _cachedPoemsKey);
      AppLogger.info('✅ Cleared poem cache');
    } catch (e) {
      AppLogger.info('❌ Error clearing poem cache: $e');
    }
  }
  
  Future<void> clearAllCache() async {
    try {
      await clearPoemCache();
      await _localStorage.remove(_cachedUsersKey);
      await _localStorage.remove(_cacheTimestampKey + _cachedUsersKey);
      AppLogger.info('✅ Cleared all cache');
    } catch (e) {
      AppLogger.info('❌ Error clearing all cache: $e');
    }
  }
  
  // ==================== مساعدات ====================
  
  Future<void> _updateTimestamp(String key) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      await _localStorage.saveString(_cacheTimestampKey + key, timestamp);
    } catch (e) {
      AppLogger.info('❌ Error updating timestamp: $e');
    }
  }
  
  bool _isCacheValid(String key) {
    try {
      final timestampStr = _localStorage.getString(_cacheTimestampKey + key);
      if (timestampStr == null) return false;
      
      final timestamp = int.parse(timestampStr);
      final now = DateTime.now().millisecondsSinceEpoch;
      final ageHours = (now - timestamp) / (1000 * 60 * 60);
      
      return ageHours < _cacheExpiryHours;
    } catch (e) {
      return false;
    }
  }
}
