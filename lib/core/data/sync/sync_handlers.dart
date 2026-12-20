import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/data/datasources/remote/remote_data_sources.dart';
import 'package:qased/core/data/mappers/entity_mappers.dart';
import 'package:qased/core/data/sync/sync_manager.dart';
import 'package:qased/core/models/comment_model.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/models/user_model.dart';

/// بناء معالجات المزامنة: entityType -> (استدعاء بعيد + تحديث محلي).
///
/// كل معالج:
/// 1. يفكّ الـ payload (JSON-safe بالتصميم)
/// 2. يستدعي المصدر البعيد (Firebase حاليًا)
/// 3. بعد النجاح يعلّم الصف المحلي `sync_status = synced`
///    (التومبستون يبقى في الجدول — لا حذف فيزيائي)
Map<String, SyncHandler> buildSyncHandlers({
  required AppDatabase db,
  required PoemsRemoteDataSource poems,
  required UsersRemoteDataSource users,
  required CommentsRemoteDataSource comments,
  required InteractionsRemoteDataSource interactions,
  required ArchiveRemoteDataSource archive,
  required SettingsRemoteDataSource settings,
}) {
  // ==================== القصائد ====================

  Future<void> poemHandler(SyncQueueItem item) async {
    final payload = jsonDecode(item.payload) as Map<String, dynamic>;
    if (item.operation == 'delete') {
      await poems.deletePoem(item.entityId);
    } else {
      final model = PoemModel.fromJson(payload);
      if (item.operation == 'create') {
        await poems.createPoem(model);
      } else {
        await poems.updatePoem(model);
      }
    }
    await (db.update(db.poems)
          ..where((p) => p.id.equals(item.entityId)))
        .write(const PoemsCompanion(syncStatus: Value('synced')));
  }

  // ==================== المستخدمون ====================

  Future<void> userHandler(SyncQueueItem item) async {
    final payload = jsonDecode(item.payload) as Map<String, dynamic>;
    if (item.operation == 'delete') {
      // لا يوجد حذف حساب في النظام الحالي — نعلّم فقط
      await (db.update(db.users)..where((u) => u.id.equals(item.entityId)))
          .write(const UsersCompanion(syncStatus: Value('synced')));
      return;
    }
    final model = UserModel.fromJson(payload);
    if (item.operation == 'create') {
      await users.createUser(model);
    } else {
      await users.updateUser(model);
    }
    await (db.update(db.users)..where((u) => u.id.equals(item.entityId)))
        .write(const UsersCompanion(syncStatus: Value('synced')));
  }

  // ==================== التعليقات + إعجاباتها ====================

  Future<void> commentHandler(SyncQueueItem item) async {
    final payload = jsonDecode(item.payload) as Map<String, dynamic>;
    final kind = payload['kind'] as String?;

    if (kind == 'like') {
      final commentId = payload['commentId'] as String;
      final uid = payload['userId'] as String;
      final poemId = payload['poemId'] as String? ?? '';
      if (item.operation == 'delete') {
        await comments.unlikeComment(commentId, poemId, uid);
      } else {
        await comments.likeComment(commentId, poemId, uid);
      }
      await (db.update(db.commentLikes)
            ..where((l) =>
                l.commentId.equals(commentId) & l.userId.equals(uid)))
          .write(const CommentLikesCompanion(syncStatus: Value('synced')));
      return;
    }

    if (item.operation == 'delete') {
      final poemId = payload['poemId'] as String? ?? '';
      await comments.deleteComment(poemId, item.entityId);
    } else {
      final model = _commentFromSyncJson(payload);
      if (item.operation == 'create') {
        await comments.addComment(model);
      }
      // لا يوجد update للتعليقات في النظام الحالي
    }
    await (db.update(db.comments)..where((c) => c.id.equals(item.entityId)))
        .write(const CommentsCompanion(syncStatus: Value('synced')));
  }

  // ==================== التفاعلات ====================

  Future<void> likeHandler(SyncQueueItem item) async {
    final p = jsonDecode(item.payload) as Map<String, dynamic>;
    final poemId = p['poemId'] as String;
    final uid = p['userId'] as String;
    if (item.operation == 'delete') {
      await interactions.unlikePoem(poemId, uid);
    } else {
      await interactions.likePoem(poemId, uid);
    }
    await (db.update(db.likes)
          ..where((l) => l.poemId.equals(poemId) & l.userId.equals(uid)))
        .write(const LikesCompanion(syncStatus: Value('synced')));
  }

  Future<void> savedPoemHandler(SyncQueueItem item) async {
    final p = jsonDecode(item.payload) as Map<String, dynamic>;
    final poemId = p['poemId'] as String;
    final uid = p['userId'] as String;
    if (item.operation == 'delete') {
      await interactions.unsavePoem(poemId, uid);
    } else {
      await interactions.savePoem(poemId, uid);
    }
    await (db.update(db.savedPoems)
          ..where((s) => s.poemId.equals(poemId) & s.userId.equals(uid)))
        .write(const SavedPoemsCompanion(syncStatus: Value('synced')));
  }

  Future<void> shareHandler(SyncQueueItem item) async {
    final p = jsonDecode(item.payload) as Map<String, dynamic>;
    final poemId = p['poemId'] as String;
    final uid = p['userId'] as String;
    await interactions.sharePoem(poemId, uid);
    await (db.update(db.shares)
          ..where((s) => s.poemId.equals(poemId) & s.userId.equals(uid)))
        .write(const SharesCompanion(syncStatus: Value('synced')));
  }

  Future<void> viewHandler(SyncQueueItem item) async {
    final p = jsonDecode(item.payload) as Map<String, dynamic>;
    final poemId = p['poemId'] as String;
    final uid = p['userId'] as String;
    await interactions.recordView(poemId, uid);
    await (db.update(db.views)
          ..where((v) => v.poemId.equals(poemId) & v.userId.equals(uid)))
        .write(const ViewsCompanion(syncStatus: Value('synced')));
  }

  Future<void> followHandler(SyncQueueItem item) async {
    final p = jsonDecode(item.payload) as Map<String, dynamic>;
    final followerId = p['followerId'] as String;
    final followingId = p['followingId'] as String;
    if (item.operation == 'delete') {
      await interactions.unfollow(followerId, followingId);
    } else {
      await interactions.follow(followerId, followingId);
    }
    await (db.update(db.follows)
          ..where((f) =>
              f.followerId.equals(followerId) &
              f.followingId.equals(followingId)))
        .write(const FollowsCompanion(syncStatus: Value('synced')));
  }

  // ==================== الأرشيف ====================

  Future<void> noteHandler(SyncQueueItem item) async {
    final payload = jsonDecode(item.payload) as Map<String, dynamic>;
    if (item.operation == 'delete') {
      await archive.deleteNote(item.entityId);
    } else {
      final note = PoetryNoteEntityMapper.fromSyncJson(payload).toModel();
      if (item.operation == 'create') {
        await archive.createNote(note);
      } else {
        await archive.updateNote(note);
      }
    }
    await (db.update(db.poetryNotes)..where((n) => n.id.equals(item.entityId)))
        .write(const PoetryNotesCompanion(syncStatus: Value('synced')));
  }

  // ==================== الإعدادات ====================

  Future<void> settingsHandler(SyncQueueItem item) async {
    final p = jsonDecode(item.payload) as Map<String, dynamic>;
    final userId = p['userId'] as String;
    final singleKey = p['key'] as String?;

    if (p['all'] is Map) {
      final all = (p['all'] as Map).cast<String, dynamic>();
      for (final e in all.entries) {
        await settings.putSetting(userId, e.key, '${e.value}');
      }
    } else if (singleKey != null) {
      await settings.putSetting(userId, singleKey, p['value'] as String);
    }

    if (singleKey != null) {
      await (db.update(db.userSettings)
            ..where((s) => s.userId.equals(userId) & s.key.equals(singleKey)))
          .write(const UserSettingsCompanion(syncStatus: Value('synced')));
    } else {
      await (db.update(db.userSettings)..where((s) => s.userId.equals(userId)))
          .write(const UserSettingsCompanion(syncStatus: Value('synced')));
    }
  }

  return {
    'poem': poemHandler,
    'user': userHandler,
    'comment': commentHandler,
    'like': likeHandler,
    'saved_poem': savedPoemHandler,
    'share': shareHandler,
    'view': viewHandler,
    'follow': followHandler,
    'poetry_note': noteHandler,
    'settings': settingsHandler,
  };
}

// ==================== مساعدات داخلية ====================

CommentModel _commentFromSyncJson(Map<String, dynamic> json) {
  return CommentModel(
    id: json['id'] as String,
    poemId: json['poemId'] as String,
    userId: json['userId'] as String,
    userName: (json['userName'] as String?) ?? '',
    userImage: json['userImage'] as String?,
    content: json['content'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    likes: ((json['likes'] as List?) ?? const []).map((e) => '$e').toList(),
    replies: const [],
  );
}
