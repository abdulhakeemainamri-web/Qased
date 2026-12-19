import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/comment_model.dart';
import 'firebase_service.dart';
import 'offline_data_service.dart';
import 'connectivity_service.dart';
import 'package:qased/core/services/app_logger.dart';

/// خدمة التفاعلات - إدارة الإعجابات والتعليقات والحفظ والمشاركات
class InteractionsService {
  static final InteractionsService _instance = InteractionsService._internal();

  factory InteractionsService() {
    return _instance;
  }

  InteractionsService._internal();

  final FirebaseFirestore _firestore = FirebaseService().firestore;
  final OfflineDataService _offlineData = OfflineDataService();
  final ConnectivityService _connectivity = ConnectivityService();

  // ==================== الإعجابات ====================

  /// إضافة إعجاب على القصيدة
  Future<void> likePoem(String poemId, String userId) async {
    try {
      await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('likes')
          .doc(userId)
          .set({
        'userId': userId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // تحديث عدد الإعجابات في القصيدة الرئيسية
      await _firestore.collection('poems').doc(poemId).update({
        'likesCount': FieldValue.increment(1),
      });

      AppLogger.info('✅ Poem liked by: $userId');
    } catch (e) {
      AppLogger.info('❌ Like poem error: $e');
      rethrow;
    }
  }

  /// إزالة إعجاب من القصيدة
  Future<void> unlikePoem(String poemId, String userId) async {
    try {
      await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('likes')
          .doc(userId)
          .delete();

      // تحديث عدد الإعجابات
      await _firestore.collection('poems').doc(poemId).update({
        'likesCount': FieldValue.increment(-1),
      });

      AppLogger.info('✅ Poem unliked by: $userId');
    } catch (e) {
      AppLogger.info('❌ Unlike poem error: $e');
      rethrow;
    }
  }

  /// التحقق من إعجاب المستخدم بالقصيدة مع معالجة الأخطاء
  Future<bool> isLikedByUser(String poemId, String userId) async {
    try {
      final doc = await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('likes')
          .doc(userId)
          .get()
          .timeout(const Duration(seconds: 10));
      return doc.exists;
    } catch (e) {
      if (e.toString().contains('PERMISSION_DENIED')) {
        AppLogger.info(
            '⚠️ Firestore permission denied checking like status. Using cached fallback.');
      }
      AppLogger.info('❌ Check like error: $e');
      return false;
    }
  }

  /// جلب عدد الإعجابات مع إعادة المحاولة
  Future<int> getLikesCount(String poemId) async {
    return _retryOperation(
      () => _getLikesCountWithFallback(poemId),
      operationName: 'Get likes count',
    );
  }

  Future<int> _getLikesCountWithFallback(String poemId) async {
    try {
      final snapshot = await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('likes')
          .get() // ✅ التغيير: إزالة .count()
          .timeout(const Duration(seconds: 10));
      return snapshot.docs.length; // ✅ التغيير: استخدام .docs.length
    } catch (e) {
      if (e.toString().contains('PERMISSION_DENIED')) {
        AppLogger.info(
            '⚠️ Firestore permission denied for likes. Using default value.');
      }
      AppLogger.info('⚠️ Get likes count error: $e');
      return 0;
    }
  }

  /// جلب عدد التعليقات مع إعادة المحاولة
  Future<int> getCommentsCount(String poemId) async {
    return _retryOperation(
      () => _getCommentsCountWithFallback(poemId),
      operationName: 'Get comments count',
    );
  }

  Future<int> _getCommentsCountWithFallback(String poemId) async {
    try {
      final snapshot = await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('comments')
          .get() // ✅ التغيير: إزالة .count()
          .timeout(const Duration(seconds: 10));
      return snapshot.docs.length; // ✅ التغيير: استخدام .docs.length
    } catch (e) {
      if (e.toString().contains('PERMISSION_DENIED')) {
        AppLogger.info(
            '⚠️ Firestore permission denied for comments. Using default value.');
      }
      AppLogger.info('⚠️ Get comments count error: $e');
      return 0;
    }
  }

  /// جلب عدد المشاركات مع إعادة المحاولة
  Future<int> getSharesCount(String poemId) async {
    return _retryOperation(
      () => _getSharesCountWithFallback(poemId),
      operationName: 'Get shares count',
    );
  }

  Future<int> _getSharesCountWithFallback(String poemId) async {
    try {
      final snapshot = await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('shares')
          .get() // ✅ التغيير: إزالة .count()
          .timeout(const Duration(seconds: 10));
      return snapshot.docs.length; // ✅ التغيير: استخدام .docs.length
    } catch (e) {
      if (e.toString().contains('PERMISSION_DENIED')) {
        AppLogger.info(
            '⚠️ Firestore permission denied for shares. Using default value.');
      }
      AppLogger.info('⚠️ Get shares count error: $e');
      return 0;
    }
  }

  Future<T> _retryOperation<T>(
    Future<T> Function() operation, {
    required String operationName,
    int maxRetries = 3,
  }) async {
    for (int i = 0; i < maxRetries; i++) {
      try {
        return await operation();
      } catch (e) {
        if (e.toString().contains('PERMISSION_DENIED')) {
          AppLogger.info('❌ $operationName error (attempt ${i + 1}/$maxRetries): $e');
          if (i == maxRetries - 1) {
            AppLogger.info(
                '⚠️ Check Firestore rules. Template available in FirebaseConfigValidator.');
            rethrow;
          }
          await Future.delayed(Duration(milliseconds: 500 * (i + 1)));
        } else {
          rethrow;
        }
      }
    }
    return null as T;
  }

  // ==================== التعليقات ====================

  /// إضافة تعليق على القصيدة
  Future<String?> addComment({
    required String poemId,
    required String userId,
    required String userName,
    String? userImage,
    required String content,
  }) async {
    try {
      final commentId = DateTime.now().millisecondsSinceEpoch.toString();
      final comment = CommentModel(
        id: commentId,
        poemId: poemId,
        userId: userId,
        userName: userName,
        userImage: userImage,
        content: content,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('comments')
          .doc(commentId)
          .set(comment.toJson());

      // تحديث عدد التعليقات
      await _firestore.collection('poems').doc(poemId).update({
        'commentsCount': FieldValue.increment(1),
      });

      AppLogger.info('✅ Comment added to poem: $poemId');
      return commentId;
    } catch (e) {
      AppLogger.info('❌ Add comment error: $e');
      rethrow;
    }
  }

  /// جلب تعليقات القصيدة
  Future<List<CommentModel>> getPoemComments(String poemId,
      {int limit = 20}) async {
    try {
      final isOnline = await _connectivity.checkConnectivity();

      final snapshot = await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('comments')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      final comments = snapshot.docs
          .map((doc) => CommentModel.fromJson(doc.data()))
          .toList();

      if (isOnline) {
        await _offlineData.cacheComments(poemId, comments);
      }

      AppLogger.info('✅ Loaded ${comments.length} comments for poem: $poemId');
      return comments;
    } catch (e) {
      AppLogger.info('⚠️ Failed to load comments from online: $e, trying offline cache');

      final cachedComments = await _offlineData.getCachedComments(poemId);
      if (cachedComments.isNotEmpty) {
        AppLogger.info('✅ Using cached comments: ${cachedComments.length}');
        return cachedComments;
      }

      AppLogger.info('❌ Get comments error: $e');
      return [];
    }
  }

  Stream<List<CommentModel>> fetchCommentsPaginated(
    String poemId, {
    DocumentSnapshot? startAfter,
    int limit = 10,
  }) {
    Query query = _firestore
        .collection('poems')
        .doc(poemId)
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    return query.snapshots().map((snapshot) {
      final comments = snapshot.docs
          .map((doc) =>
              CommentModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();

      return comments;
    });
  }

  Future<DocumentSnapshot?> getLastCommentSnapshot(String poemId,
      {int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('comments')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
    } catch (e) {
      AppLogger.info('❌ Get last comment snapshot error: $e');
      return null;
    }
  }

  /// حذف تعليق
  Future<void> deleteComment(String poemId, String commentId) async {
    try {
      await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('comments')
          .doc(commentId)
          .delete();

      // تحديث عدد التعليقات
      await _firestore.collection('poems').doc(poemId).update({
        'commentsCount': FieldValue.increment(-1),
      });

      AppLogger.info('✅ Comment deleted: $commentId');
    } catch (e) {
      AppLogger.info('❌ Delete comment error: $e');
      rethrow;
    }
  }

  // ==================== الحفظ ====================

  /// حفظ القصيدة
  Future<void> savePoem(String poemId, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('saved_poems')
          .doc(poemId)
          .set({
        'poemId': poemId,
        'savedAt': FieldValue.serverTimestamp(),
      });

      AppLogger.info('✅ Poem saved by: $userId');
    } catch (e) {
      AppLogger.info('❌ Save poem error: $e');
      rethrow;
    }
  }

  /// إزالة الحفظ
  Future<void> unsavePoem(String poemId, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('saved_poems')
          .doc(poemId)
          .delete();

      AppLogger.info('✅ Poem unsaved by: $userId');
    } catch (e) {
      AppLogger.info('❌ Unsave poem error: $e');
      rethrow;
    }
  }

  /// التحقق من حفظ القصيدة
  Future<bool> isSavedByUser(String poemId, String userId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('saved_poems')
          .doc(poemId)
          .get();
      return doc.exists;
    } catch (e) {
      AppLogger.info('❌ Check save error: $e');
      return false;
    }
  }

  // ==================== المشاركات ====================

  /// إضافة مشاركة
  Future<void> sharePoem(String poemId, String userId) async {
    try {
      await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('shares')
          .add({
        'userId': userId,
        'sharedAt': FieldValue.serverTimestamp(),
      });

      // تحديث عدد المشاركات
      await _firestore.collection('poems').doc(poemId).update({
        'sharesCount': FieldValue.increment(1),
      });

      AppLogger.info('✅ Poem shared by: $userId');
    } catch (e) {
      AppLogger.info('❌ Share poem error: $e');
      rethrow;
    }
  }

  // ==================== المشاهدات ====================

  /// تسجيل مشاهدة القصيدة
  Future<void> recordView(String poemId, String userId) async {
    try {
      await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('views')
          .doc(userId)
          .set(
        {'userId': userId, 'viewedAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );

      // تحديث عدد المشاهدات (اختياري - يمكن حسابها من collection)
      AppLogger.info('✅ View recorded for poem: $poemId');
    } catch (e) {
      AppLogger.info('❌ Record view error: $e');
      // لا نرفع الخطأ لأن هذا غير حرج
    }
  }

  /// جلب عدد المشاهدات
  Future<int> getViewsCount(String poemId) async {
    try {
      final snapshot = await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('views')
          .get() // ✅ التغيير: إزالة .count()
          .timeout(const Duration(seconds: 10));
      return snapshot.docs.length; // ✅ التغيير: استخدام .docs.length
    } catch (e) {
      AppLogger.info('❌ Get views count error: $e');
      return 0;
    }
  }

  // ==================== الإعجابات على التعليقات ====================

  /// إضافة إعجاب على تعليق
  Future<void> likeComment(
    String poemId,
    String commentId,
    String userId,
  ) async {
    try {
      await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('comments')
          .doc(commentId)
          .update({
        'likes': FieldValue.arrayUnion([userId]),
      });

      AppLogger.info('✅ Comment liked by: $userId');
    } catch (e) {
      AppLogger.info('❌ Like comment error: $e');
      rethrow;
    }
  }

  /// إزالة إعجاب من تعليق
  Future<void> unlikeComment(
    String poemId,
    String commentId,
    String userId,
  ) async {
    try {
      await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('comments')
          .doc(commentId)
          .update({
        'likes': FieldValue.arrayRemove([userId]),
      });

      AppLogger.info('✅ Comment unliked by: $userId');
    } catch (e) {
      AppLogger.info('❌ Unlike comment error: $e');
      rethrow;
    }
  }

  // ==================== إحصائيات القصيدة ====================

  /// جلب جميع إحصائيات القصيدة
  Future<Map<String, dynamic>> getPoemStats(String poemId) async {
    try {
      final likesCount = await getLikesCount(poemId);
      final commentsSnapshot = await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('comments')
          .get(); // ✅ التغيير: إزالة .count()
      final sharesSnapshot = await _firestore
          .collection('poems')
          .doc(poemId)
          .collection('shares')
          .get(); // ✅ التغيير: إزالة .count()
      final viewsCount = await getViewsCount(poemId);

      return {
        'likesCount': likesCount,
        'commentsCount': commentsSnapshot.docs.length, // ✅ التغيير
        'sharesCount': sharesSnapshot.docs.length,     // ✅ التغيير
        'viewsCount': viewsCount,
      };
    } catch (e) {
      AppLogger.info('❌ Get poem stats error: $e');
      return {};
    }
  }
}