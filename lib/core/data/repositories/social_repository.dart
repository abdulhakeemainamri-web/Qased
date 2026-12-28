import 'package:qased/core/data/datasources/local/social_local_data_source.dart';
import 'package:qased/core/data/datasources/remote/remote_data_sources.dart';
import 'package:qased/core/data/repositories/base_repository.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/models/comment_model.dart';
import 'package:qased/core/models/follow_list_entry.dart';
import 'package:qased/core/services/connectivity_service.dart';

/// مستودع التفاعلات: تعليقات + إعجابات + حفظ + مشاركة + مشاهدة + متابعة.
/// كل عملية تعمل محليًا فورًا ثم تُرفع تلقائيًا.
class SocialRepository extends BaseRepository {
  SocialRepository({
    required super.db,
    required super.sync,
    required this.local,
    required this.remote,
    required this.commentsRemote,
    required this.connectivity,
  });

  final SocialLocalDataSource local;
  final InteractionsRemoteDataSource remote;
  final CommentsRemoteDataSource commentsRemote;
  final ConnectivityService connectivity;

  // ==================== التعليقات ====================

  Stream<List<CommentModel>> watchComments(String poemId) =>
      local.watchComments(poemId, currentUserId: currentUserId);

  Future<List<CommentModel>> getComments(String poemId) =>
      local.getComments(poemId, currentUserId: currentUserId);

  /// سحب تعليقات القصيدة من السحابة (عند توفرها) ثم القراءة المحلية
  Future<List<CommentModel>> refreshComments(String poemId) async {
    if (connectivity.isOnline) {
      try {
        final remoteComments = await commentsRemote.getComments(poemId);
        for (final c in remoteComments) {
          // السحب لا يعلّل التعديلات المحلية المعلّقة
          final likesCount = c.likes.where((l) => l.isNotEmpty).length;
          await local.upsertCommentFromPull(
            CommentEntity(
              version: 1,
              id: c.id,
              poemId: c.poemId,
              userId: c.userId,
              userName: c.userName,
              userImage: c.userImage,
              content: c.content,
              likesCount: likesCount,
              isDeleted: false,
              createdAt: c.createdAt.millisecondsSinceEpoch,
              updatedAt: DateTime.now().millisecondsSinceEpoch,
              syncStatus: 'synced',
            ),
          );
        }
      } catch (_) {}
    }
    return local.getComments(poemId, currentUserId: currentUserId);
  }

  Future<void> addComment(CommentModel comment) async {
    await local.addComment(comment, actorId: currentUserId);
    await requestDrain();
  }

  Future<void> deleteComment(String poemId, String commentId) async {
    await local.deleteComment(poemId, commentId, actorId: currentUserId);
    await requestDrain();
  }

  Future<void> likeComment(String commentId) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.likeComment(commentId, uid);
    await requestDrain();
  }

  Future<void> unlikeComment(String commentId) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.unlikeComment(commentId, uid);
    await requestDrain();
  }

  // ==================== إعجاب/حفظ/مشاركة/مشاهدة ====================

  Future<void> likePoem(String poemId) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.likePoem(poemId, uid);
    await requestDrain();
  }

  Future<void> unlikePoem(String poemId) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.unlikePoem(poemId, uid);
    await requestDrain();
  }

  Future<void> savePoem(String poemId) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.savePoem(poemId, uid);
    await requestDrain();
  }

  Future<void> unsavePoem(String poemId) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.unsavePoem(poemId, uid);
    await requestDrain();
  }

  Future<void> sharePoem(String poemId) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.sharePoem(poemId, uid);
    await requestDrain();
  }

  Future<void> recordView(String poemId) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.recordView(poemId, uid);
    await requestDrain();
  }

  // ==================== المتابعة ====================

  Future<bool> isFollowing(String followingId) async {
    final uid = currentUserId;
    if (uid == null) return false;
    return local.isFollowing(uid, followingId);
  }

  /// عدد المتابعين الحقيقي (صفوف follows المحلية).
  Future<int> followersCount(String userId) =>
      local.followersCountOf(userId);

  /// عدد المتابَعين الحقيقي (صفوف follows المحلية).
  Future<int> followingCount(String userId) =>
      local.followingCountOf(userId);

  Future<void> follow(String followingId) async {
    final uid = currentUserId;
    if (uid == null) return;
    if (uid == followingId) {
      throw ArgumentError('لا يمكن متابعة الذات');
    }
    await local.follow(uid, followingId);
    await requestDrain();
  }

  Future<void> unfollow(String followingId) async {
    final uid = currentUserId;
    if (uid == null) return;
    await local.unfollow(uid, followingId);
    await requestDrain();
  }

  /// صفحة متابعي [userId] (الأحدث أولًا).
  /// عبر الإنترنت: سحب من الخادم وترطيبه محليًا أولًا (رفع اتساق عبر الأجهزة)؛
  /// دون إنترنت: قراءة المخزّن المحلي (آخر لقطة معروفة).
  Future<List<FollowListEntry>> fetchFollowersPage(
    String userId, {
    required int limit,
    required int offset,
    String query = '',
  }) async {
    if (connectivity.isOnline) {
      try {
        final rows = await remote.fetchFollowList(
          userId: userId,
          direction: 'followers',
          limit: limit,
          offset: offset,
          query: query,
        );
        await local.upsertFollowsFromPull(rows);
      } catch (_) {
        // غير متاح ⇒ نكمل محليًا بدل فشل الشاشة
      }
    }
    return local.fetchFollowersPage(
      userId: userId,
      currentUserId: currentUserId,
      limit: limit,
      offset: offset,
      query: query,
    );
  }

  /// صفحة الحسابات التي يتابعها [userId] (الأحدث أولًا) — بنفس السياسة.
  Future<List<FollowListEntry>> fetchFollowingPage(
    String userId, {
    required int limit,
    required int offset,
    String query = '',
  }) async {
    if (connectivity.isOnline) {
      try {
        final rows = await remote.fetchFollowList(
          userId: userId,
          direction: 'following',
          limit: limit,
          offset: offset,
          query: query,
        );
        await local.upsertFollowsFromPull(rows);
      } catch (_) {
        // غير متاح ⇒ نكمل محليًا
      }
    }
    return local.fetchFollowingPage(
      userId: userId,
      currentUserId: currentUserId,
      limit: limit,
      offset: offset,
      query: query,
    );
  }
}
