// ملاحظة موثقة: قيود check() في Drift تستخدم نمط الاستدعاء الذاتي للعمود
// (column.isIn / isBiggerOrEqual) — هذا النمط موثق من Drift رسميًا ولا يُنفَّذ
// وقت التشغيل لأن الكود المولَّد يستبدل الودجات. راجع DATABASE_ARCHITECTURE.md
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import 'poems_tables.dart';
import 'users_tables.dart';

// ==================== التعليقات ====================
// تغطي CommentModel الكاملة (user_name/user_image denormalized كما في الموديل).
// لا FK على user_id: مؤلف التعليق قد يكون مستخدمًا غير موجود محليًا.
@DataClassName('CommentEntity')
@TableIndex(name: 'idx_comments_poem_created', columns: {#poemId, #createdAt})
@TableIndex(name: 'idx_comments_user', columns: {#userId})
@TableIndex(name: 'idx_comments_parent', columns: {#parentCommentId})
class Comments extends Table {
  TextColumn get id => text()();

  TextColumn get poemId =>
      text().references(Poems, #id, onDelete: KeyAction.cascade)();

  TextColumn get userId => text()();

  /// denormalized — كما في CommentModel
  TextColumn get userName => text().withDefault(const Constant(''))();
  TextColumn get userImage => text().nullable()();

  TextColumn get content => text()();

  /// للردود المتداخلة (null = تعليق رئيسي)
  TextColumn get parentCommentId => text().nullable()();

  /// عدد إعجابات التعليق (CommentModel.likes كقائمة -> عدّاد)
  IntColumn get likesCount =>
      integer().withDefault(const Constant(0)).check(likesCount.isBiggerOrEqual(const Constant(0)))();

  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  IntColumn get deletedAt => integer().nullable()();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get version => integer().withDefault(const Constant(1))();

  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== إعجابات التعليقات ====================
// (أُضيف في Phase 3 — CommentModel.likes مخزنة كعدّاد + حالة فردية لكل مستخدم)
@DataClassName('CommentLikeEntity')
@TableIndex(name: 'idx_comment_likes_comment', columns: {#commentId})
class CommentLikes extends Table {
  TextColumn get id => text()();
  TextColumn get commentId =>
      text().references(Comments, #id, onDelete: KeyAction.cascade)();

  /// قد يكون مستخدمًا غير موجود محليًا — بلا FK (كما في likes)
  TextColumn get userId => text()();

  IntColumn get createdAt => integer()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(
          syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [{commentId, userId}];
}

// ==================== الإعجابات ====================
// Set semantics: فريد (user_id, poem_id) — إعجاب مكرر = no-op idempotent.
@DataClassName('LikeEntity')
@TableIndex(name: 'idx_likes_poem', columns: {#poemId})
@TableIndex(name: 'idx_likes_user', columns: {#userId})
@TableIndex(name: 'idx_likes_user_poem', columns: {#userId, #poemId})
class Likes extends Table {
  TextColumn get id => text()();

  /// قد يكون مستخدمًا غير موجود محليًا (إعجابات الغير) — بلا FK
  TextColumn get userId => text()();
  TextColumn get poemId =>
      text().references(Poems, #id, onDelete: KeyAction.cascade)();

  IntColumn get createdAt => integer()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  List<Set<Column>> get uniqueKeys => [{userId, poemId}];

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== القصائد المحفوظة (المحفوظات) ====================
@DataClassName('SavedPoemEntity')
@TableIndex(name: 'idx_saved_user', columns: {#userId})
@TableIndex(name: 'idx_saved_poem', columns: {#poemId})
@TableIndex(name: 'idx_saved_user_poem', columns: {#userId, #poemId})
class SavedPoems extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get poemId =>
      text().references(Poems, #id, onDelete: KeyAction.cascade)();

  IntColumn get createdAt => integer()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  List<Set<Column>> get uniqueKeys => [{userId, poemId}];

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== المشاركات (حدث لكل مستخدم/قصيدة) ====================
@DataClassName('ShareEntity')
@TableIndex(name: 'idx_shares_poem', columns: {#poemId})
@TableIndex(name: 'idx_shares_user_poem', columns: {#userId, #poemId})
class Shares extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get poemId =>
      text().references(Poems, #id, onDelete: KeyAction.cascade)();

  IntColumn get createdAt => integer()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  List<Set<Column>> get uniqueKeys => [{userId, poemId}];

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== المشاهدات (حدث لكل مستخدم/قصيدة) ====================
@DataClassName('ViewEntity')
@TableIndex(name: 'idx_views_poem', columns: {#poemId})
@TableIndex(name: 'idx_views_user_poem', columns: {#userId, #poemId})
class Views extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get poemId =>
      text().references(Poems, #id, onDelete: KeyAction.cascade)();

  IntColumn get createdAt => integer()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  List<Set<Column>> get uniqueKeys => [{userId, poemId}];

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== المتابعون ====================
// يستبدل مصفوفات following[]/followers[] داخل مستند المستخدم الحالية.
// لا FK: الطرفان قد لا يكونان محليين.
@DataClassName('FollowEntity')
@TableIndex(name: 'idx_follows_follower', columns: {#followerId})
@TableIndex(name: 'idx_follows_following', columns: {#followingId})
@TableIndex(
    name: 'idx_follows_pair', columns: {#followerId, #followingId})
class Follows extends Table {
  TextColumn get id => text()();
  TextColumn get followerId => text()();
  TextColumn get followingId => text()();

  IntColumn get createdAt => integer()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  List<Set<Column>> get uniqueKeys => [{followerId, followingId}];

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== الإشعارات (طبقة محلية + FCM) ====================
@DataClassName('NotificationEntity')
@TableIndex(
    name: 'idx_notifications_recipient',
    columns: {#recipientId, #isRead, #createdAt})
@TableIndex(name: 'idx_notifications_reference', columns: {#referenceId})
class Notifications extends Table {
  TextColumn get id => text()();

  /// المستلم — مستخدم محلي دائمًا (FK سليم)
  TextColumn get recipientId =>
      text().references(Users, #id, onDelete: KeyAction.cascade)();

  /// المرسل (قد يكون غير محلي) — بلا FK
  TextColumn get senderId => text().nullable()();

  /// like | comment | follow | message | mention | share | system
  TextColumn get notificationType => text().check(notificationType.isIn(['like', 'comment', 'follow', 'message', 'mention', 'share', 'system']))();

  /// معرّف الكيان المرتبط (قصيدة/تعليق/مستخدم...)
  TextColumn get referenceId => text().nullable()();

  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get body => text().withDefault(const Constant(''))();

  /// حقل إضافي نصي اختياري (مواصفات المشروع: content)
  TextColumn get content => text().nullable()();

  BoolColumn get isRead => boolean().withDefault(const Constant(false))();

  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer().nullable()();

  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending')).check(syncStatus.isIn(['pending', 'syncing', 'synced', 'failed', 'conflict', 'local_only']))();

  @override
  Set<Column> get primaryKey => {id};
}
