import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/database/database_constants.dart';
import 'package:qased/core/data/datasources/local/base_local_data_source.dart';
import 'package:qased/core/data/mappers/entity_mappers.dart';
import 'package:qased/core/models/comment_model.dart';

/// مصدر البيانات المحلية للتفاعلات الاجتماعية:
/// تعليقات + إعجابات التعليقات + إعجابات/حفظ/مشاركات/مشاهدات/متابعة
///
/// نمط Set semantics: صف فريد لكل (مستخدم، كيان) — الإعادة no-op idempotent.
class SocialLocalDataSource extends BaseLocalDataSource {
  SocialLocalDataSource(super.db);

  // ==================== التعليقات ====================

  Stream<List<CommentModel>> watchComments(String poemId,
      {String? currentUserId}) {
    return (db.select(db.comments)
          ..where((c) => c.poemId.equals(poemId) & c.isDeleted.equals(false))
          ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
        .watch()
        .asyncMap((rows) => _withCommentLikes(rows, currentUserId));
  }

  Future<List<CommentModel>> getComments(String poemId,
      {String? currentUserId}) async {
    final rows = await (db.select(db.comments)
          ..where((c) => c.poemId.equals(poemId) & c.isDeleted.equals(false))
          ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
        .get();
    return _withCommentLikes(rows, currentUserId);
  }

  Future<void> addComment(CommentModel comment, {String? actorId}) async {
    await db.transaction(() async {
      await db.into(db.comments)
          .insertOnConflictUpdate(comment.toCompanion(syncStatus: 'pending'));
      await (db.update(db.comments)..where((c) => c.id.equals(comment.id)))
          .write(const CommentsCompanion(syncStatus: Value('pending')));
      await _bumpPoemCount(comment.poemId, 'comments_count');
      await enqueue(
        entityType: 'comment',
        entityId: comment.id,
        operation: SyncOperation.create,
        payload: comment.toSyncJson(),
        priority: SyncPriority.comments,
        userId: actorId ?? comment.userId,
      );
    });
  }

  Future<void> deleteComment(String poemId, String commentId,
      {String? actorId}) async {
    await db.transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await (db.update(db.comments)..where((c) => c.id.equals(commentId)))
          .write(CommentsCompanion(
        isDeleted: const Value(true),
        deletedAt: Value(now),
        updatedAt: Value(now),
        syncStatus: const Value('pending'),
      ));
      await _bumpPoemCount(poemId, 'comments_count', delta: -1);
      await enqueue(
        entityType: 'comment',
        entityId: commentId,
        operation: SyncOperation.delete,
        payload: {'id': commentId, 'poemId': poemId},
        priority: SyncPriority.comments,
        userId: actorId,
      );
    });
  }

  /// نتيجة سحب — لا تعلّل تعديلات معلّقة
  Future<void> upsertCommentFromPull(CommentEntity entity) async {
    await db.transaction(() async {
      final existing =
          await (db.select(db.comments)..where((c) => c.id.equals(entity.id)))
              .getSingleOrNull();
      if (existing != null && existing.syncStatus != 'synced') {
        await recordConflict(
          entityType: 'comment',
          entityId: entity.id,
          localPayload: jsonEncode(existing.toModel().toSyncJson()),
          remotePayload: jsonEncode(entity.toModel().toSyncJson()),
        );
        return;
      }
      await db.into(db.comments).insertOnConflictUpdate(CommentsCompanion(
        id: Value(entity.id),
        poemId: Value(entity.poemId),
        userId: Value(entity.userId),
        userName: Value(entity.userName),
        userImage: Value(entity.userImage),
        content: Value(entity.content),
        likesCount: Value(entity.likesCount),
        isDeleted: Value(entity.isDeleted),
        deletedAt: Value(entity.deletedAt),
        createdAt: Value(entity.createdAt),
        updatedAt: Value(entity.updatedAt),
        syncStatus: const Value('synced'),
      ));
    });
  }

  // ==================== إعجابات التعليقات ====================

  Future<void> likeComment(String commentId, String userId) async {
    await db.transaction(() async {
      final exists = await (db.select(db.commentLikes)
            ..where((l) =>
                l.commentId.equals(commentId) & l.userId.equals(userId)))
          .getSingleOrNull();
      if (exists != null) return; // idempotent
      // poemId مطلوب للرفع (رفع التفاعل يحتاجه)
      final comment = await (db.select(db.comments)
            ..where((c) => c.id.equals(commentId)))
          .getSingleOrNull();
      await db.into(db.commentLikes).insert(CommentLikesCompanion.insert(
            id: BaseLocalDataSource.newId(),
            commentId: commentId,
            userId: userId,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ));
      await db.customUpdate(
        'UPDATE comments SET likes_count = likes_count + 1 WHERE id = ?',
        variables: [Variable.withString(commentId)],
        updates: {db.comments},
      );
      await enqueue(
        entityType: 'comment',
        entityId: commentId,
        operation: SyncOperation.create,
        payload: {
          'commentId': commentId,
          'poemId': comment?.poemId ?? '',
          'userId': userId,
          'kind': 'like',
        },
        priority: SyncPriority.interactions,
        userId: userId,
      );
    });
  }

  Future<void> unlikeComment(String commentId, String userId) async {
    await db.transaction(() async {
      final existing = await (db.select(db.commentLikes)
            ..where((l) =>
                l.commentId.equals(commentId) & l.userId.equals(userId)))
          .getSingleOrNull();
      if (existing == null) return;
      final comment = await (db.select(db.comments)
            ..where((c) => c.id.equals(commentId)))
          .getSingleOrNull();
      await (db.delete(db.commentLikes)
            ..where((l) =>
                l.commentId.equals(commentId) & l.userId.equals(userId)))
          .go();
      await db.customUpdate(
        'UPDATE comments SET likes_count = MAX(0, likes_count - 1) WHERE id = ?',
        variables: [Variable.withString(commentId)],
        updates: {db.comments},
      );
      await enqueue(
        entityType: 'comment',
        entityId: commentId,
        operation: SyncOperation.delete,
        payload: {
          'commentId': commentId,
          'poemId': comment?.poemId ?? '',
          'userId': userId,
          'kind': 'like',
        },
        priority: SyncPriority.interactions,
        userId: userId,
      );
    });
  }

  // ==================== إعجابات القصائد ====================

  Future<bool> isLiked(String poemId, String userId) async {
    final row = await (db.select(db.likes)
          ..where((l) => l.poemId.equals(poemId) & l.userId.equals(userId)))
        .getSingleOrNull();
    return row != null;
  }

  Future<void> likePoem(String poemId, String userId) async {
    await db.transaction(() async {
      final exists = await (db.select(db.likes)
            ..where((l) => l.poemId.equals(poemId) & l.userId.equals(userId)))
          .getSingleOrNull();
      if (exists != null) return; // idempotent — لا عدّاد مزدوج
      await db.into(db.likes).insert(LikesCompanion.insert(
            id: BaseLocalDataSource.newId(),
            poemId: poemId,
            userId: userId,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ));
      await _bumpPoemCount(poemId, 'likes_count');
      await enqueue(
        entityType: 'like',
        entityId: '$poemId:$userId',
        operation: SyncOperation.create,
        payload: {'poemId': poemId, 'userId': userId},
        priority: SyncPriority.interactions,
        userId: userId,
      );
    });
  }

  Future<void> unlikePoem(String poemId, String userId) async {
    await db.transaction(() async {
      final existing = await (db.select(db.likes)
            ..where((l) => l.poemId.equals(poemId) & l.userId.equals(userId)))
          .getSingleOrNull();
      if (existing == null) return;
      await (db.delete(db.likes)
            ..where((l) =>
                l.poemId.equals(poemId) & l.userId.equals(userId)))
          .go();
      await _bumpPoemCount(poemId, 'likes_count', delta: -1);
      await enqueue(
        entityType: 'like',
        entityId: '$poemId:$userId',
        operation: SyncOperation.delete,
        payload: {'poemId': poemId, 'userId': userId},
        priority: SyncPriority.interactions,
        userId: userId,
      );
    });
  }

  // ==================== الحفظ (المحفوظات) ====================

  Future<bool> isSaved(String poemId, String userId) async {
    final row = await (db.select(db.savedPoems)
          ..where((s) => s.poemId.equals(poemId) & s.userId.equals(userId)))
        .getSingleOrNull();
    return row != null;
  }

  Future<void> savePoem(String poemId, String userId) async {
    await db.transaction(() async {
      final exists = await (db.select(db.savedPoems)
            ..where((s) =>
                s.poemId.equals(poemId) & s.userId.equals(userId)))
          .getSingleOrNull();
      if (exists != null) return;
      await db.into(db.savedPoems).insert(SavedPoemsCompanion.insert(
            id: BaseLocalDataSource.newId(),
            poemId: poemId,
            userId: userId,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ));
      await enqueue(
        entityType: 'saved_poem',
        entityId: '$poemId:$userId',
        operation: SyncOperation.create,
        payload: {'poemId': poemId, 'userId': userId},
        priority: SyncPriority.interactions,
        userId: userId,
      );
    });
  }

  Future<void> unsavePoem(String poemId, String userId) async {
    await db.transaction(() async {
      await (db.delete(db.savedPoems)
            ..where((s) =>
                s.poemId.equals(poemId) & s.userId.equals(userId)))
          .go();
      await enqueue(
        entityType: 'saved_poem',
        entityId: '$poemId:$userId',
        operation: SyncOperation.delete,
        payload: {'poemId': poemId, 'userId': userId},
        priority: SyncPriority.interactions,
        userId: userId,
      );
    });
  }

  // ==================== المشاركة والمشاهدة ====================

  Future<void> sharePoem(String poemId, String userId) async {
    await db.transaction(() async {
      final exists = await (db.select(db.shares)
            ..where((s) =>
                s.poemId.equals(poemId) & s.userId.equals(userId)))
          .getSingleOrNull();
      if (exists == null) {
        // أول مشاركة لهذا المستخدم — صف جديد + عدّاد
        await db.into(db.shares).insert(SharesCompanion.insert(
              id: BaseLocalDataSource.newId(),
              poemId: poemId,
              userId: userId,
              createdAt: DateTime.now().millisecondsSinceEpoch,
            ));
        await _bumpPoemCount(poemId, 'shares_count');
      }
      await enqueue(
        entityType: 'share',
        entityId: '$poemId:$userId',
        operation: SyncOperation.create,
        payload: {'poemId': poemId, 'userId': userId},
        priority: SyncPriority.interactions,
        userId: userId,
      );
    });
  }

  Future<void> recordView(String poemId, String userId) async {
    await db.transaction(() async {
      final exists = await (db.select(db.views)
            ..where((v) => v.poemId.equals(poemId) & v.userId.equals(userId)))
          .getSingleOrNull();
      if (exists != null) return; // مشاهدة واحدة لكل مستخدم/قصيدة
      await db.into(db.views).insert(ViewsCompanion.insert(
            id: BaseLocalDataSource.newId(),
            poemId: poemId,
            userId: userId,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ));
      await _bumpPoemCount(poemId, 'views_count');
      await enqueue(
        entityType: 'view',
        entityId: '$poemId:$userId',
        operation: SyncOperation.create,
        payload: {'poemId': poemId, 'userId': userId},
        priority: SyncPriority.interactions,
        userId: userId,
      );
    });
  }

  // ==================== المتابعة ====================

  Future<bool> isFollowing(String followerId, String followingId) async {
    final row = await (db.select(db.follows)
          ..where((f) =>
              f.followerId.equals(followerId) &
              f.followingId.equals(followingId)))
        .getSingleOrNull();
    return row != null;
  }

  /// عدد المتابعين الحقيقي من جدول follows (مصدر محلي فعلي).
  Future<int> followersCountOf(String userId) async {
    final count = db.follows.id.count();
    final q = db.selectOnly(db.follows)
      ..addColumns([count])
      ..where(db.follows.followingId.equals(userId));
    final row = await q.getSingle();
    return row.read(count) ?? 0;
  }

  /// عدد المتابَعين الحقيقي من جدول follows (مصدر محلي فعلي).
  Future<int> followingCountOf(String userId) async {
    final count = db.follows.id.count();
    final q = db.selectOnly(db.follows)
      ..addColumns([count])
      ..where(db.follows.followerId.equals(userId));
    final row = await q.getSingle();
    return row.read(count) ?? 0;
  }

  Future<void> follow(String followerId, String followingId) async {
    await db.transaction(() async {
      final exists = await (db.select(db.follows)
            ..where((f) =>
                f.followerId.equals(followerId) &
                f.followingId.equals(followingId)))
          .getSingleOrNull();
      if (exists != null) return;
      await db.into(db.follows).insert(FollowsCompanion.insert(
            id: BaseLocalDataSource.newId(),
            followerId: followerId,
            followingId: followingId,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ));
      await enqueue(
        entityType: 'follow',
        entityId: '$followerId:$followingId',
        operation: SyncOperation.create,
        payload: {'followerId': followerId, 'followingId': followingId},
        priority: SyncPriority.interactions,
        userId: followerId,
      );
    });
  }

  Future<void> unfollow(String followerId, String followingId) async {
    await db.transaction(() async {
      await (db.delete(db.follows)
            ..where((f) =>
                f.followerId.equals(followerId) &
                f.followingId.equals(followingId)))
          .go();
      await enqueue(
        entityType: 'follow',
        entityId: '$followerId:$followingId',
        operation: SyncOperation.delete,
        payload: {'followerId': followerId, 'followingId': followingId},
        priority: SyncPriority.interactions,
        userId: followerId,
      );
    });
  }

  // ==================== مساعدات ====================

  Future<void> _bumpPoemCount(String poemId, String column, {int delta = 1}) async {
    final sign = delta >= 0 ? '+' : '-';
    await db.customUpdate(
      'UPDATE poems SET $column = MAX(0, $column $sign ${delta.abs()}) WHERE id = ?',
      variables: [Variable.withString(poemId)],
      updates: {db.poems},
    );
  }

  Future<List<CommentModel>> _withCommentLikes(
      List<CommentEntity> rows, String? currentUserId) async {
    if (rows.isEmpty) return [];
    if (currentUserId == null) {
      return rows.map((r) => r.toModel()).toList();
    }
    final ids = rows.map((r) => r.id).toList();
    final liked = await (db.select(db.commentLikes)
          ..where((l) =>
              l.userId.equals(currentUserId) & l.commentId.isIn(ids)))
        .get();
    final likedIds = liked.map((l) => l.commentId).toSet();
    return rows
        .map((r) => r.toModel(
            knownLikers: likedIds.contains(r.id) ? [currentUserId] : const []))
        .toList();
  }
}
