import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/interactions_service.dart';
import '../services/offline_data_service.dart';
import '../services/connectivity_service.dart';
import '../models/comment_model.dart';
import 'package:qased/core/services/app_logger.dart';

class InteractionsProvider with ChangeNotifier {
  final InteractionsService _service = InteractionsService();
  final OfflineDataService _offlineData = OfflineDataService();
  final ConnectivityService _connectivity = ConnectivityService();

  final Map<String, bool> _likedPoems = {};
  final Map<String, int> _likeCounts = {};
  final Map<String, int> _commentCounts = {};
  final Map<String, int> _shareCounts = {};
  final Map<String, int> _viewCounts = {};
  final Map<String, List<CommentModel>> _comments = {};
  final Map<String, bool> _loadingComments = {};
  final Map<String, bool> _savedPoems = {};

  bool _isSharing = false;
  bool _isOnline = true;

  final Map<String, Map<String, dynamic>> _optimisticStates = {};

  final Map<String, DocumentSnapshot?> _lastCommentSnapshots = {};
  final Map<String, bool> _hasMoreComments = {};
  final Map<String, bool> _loadingMoreComments = {};

  bool get isOnline => _isOnline;

  InteractionsProvider() {
    _connectivity.startListening((isOnline) {
      _isOnline = isOnline;
      notifyListeners();
    });
  }

  // _syncPendingActions removed as it is handled by SyncService

  bool isOptimisticState(String poemId) =>
      _optimisticStates.containsKey(poemId);

  Map<String, dynamic>? getOptimisticState(String poemId) =>
      _optimisticStates[poemId];

  // Getters
  bool isLiked(String poemId) => _likedPoems[poemId] ?? false;
  int getLikeCount(String poemId) => _likeCounts[poemId] ?? 0;
  int getCommentCount(String poemId) =>
      _commentCounts[poemId] ?? _comments[poemId]?.length ?? 0;
  int getShareCount(String poemId) => _shareCounts[poemId] ?? 0;
  int getViewCount(String poemId) => _viewCounts[poemId] ?? 0;
  List<CommentModel> getComments(String poemId) => _comments[poemId] ?? [];
  bool isLoadingComments(String poemId) => _loadingComments[poemId] ?? false;
  bool isSaved(String poemId) => _savedPoems[poemId] ?? false;
  bool get isSharing => _isSharing;

  Future<void> toggleLike(String poemId, String userId) async {
    final wasLiked = isLiked(poemId);
    final oldCount = getLikeCount(poemId);

    _optimisticStates[poemId] = {
      'likeStatus': wasLiked,
      'likeCount': oldCount,
    };

    try {
      _likedPoems[poemId] = !wasLiked;
      _likeCounts[poemId] = wasLiked ? oldCount - 1 : oldCount + 1;
      notifyListeners();

      if (wasLiked) {
        await _service.unlikePoem(poemId, userId);
      } else {
        await _service.likePoem(poemId, userId);
      }

      _optimisticStates.remove(poemId);

      if (!_isOnline) {
        await _offlineData.recordPendingLike(poemId, userId, !wasLiked);
      }
    } catch (e) {
      AppLogger.info('⚠️ Toggle like error: $e');
      _likedPoems[poemId] = wasLiked;
      _likeCounts[poemId] = oldCount;

      await _offlineData.recordPendingLike(poemId, userId, !wasLiked);
      notifyListeners();
    }
  }

  /// تحميل حالة الإعجاب
  Future<void> loadLikeStatus(String poemId, String userId) async {
    try {
      final isLiked = await _service.isLikedByUser(poemId, userId);
      _likedPoems[poemId] = isLiked;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Load like status error: $e');
    }
  }

  /// تحميل عدد الإعجابات لقصيدة
  Future<void> loadLikeCount(String poemId) async {
    try {
      final count = await _service.getLikesCount(poemId);
      _likeCounts[poemId] = count;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Load like count error: $e');
    }
  }

  /// تحميل عدد التعليقات لقصيدة
  Future<void> loadCommentCount(String poemId) async {
    try {
      final count = await _service.getCommentsCount(poemId);
      _commentCounts[poemId] = count;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Load comment count error: $e');
    }
  }

  /// تحميل عدد المشاركات لقصيدة
  Future<void> loadShareCount(String poemId) async {
    try {
      final count = await _service.getSharesCount(poemId);
      _shareCounts[poemId] = count;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Load share count error: $e');
    }
  }

  /// تحميل عدد المشاهدات لقصيدة
  Future<void> loadViewCount(String poemId) async {
    try {
      final count = await _service.getViewsCount(poemId);
      _viewCounts[poemId] = count;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Load view count error: $e');
    }
  }

  // ==================== التعليقات ====================

  Future<void> addComment({
    required String poemId,
    required String userId,
    required String userName,
    String? userImage,
    required String content,
  }) async {
    final tempCommentId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final newComment = CommentModel(
      id: tempCommentId,
      poemId: poemId,
      userId: userId,
      userName: userName,
      userImage: userImage,
      content: content,
      createdAt: DateTime.now(),
    );

    try {
      if (!_comments.containsKey(poemId)) {
        _comments[poemId] = [];
      }

      _comments[poemId]!.insert(0, newComment);
      _commentCounts[poemId] = (_commentCounts[poemId] ?? 0) + 1;
      notifyListeners();

      if (!_isOnline) {
        await _offlineData.recordPendingComment(poemId, {
          'id': tempCommentId,
          'userId': userId,
          'userName': userName,
          'userImage': userImage,
          'content': content,
          'createdAt': newComment.createdAt.toIso8601String(),
        });
        return;
      }

      final commentId = await _service.addComment(
        poemId: poemId,
        userId: userId,
        userName: userName,
        userImage: userImage,
        content: content,
      );

      if (commentId != null) {
        _comments[poemId]![0] = newComment.copyWith(id: commentId);
        notifyListeners();
      }
    } catch (e) {
      AppLogger.info('⚠️ Add comment error: $e');
      _comments[poemId]?.removeWhere((c) => c.id == tempCommentId);
      if (_commentCounts[poemId] != null && _commentCounts[poemId]! > 0) {
        _commentCounts[poemId] = _commentCounts[poemId]! - 1;
      }

      await _offlineData.recordPendingComment(poemId, {
        'id': tempCommentId,
        'userId': userId,
        'userName': userName,
        'userImage': userImage,
        'content': content,
        'createdAt': DateTime.now().toIso8601String(),
      });

      notifyListeners();
    }
  }

  /// تحميل التعليقات
  Future<void> loadComments(String poemId) async {
    try {
      _loadingComments[poemId] = true;
      notifyListeners();

      final comments = await _service.getPoemComments(poemId);
      _comments[poemId] = comments;

      if (comments.isNotEmpty) {
        _lastCommentSnapshots[poemId] =
            await _service.getLastCommentSnapshot(poemId);
        _hasMoreComments[poemId] = comments.length >= 10;
      } else {
        _hasMoreComments[poemId] = false;
      }

      _loadingComments[poemId] = false;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Load comments error: $e');
      _loadingComments[poemId] = false;
      notifyListeners();
    }
  }

  bool hasMoreComments(String poemId) => _hasMoreComments[poemId] ?? true;
  bool isLoadingMoreComments(String poemId) =>
      _loadingMoreComments[poemId] ?? false;

  Future<void> loadMoreComments(String poemId) async {
    if (!hasMoreComments(poemId) || isLoadingMoreComments(poemId)) return;

    try {
      _loadingMoreComments[poemId] = true;
      notifyListeners();

      final newComments = await _service.getPoemComments(poemId, limit: 10);

      if (newComments.isEmpty) {
        _hasMoreComments[poemId] = false;
      } else {
        if (!_comments.containsKey(poemId)) {
          _comments[poemId] = [];
        }
        _comments[poemId]!.addAll(newComments);
        _lastCommentSnapshots[poemId] =
            await _service.getLastCommentSnapshot(poemId);
        _hasMoreComments[poemId] = newComments.length >= 10;
      }

      _loadingMoreComments[poemId] = false;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Load more comments error: $e');
      _loadingMoreComments[poemId] = false;
      notifyListeners();
    }
  }

  /// حذف تعليق
  Future<void> deleteComment(String poemId, String commentId) async {
    try {
      await _service.deleteComment(poemId, commentId);
      _comments[poemId]?.removeWhere((c) => c.id == commentId);
      if (_commentCounts[poemId] != null && _commentCounts[poemId]! > 0) {
        _commentCounts[poemId] = _commentCounts[poemId]! - 1;
      }
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Delete comment error: $e');
      rethrow;
    }
  }

  // ==================== الحفظ ====================

  Future<void> toggleSave(String poemId, String userId) async {
    final wasSaved = isSaved(poemId);

    _optimisticStates[poemId] = {
      ..._optimisticStates[poemId] ?? {},
      'saveStatus': wasSaved,
    };

    try {
      _savedPoems[poemId] = !wasSaved;
      notifyListeners();

      if (wasSaved) {
        await _service.unsavePoem(poemId, userId);
      } else {
        await _service.savePoem(poemId, userId);
      }

      _optimisticStates.remove(poemId);

      if (!_isOnline) {
        await _offlineData.recordPendingSave(poemId, userId, !wasSaved);
      }
    } catch (e) {
      AppLogger.info('⚠️ Toggle save error: $e');
      _savedPoems[poemId] = wasSaved;

      await _offlineData.recordPendingSave(poemId, userId, !wasSaved);
      notifyListeners();
    }
  }

  /// تحميل حالة الحفظ
  Future<void> loadSaveStatus(String poemId, String userId) async {
    try {
      final isSaved = await _service.isSavedByUser(poemId, userId);
      _savedPoems[poemId] = isSaved;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Load save status error: $e');
    }
  }

  // ==================== المشاركات ====================

  /// مشاركة القصيدة
  Future<void> sharePoem(String poemId, String userId) async {
    try {
      _isSharing = true;
      _shareCounts[poemId] = (_shareCounts[poemId] ?? 0) + 1;
      notifyListeners();

      await _service.sharePoem(poemId, userId);

      _isSharing = false;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Share poem error: $e');
      _isSharing = false;
      // Revert count on error if needed, but usually share intent succeeds locally
      notifyListeners();
      rethrow;
    }
  }

  // ==================== المشاهدات ====================

  /// تسجيل المشاهدة
  Future<void> recordView(String poemId, String userId) async {
    try {
      await _service.recordView(poemId, userId);
    } catch (e) {
      AppLogger.info('❌ Record view error: $e');
      // لا نرفع الخطأ
    }
  }
}
