import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/database/database_constants.dart';
import 'package:qased/core/data/datasources/local/base_local_data_source.dart';
import 'package:qased/core/data/mappers/entity_mappers.dart';
import 'package:qased/core/models/comment_model.dart';
import 'package:qased/core/models/follow_list_entry.dart';
import 'package:qased/core/data/datasources/remote/remote_data_sources.dart';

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

  static String _likeSafe(String q) => q.replaceAll(RegExp(r'[%_]'), '');

  /// معرفات المستخدمين المطابقين للبحث (محليًا) — أساس ترشيح صفحات المتابعة
  /// دون جلب كل المستخدمين إلى الذاكرة.
  Future<List<String>?> _matchingUserIds(String query) async {
    final q = _likeSafe(query.trim());
    if (q.isEmpty) return null;
    final rows = await (db.select(db.users)
          ..where((u) =>
              u.name.like('%$q%') | (u.username.like('%$q%'))))
        .get();
    return rows.map((u) => u.id).toList();
  }

  /// أيّ من [ids] أتابعه أنا الآن (batch واحد) — لحالة زر المتابعة في القوائم.
  Future<Set<String>> myFollowingAmong(String? me, List<String> ids) async {
    if (me == null || ids.isEmpty) return {};
    final rows = await (db.select(db.follows)
          ..where((f) =>
              f.followerId.equals(me) & f.followingId.isIn(ids)))
        .get();
    return rows.map((r) => r.followingId).toSet();
  }

  /// ترطيب من الخادم: صفوف متابعة + مستخدموهم → محليًا (pull).
  /// لا يعلّل أي تعديل محلي غير متزامن (يتخطاها) — مطابق لنمط users_local_data_source.
  Future<void> upsertFollowsFromPull(List<RemoteFollowRow> rows) async {
    if (rows.isEmpty) return;
    await db.transaction(() async {
      for (final r in rows) {
        final existing = await (db.select(db.users)
              ..where((u) => u.id.equals(r.user.id)))
            .getSingleOrNull();
        if (existing == null || existing.syncStatus == 'synced') {
          await db.into(db.users).insertOnConflictUpdate(
              r.user.toCompanion(syncStatus: 'synced'));
        }
        final exists = await (db.select(db.follows)
              ..where((f) =>
                  f.followerId.equals(r.followerId) &
                  f.followingId.equals(r.followingId)))
            .getSingleOrNull();
        if (exists == null) {
          await db.into(db.follows).insert(FollowsCompanion.insert(
                id: BaseLocalDataSource.newId(),
                followerId: r.followerId,
                followingId: r.followingId,
                createdAt: r.createdAt.millisecondsSinceEpoch,
                syncStatus: const Value('synced'),
              ));
        }
      }
    });
  }

  /// ترطيب صفوف follows ببيانات users (استعلام واحد IN) — يحتفظ بترتيب العلاقات.
  Future<List<FollowListEntry>> _hydrate(
    List<FollowEntity> follows,
    String otherSide, // 'follower' | 'following'
    String? me,
  ) async {
    if (follows.isEmpty) return const [];
    final ids = follows
        .map((f) => otherSide == 'follower' ? f.followerId : f.followingId)
        .toList();
    final users = await (db.select(db.users)..where((u) => u.id.isIn(ids))).get();
    final byId = {for (final u in users) u.id: u};
    final mine = await myFollowingAmong(me, ids);
    return [
      for (final f in follows)
        () {
          final id = otherSide == 'follower' ? f.followerId : f.followingId;
          final u = byId[id];
          return FollowListEntry(
            userId: id,
            name: (u == null || u.name.trim().isEmpty) ? u?.username : u.name,
            username: u?.username,
            avatar: u == null
                ? null
                : (u.avatar.isNotEmpty ? u.avatar : u.profileImage),
            bio: u?.bio,
            followersCount: u?.followersCount,
            createdAt: f.createdAt,
            followedByMe: mine.contains(id),
            isUnknown: u == null,
          );
        }(),
    ];
  }

  /// صفحة متابعي [userId] — الأحدث أولًا. query يصفّي محليًا بلا جلب شامل.
  Future<List<FollowListEntry>> fetchFollowersPage({
    required String userId,
    required String? currentUserId,
    required int limit,
    required int offset,
    String query = '',
  }) async {
    final filter = await _matchingUserIds(query);
    if (filter != null && filter.isEmpty) return const [];
    final sel = db.select(db.follows)
      ..where((f) => f.followingId.equals(userId));
    if (filter != null) {
      sel.where((f) => f.followerId.isIn(filter));
    }
    final rows = await (sel
          ..orderBy([(f) => OrderingTerm.desc(f.createdAt)])
          ..limit(limit, offset: offset))
        .get();
    return _hydrate(rows, 'follower', currentUserId);
  }

  /// صفحة الحسابات التي يتابعها [userId] — الأحدث أولًا.
  Future<List<FollowListEntry>> fetchFollowingPage({
    required String userId,
    required String? currentUserId,
    required int limit,
    required int offset,
    String query = '',
  }) async {
    final filter = await _matchingUserIds(query);
    if (filter != null && filter.isEmpty) return const [];
    final sel = db.select(db.follows)
      ..where((f) => f.followerId.equals(userId));
    if (filter != null) {
      sel.where((f) => f.followingId.isIn(filter));
    }
    final rows = await (sel
          ..orderBy([(f) => OrderingTerm.desc(f.createdAt)])
          ..limit(limit, offset: offset))
        .get();
    return _hydrate(rows, 'following', currentUserId);
  }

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
    if (followerId == followingId) {
      throw ArgumentError('لا يمكن متابعة الذات');
    }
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
    if (followerId == followingId) {
      throw ArgumentError('لا يمكن إلغاء متابعة الذات');
    }
    await db.transaction(() async {
      final rows = await (db.delete(db.follows)
            ..where((f) =>
                f.followerId.equals(followerId) &
                f.followingId.equals(followingId)))
          .go();
      if (rows == 0) return; // لا سجل محذوف ⇒ لا طابور ⇒ لا انحراف للعدادات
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
