import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/poem_model.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';
import 'offline_data_service.dart';
import 'connectivity_service.dart';
import 'package:qased/core/services/app_logger.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();

  factory FirestoreService() {
    return _instance;
  }

  FirestoreService._internal();

  final FirebaseFirestore _firestore = FirebaseService().firestore;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final OfflineDataService _offlineData = OfflineDataService();
  final ConnectivityService _connectivity = ConnectivityService();

  // ==================== القصائد ====================

  /// إضافة قصيدة جديدة
  Future<void> addPoem(PoemModel poem) async {
    try {
      await _firestore.collection('poems').doc(poem.id).set(poem.toJson());
      AppLogger.info('✅ Poem added: ${poem.title}');
    } catch (e) {
      AppLogger.info('❌ Add poem error: $e');
      rethrow;
    }
  }

  Future<List<PoemModel>> getAllPoems({int limit = 10}) async {
    try {
      final isOnline = await _connectivity.checkConnectivity();

      final querySnapshot = await _firestore
          .collection('poems')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      final poems = querySnapshot.docs
          .map((doc) => PoemModel.fromJson(doc.data()))
          .toList();

      if (isOnline) {
        await _offlineData.cachePoems(poems);
      }

      AppLogger.info('✅ Loaded ${poems.length} poems');
      return poems;
    } catch (e) {
      AppLogger.info('⚠️ Failed to load poems from online: $e');

      final cachedPoems = await _offlineData.getCachedPoems();
      if (cachedPoems.isNotEmpty) {
        AppLogger.info('✅ Using cached poems: ${cachedPoems.length}');
        return cachedPoems;
      }

      AppLogger.info('❌ Get poems error: $e');
      return [];
    }
  }

  /// جلب قصائد بناءً على الفلتر
  Future<List<PoemModel>> getPoemsByType(String type, {int limit = 10}) async {
    try {
      final querySnapshot = await _firestore
          .collection('poems')
          .where('poemType', isEqualTo: type)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      final poems = querySnapshot.docs
          .map((doc) => PoemModel.fromJson(doc.data()))
          .toList();

      AppLogger.info('✅ Loaded ${poems.length} poems of type: $type');
      return poems;
    } catch (e) {
      AppLogger.info('❌ Get poems by type error: $e');
      rethrow;
    }
  }

  Future<UserModel?> getUserData(String userId) async {
    try {
      final isOnline = await _connectivity.checkConnectivity();

      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        final user = UserModel.fromJson(doc.data()!);

        if (isOnline) {
          await _offlineData.cacheUser(user);
        }

        AppLogger.info('✅ User data loaded: $userId');
        return user;
      } else {
        throw Exception('User not found');
      }
    } catch (e) {
      AppLogger.info('⚠️ Failed to load user from online: $e');

      final cachedUser = await _offlineData.getCachedUser(userId);
      if (cachedUser != null) {
        AppLogger.info('✅ Using cached user: $userId');
        return cachedUser;
      }

      AppLogger.info('❌ Get user data error: $e');
      return null;
    }
  }

  /// جلب بيانات المستخدم (Stream للتحديثات الفورية) مع دعم Offline Cache
  Stream<UserModel> getUserDataStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots(includeMetadataChanges: true)
        .asyncMap((doc) async {
      if (doc.exists && doc.data() != null) {
        try {
          final user = UserModel.fromJson(doc.data()!);
          await _offlineData.cacheUser(user);
          AppLogger.info('✅ User data stream updated: $userId');
          return user;
        } catch (e) {
          AppLogger.info('⚠️ Error parsing user data: $e');
          final cachedUser = await _offlineData.getCachedUser(userId);
          if (cachedUser != null) {
            AppLogger.info('✅ Fallback to cached user data: $userId');
            return cachedUser;
          }
          rethrow;
        }
      } else {
        final cachedUser = await _offlineData.getCachedUser(userId);
        if (cachedUser != null) {
          AppLogger.info(
              '⚠️ User document not found in Firestore, using cached data: $userId');
          return cachedUser;
        }
        throw Exception(
            'User not found in Firestore and no cached data available');
      }
    });
  }

  /// تحديث بيانات المستخدم
  Future<void> updateUserProfile(
      String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(userId).update(data);
      AppLogger.info('✅ User profile updated: $userId');
    } catch (e) {
      AppLogger.info('❌ Update user profile error: $e');
      rethrow;
    }
  }

  /// رفع صورة المستخدم إلى Firebase Storage
  Future<String> uploadProfilePhoto(File imageFile, String userId) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      
      final paths = [
        'profile_photos/$userId/profile_$timestamp.jpg',
        'users/$userId/profile/$timestamp.jpg',
      ];

      String? downloadUrl;
      FirebaseException? lastError;

      for (final path in paths) {
        try {
          AppLogger.info('📤 Attempting upload to: $path');
          final ref = _storage.ref(path);

          final uploadTask = await ref
              .putFile(
                imageFile,
                SettableMetadata(
                  contentType: 'image/jpeg',
                  customMetadata: {'uploadedAt': timestamp.toString()},
                ),
              )
              .timeout(const Duration(seconds: 30));

          downloadUrl = await uploadTask.ref.getDownloadURL();
          AppLogger.info('✅ Profile photo uploaded: $downloadUrl');
          return downloadUrl;
        } on FirebaseException catch (e) {
          lastError = e;
          AppLogger.info('⚠️ Upload failed for path $path: ${e.message}');
          if (path != paths.last) continue;
        } catch (e) {
          AppLogger.info('⚠️ Upload failed for path $path: $e');
          if (path != paths.last) continue;
        }
      }

      if (downloadUrl != null) return downloadUrl;

      final errorMsg = lastError?.message ?? 'Upload failed for all paths';
      if (errorMsg.contains('404') || errorMsg.contains('not found')) {
        AppLogger.info(
            '❌ Storage bucket issue: $errorMsg. Check Storage bucket configuration.');
      }
      throw Exception('Failed to upload profile photo: $errorMsg');
    } catch (e) {
      AppLogger.info('❌ Upload profile photo error: $e');
      if (e.toString().contains('PERMISSION_DENIED')) {
        AppLogger.info('⚠️ Check Firebase Storage rules for user access.');
      }
      rethrow;
    }
  }

  /// حذف صورة المستخدم القديمة من Firebase Storage
  Future<void> deleteProfilePhoto(String userId) async {
    try {
      final ref = _storage.ref().child('profile_photos/$userId/profile.jpg');
      await ref.delete();
      AppLogger.info('✅ Profile photo deleted');
    } catch (e) {
      AppLogger.info('⚠️ Delete profile photo error: $e');
    }
  }

  Future<List<PoemModel>> getPoetPoems(String poetId, {int limit = 20}) async {
    try {
      final isOnline = await _connectivity.checkConnectivity();

      final querySnapshot = await _firestore
          .collection('poems')
          .where('poetId', isEqualTo: poetId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      final poems = querySnapshot.docs
          .map((doc) => PoemModel.fromJson(doc.data()))
          .toList();

      if (isOnline) {
        await _offlineData.cachePoemsByPoet(poetId, poems);
      }

      AppLogger.info('✅ Loaded ${poems.length} poems for poet: $poetId');
      return poems;
    } catch (e) {
      AppLogger.info('⚠️ Failed to load poet poems from online: $e');

      final cachedPoems = await _offlineData.getCachedPoemsByPoet(poetId);
      if (cachedPoems.isNotEmpty) {
        AppLogger.info('✅ Using cached poems for poet: $poetId');
        return cachedPoems;
      }

      AppLogger.info('❌ Get poet poems error: $e');
      return [];
    }
  }

  /// جلب قصيدة واحدة
  Future<PoemModel?> getPoem(String poemId) async {
    try {
      final doc = await _firestore.collection('poems').doc(poemId).get();

      if (doc.exists) {
        AppLogger.info('✅ Poem loaded: $poemId');
        return PoemModel.fromJson(doc.data()!);
      }
    } catch (e) {
      AppLogger.info('❌ Get poem error: $e');
      rethrow;
    }
    return null;
  }

  /// تحديث القصيدة
  Future<void> updatePoem(String poemId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('poems').doc(poemId).update(data);
      AppLogger.info('✅ Poem updated: $poemId');
    } catch (e) {
      AppLogger.info('❌ Update poem error: $e');
      rethrow;
    }
  }

  /// حذف القصيدة
  Future<void> deletePoem(String poemId) async {
    try {
      await _firestore.collection('poems').doc(poemId).delete();
      AppLogger.info('✅ Poem deleted: $poemId');
    } catch (e) {
      AppLogger.info('❌ Delete poem error: $e');
      rethrow;
    }
  }

  // ==================== الإعجابات ====================

  Future<void> likePoem(String poemId, String userId) async {
    try {
      final isOnline = await _connectivity.checkConnectivity();

      if (!isOnline) {
        await _offlineData.recordPendingLike(poemId, userId, true);
        AppLogger.info('⏳ Pending like recorded (will sync when online)');
        return;
      }

      await _firestore.collection('poems').doc(poemId).update({
        'likes': FieldValue.arrayUnion([userId]),
      });

      final doc = await _firestore.collection('poems').doc(poemId).get();
      final likesCount = (doc.data()?['likes'] as List?)?.length ?? 0;
      await _firestore
          .collection('poems')
          .doc(poemId)
          .update({'likesCount': likesCount});

      AppLogger.info('✅ Poem liked by: $userId');
    } catch (e) {
      AppLogger.info('⚠️ Failed to like poem online, recording offline: $e');
      await _offlineData.recordPendingLike(poemId, userId, true);
    }
  }

  Future<void> unlikePoem(String poemId, String userId) async {
    try {
      final isOnline = await _connectivity.checkConnectivity();

      if (!isOnline) {
        await _offlineData.recordPendingLike(poemId, userId, false);
        AppLogger.info('⏳ Pending unlike recorded (will sync when online)');
        return;
      }

      await _firestore.collection('poems').doc(poemId).update({
        'likes': FieldValue.arrayRemove([userId]),
      });

      final doc = await _firestore.collection('poems').doc(poemId).get();
      final likesCount = (doc.data()?['likes'] as List?)?.length ?? 0;
      await _firestore
          .collection('poems')
          .doc(poemId)
          .update({'likesCount': likesCount});

      AppLogger.info('✅ Poem unliked by: $userId');
    } catch (e) {
      AppLogger.info('⚠️ Failed to unlike poem online, recording offline: $e');
      await _offlineData.recordPendingLike(poemId, userId, false);
    }
  }

  /// التحقق من الإعجاب
  Future<bool> isLikedByUser(String poemId, String userId) async {
    try {
      final doc = await _firestore.collection('poems').doc(poemId).get();
      final likes = (doc.data()?['likes'] as List?) ?? [];
      return likes.contains(userId);
    } catch (e) {
      AppLogger.info('❌ Check like error: $e');
      return false;
    }
  }

  // ==================== التعليقات ====================

  /// ⚠️ DEPRECATED: Use InteractionsService.addComment() instead
  /// This method has been removed to avoid conflicts with subcollection-based comments
  /// Comments are now stored in: poems/{poemId}/comments/{commentId}

  /// ⚠️ DEPRECATED: Use InteractionsService.getPoemComments() instead
  /// This method has been removed to avoid conflicts with subcollection-based comments
  /// Use InteractionsService for all comment operations

  // ==================== المتابعة ====================

  /// متابعة مستخدم
  Future<void> followUser(String currentUserId, String targetUserId) async {
    try {
      // إضافة للقائمة المتابعة
      await _firestore.collection('users').doc(currentUserId).update({
        'following': FieldValue.arrayUnion([targetUserId]),
      });

      // إضافة للمتابعين
      await _firestore.collection('users').doc(targetUserId).update({
        'followers': FieldValue.arrayUnion([currentUserId]),
      });

      AppLogger.info('✅ Following: $targetUserId');
    } catch (e) {
      AppLogger.info('❌ Follow user error: $e');
      rethrow;
    }
  }

  /// إلغاء المتابعة
  Future<void> unfollowUser(String currentUserId, String targetUserId) async {
    try {
      // إزالة من القائمة المتابعة
      await _firestore.collection('users').doc(currentUserId).update({
        'following': FieldValue.arrayRemove([targetUserId]),
      });

      // إزالة من المتابعين
      await _firestore.collection('users').doc(targetUserId).update({
        'followers': FieldValue.arrayRemove([currentUserId]),
      });

      AppLogger.info('✅ Unfollowed: $targetUserId');
    } catch (e) {
      AppLogger.info('❌ Unfollow user error: $e');
      rethrow;
    }
  }

  /// التحقق من المتابعة
  Future<bool> isFollowingUser(
      String currentUserId, String targetUserId) async {
    try {
      final doc = await _firestore.collection('users').doc(currentUserId).get();
      final following = (doc.data()?['following'] as List?) ?? [];
      return following.contains(targetUserId);
    } catch (e) {
      AppLogger.info('❌ Check following error: $e');
      return false;
    }
  }

  // ==================== البحث ====================

  /// البحث عن القصائد
  Future<List<PoemModel>> searchPoems(String query) async {
    try {
      final querySnapshot = await _firestore
          .collection('poems')
          .where('title', isGreaterThanOrEqualTo: query)
          .where('title', isLessThan: '${query}z')
          .limit(20)
          .get();

      final poems = querySnapshot.docs
          .map((doc) => PoemModel.fromJson(doc.data()))
          .toList();

      AppLogger.info('✅ Found ${poems.length} poems matching: $query');
      return poems;
    } catch (e) {
      AppLogger.info('❌ Search poems error: $e');
      return [];
    }
  }

  /// البحث عن المستخدمين
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThan: '${query}z')
          .limit(20)
          .get();

      final users = querySnapshot.docs
          .map((doc) => UserModel.fromJson(doc.data()))
          .toList();

      AppLogger.info('✅ Found ${users.length} users matching: $query');
      return users;
    } catch (e) {
      AppLogger.info('❌ Search users error: $e');
      return [];
    }
  }

  // ==================== الإحصائيات ====================

  /// جلب إحصائيات الشاعر
  Future<Map<String, dynamic>> getPoetStats(String poetId) async {
    try {
      final poemsSnapshot = await _firestore
          .collection('poems')
          .where('poetId', isEqualTo: poetId)
          .get();

      int totalLikes = 0;
      int totalComments = 0;

      for (var doc in poemsSnapshot.docs) {
        final data = doc.data();
        totalLikes += (data['likesCount'] as int?) ?? 0;
        totalComments += ((data['comments'] as List?)?.length ?? 0);
      }

      final userDoc = await _firestore.collection('users').doc(poetId).get();
      final followersCount =
          ((userDoc.data()?['followers'] as List?)?.length ?? 0);

      return {
        'poemsCount': poemsSnapshot.docs.length,
        'totalLikes': totalLikes,
        'totalComments': totalComments,
        'followersCount': followersCount,
      };
    } catch (e) {
      AppLogger.info('❌ Get poet stats error: $e');
      return {};
    }
  }
}
