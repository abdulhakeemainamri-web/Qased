import 'package:flutter/material.dart';
import '../models/comment_model.dart';
import '../data/di/service_locator.dart';
import '../data/datasources/local/base_local_data_source.dart';
import '../data/repositories/poems_repository.dart';
import '../data/repositories/social_repository.dart';
import '../services/connectivity_service.dart';
import 'package:qased/core/services/app_logger.dart';

/// مزود التفاعلات — طبقة حالة واجهة فوق المستودعات (Local-First).
///
/// القراءات من SQLite (فوري دون إنترنت)، والكتابة محلي أولًا مع طابور
/// مزامنة — لا يتطلب اتصالًا أبدًا ولا يمسّ Firebase مباشرة.
/// الواجهة العامة مطابقة للنسخة السابقة (الشاشات لا تتغير).
class InteractionsProvider with ChangeNotifier {
  InteractionsProvider({
    SocialRepository? social,
    PoemsRepository? poems,
  })  : _social = social ?? ServiceLocator.instance.socialRepository,
        _poems = poems ?? ServiceLocator.instance.poemsRepository {
    _connectivity.startListening((isOnline) {
      _isOnline = isOnline;
      notifyListeners();
    });
  }

  final SocialRepository _social;
  final PoemsRepository _poems;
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
  final Map<String, bool> _hasMoreComments = {};
  final Map<String, bool> _loadingMoreComments = {};

  bool get isOnline => _isOnline;

  bool isOptimisticState(String poemId) => _optimisticStates.containsKey(poemId);

  Map<String, dynamic>? getOptimisticState(String poemId) =>
      _optimisticStates[poemId];

  // ==================== الحالة (Getters) ====================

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

  // ==================== الإعجاب ====================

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
        await _social.unlikePoem(poemId);
      } else {
        await _social.likePoem(poemId);
      }

      _optimisticStates.remove(poemId);
      notifyListeners();
    } catch (e) {
      AppLogger.info('⚠️ Toggle like error: $e');
      _likedPoems[poemId] = wasLiked;
      _likeCounts[poemId] = oldCount;
      _optimisticStates.remove(poemId);
      notifyListeners();
    }
  }

  /// تحميل حالة الإعجاب من SQLite (فوري)
  Future<void> loadLikeStatus(String poemId, String userId) async {
    try {
      final poem = await _poems.getPoem(poemId);
      if (poem != null) {
        _likedPoems[poemId] = poem.isLiked;
        _likeCounts[poemId] = poem.likesCount;
        _commentCounts[poemId] = poem.commentsCount;
        _shareCounts[poemId] = poem.sharesCount;
        _viewCounts[poemId] = poem.viewsCount;
        notifyListeners();
      }
    } catch (e) {
      AppLogger.info('❌ Load like status error: $e');
    }
  }

  /// تحميل عدد الإعجابات لقصيدة (من الجدول المحلي)
  Future<void> loadLikeCount(String poemId) async => _loadCounts(poemId);

  /// تحميل عدد التعليقات لقصيدة
  Future<void> loadCommentCount(String poemId) async => _loadCounts(poemId);

  /// تحميل عدد المشاركات لقصيدة
  Future<void> loadShareCount(String poemId) async => _loadCounts(poemId);

  /// تحميل عدد المشاهدات لقصيدة
  Future<void> loadViewCount(String poemId) async => _loadCounts(poemId);

  Future<void> _loadCounts(String poemId) async {
    try {
      final poem = await _poems.getPoem(poemId);
      if (poem == null) return;
      _likeCounts[poemId] = poem.likesCount;
      _commentCounts[poemId] = poem.commentsCount;
      _shareCounts[poemId] = poem.sharesCount;
      _viewCounts[poemId] = poem.viewsCount;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Load counts error: $e');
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
    // المعرّف يُولَّد محليًا (UUID) ويبقى هو نفسه في السحابة
    final newComment = CommentModel(
      id: BaseLocalDataSource.newId(),
      poemId: poemId,
      userId: userId,
      userName: userName,
      userImage: userImage,
      content: content,
      createdAt: DateTime.now(),
      likes: const [],
      replies: const [],
    );

    try {
      _comments.putIfAbsent(poemId, () => []).insert(0, newComment);
      _commentCounts[poemId] = (_commentCounts[poemId] ?? 0) + 1;
      notifyListeners();

      await _social.addComment(newComment);

      // تحديث العدّاد من المصدر الحقيقي بعد الكتابة
      await _loadCounts(poemId);
    } catch (e) {
      AppLogger.info('⚠️ Add comment error: $e');
      _comments[poemId]?.removeWhere((c) => c.id == newComment.id);
      if ((_commentCounts[poemId] ?? 0) > 0) {
        _commentCounts[poemId] = _commentCounts[poemId]! - 1;
      }
      notifyListeners();
    }
  }

  /// تحميل التعليقات — من SQLite مع سحب من السحابة عند توفرها
  Future<void> loadComments(String poemId) async {
    try {
      _loadingComments[poemId] = true;
      notifyListeners();

      final comments = await _social.refreshComments(poemId);
      _comments[poemId] = comments;
      _hasMoreComments[poemId] = false; // القائمة كاملة محليًا

      _loadingComments[poemId] = false;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Load comments error: $e');
      _loadingComments[poemId] = false;
      notifyListeners();
    }
  }

  bool hasMoreComments(String poemId) => _hasMoreComments[poemId] ?? false;
  bool isLoadingMoreComments(String poemId) =>
      _loadingMoreComments[poemId] ?? false;

  /// التعليقات تُحمَّل كاملة من SQLite — لا صفحات إضافية
  Future<void> loadMoreComments(String poemId) async {
    _hasMoreComments[poemId] = false;
    notifyListeners();
  }

  /// حذف تعليق — tombstone محلي + رفع تلقائي
  Future<void> deleteComment(String poemId, String commentId) async {
    try {
      await _social.deleteComment(poemId, commentId);
      _comments[poemId]?.removeWhere((c) => c.id == commentId);
      if ((_commentCounts[poemId] ?? 0) > 0) {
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
        await _social.unsavePoem(poemId);
      } else {
        await _social.savePoem(poemId);
      }

      _optimisticStates.remove(poemId);
      notifyListeners();
    } catch (e) {
      AppLogger.info('⚠️ Toggle save error: $e');
      _savedPoems[poemId] = wasSaved;
      _optimisticStates.remove(poemId);
      notifyListeners();
    }
  }

  /// تحميل حالة الحفظ من SQLite
  Future<void> loadSaveStatus(String poemId, String userId) async {
    try {
      final poem = await _poems.getPoem(poemId);
      if (poem != null) {
        _savedPoems[poemId] = poem.isSaved;
        notifyListeners();
      }
    } catch (e) {
      AppLogger.info('❌ Load save status error: $e');
    }
  }

  // ==================== المشاركات ====================

  /// مشاركة القصيدة — صف محلي + رفع تلقائي
  Future<void> sharePoem(String poemId, String userId) async {
    try {
      _isSharing = true;
      _shareCounts[poemId] = (_shareCounts[poemId] ?? 0) + 1;
      notifyListeners();

      await _social.sharePoem(poemId);

      _isSharing = false;
      notifyListeners();
    } catch (e) {
      AppLogger.info('❌ Share poem error: $e');
      _isSharing = false;
      notifyListeners();
      rethrow;
    }
  }

  // ==================== المشاهدات ====================

  /// تسجيل المشاهدة — صف محلي idempotent + رفع
  Future<void> recordView(String poemId, String userId) async {
    try {
      await _social.recordView(poemId);
    } catch (e) {
      AppLogger.info('❌ Record view error: $e');
      // لا نرفع الخطأ
    }
  }
}
