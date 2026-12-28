import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:qased/core/data/datasources/remote/remote_data_sources.dart';
import 'package:qased/core/data/di/service_locator.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/models/comment_model.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/models/user_model.dart';
import 'package:qased/core/services/connectivity_service.dart';

/// سحابة وهمية واحدة تُ implement كل واجهات Remote —
/// تسجّل النداءات وتستطيع الفشل الاصطناعي.
class FakeCloud
    implements
        PoemsRemoteDataSource,
        UsersRemoteDataSource,
        CommentsRemoteDataSource,
        InteractionsRemoteDataSource,
        ArchiveRemoteDataSource,
        NotificationsRemoteDataSource,
        SettingsRemoteDataSource {
  /// سجل النداءات بالترتيب: 'createPoem:id' ...
  final List<String> calls = [];

  /// إذا ثابت true → كل النداءات ترمي استثناءً (محاكاة انقطاع السحابة)
  bool failAll = false;

  // بيانات إرجاع قابلة للضبط
  List<PoemModel> poemsToReturn = [];
  PoemModel? poemToReturn;
  UserModel? userToReturn;
  List<UserModel> usersToReturn = [];
  List<CommentModel> commentsToReturn = [];
  List<PoetryNote> notesToReturn = [];
  Map<String, String> settingsToReturn = {};
  List<NotificationRemoteItem> notificationsToReturn = [];

  void _log(String call) {
    calls.add(call);
    if (failAll) {
      throw Exception('FakeCloud failure: $call');
    }
  }

  // ==================== Poems ====================
  @override
  Future<List<PoemModel>> getAllPoems({int limit = 20}) async {
    _log('getAllPoems');
    return poemsToReturn.take(limit).toList();
  }

  @override
  Future<PoemModel?> getPoem(String poemId) async {
    _log('getPoem:$poemId');
    return poemToReturn;
  }

  @override
  Future<List<PoemModel>> getPoetPoems(String poetId, {int limit = 20}) async {
    _log('getPoetPoems:$poetId');
    return poemsToReturn.take(limit).toList();
  }

  @override
  Future<List<PoemModel>> searchPoems(String query, {int limit = 20}) async {
    _log('searchPoems:$query');
    return poemsToReturn.take(limit).toList();
  }

  @override
  Future<void> createPoem(PoemModel poem) async {
    _log('createPoem:${poem.id}');
  }

  @override
  Future<void> updatePoem(PoemModel poem) async {
    _log('updatePoem:${poem.id}');
  }

  @override
  Future<void> deletePoem(String poemId) async {
    _log('deletePoem:$poemId');
  }

  // ==================== Users ====================
  @override
  Future<UserModel?> getUser(String userId) async {
    _log('getUser:$userId');
    return userToReturn;
  }

  @override
  Future<void> createUser(UserModel user) async {
    _log('createUser:${user.id}');
  }

  @override
  Future<void> updateUser(UserModel user) async {
    _log('updateUser:${user.id}');
  }

  @override
  Future<List<UserModel>> searchUsers(String query, {int limit = 20}) async {
    _log('searchUsers:$query');
    return usersToReturn.take(limit).toList();
  }

  // ==================== Comments ====================
  @override
  Future<List<CommentModel>> getComments(String poemId) async {
    _log('getComments:$poemId');
    return commentsToReturn;
  }

  @override
  Future<void> addComment(CommentModel comment) async {
    _log('addComment:${comment.id}');
  }

  @override
  Future<void> deleteComment(String poemId, String commentId) async {
    _log('deleteComment:$commentId');
  }

  @override
  Future<void> likeComment(String commentId, String poemId, String userId) async {
    _log('likeComment:$commentId:$userId');
  }

  @override
  Future<void> unlikeComment(
      String commentId, String poemId, String userId) async {
    _log('unlikeComment:$commentId:$userId');
  }

  // ==================== Interactions ====================
  @override
  Future<void> likePoem(String poemId, String userId) async {
    _log('likePoem:$poemId:$userId');
  }

  @override
  Future<void> unlikePoem(String poemId, String userId) async {
    _log('unlikePoem:$poemId:$userId');
  }

  @override
  Future<void> savePoem(String poemId, String userId) async {
    _log('savePoem:$poemId:$userId');
  }

  @override
  Future<void> unsavePoem(String poemId, String userId) async {
    _log('unsavePoem:$poemId:$userId');
  }

  @override
  Future<void> sharePoem(String poemId, String userId) async {
    _log('sharePoem:$poemId:$userId');
  }

  @override
  Future<void> recordView(String poemId, String userId) async {
    _log('recordView:$poemId:$userId');
  }

  @override
  Future<void> follow(String followerId, String followingId) async {
    _log('follow:$followerId:$followingId');
  }

  @override
  Future<void> unfollow(String followerId, String followingId) async {
    _log('unfollow:$followerId:$followingId');
  }

  /// صفحات قائمة المتابعة المعادة من «السحابة» — تُضبط من الاختبار.
  List<RemoteFollowRow> followListToReturn = [];

  @override
  Future<List<RemoteFollowRow>> fetchFollowList({
    required String userId,
    required String direction,
    required int limit,
    required int offset,
    String query = '',
  }) async {
    _log('fetchFollowList:$direction:$userId:$limit:$offset:$query');
    final rows = followListToReturn
        .where((r) =>
            direction == 'followers'
                ? r.followingId == userId
                : r.followerId == userId)
        .toList();
    if (query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      return rows
          .where((r) =>
              r.user.name.toLowerCase().contains(q) ||
              (r.user.email.isNotEmpty && r.user.email.toLowerCase().contains(q)) ||
              (r.user.username ?? '').toLowerCase().contains(q))
          .skip(offset)
          .take(limit)
          .toList();
    }
    return rows.skip(offset).take(limit).toList();
  }

  // ==================== Archive ====================
  @override
  Future<void> createNote(PoetryNote note) async {
    _log('createNote:${note.id}');
  }

  @override
  Future<void> updateNote(PoetryNote note) async {
    _log('updateNote:${note.id}');
  }

  @override
  Future<void> deleteNote(String noteId) async {
    _log('deleteNote:$noteId');
  }

  @override
  Future<List<PoetryNote>> getNotes() async {
    _log('getNotes');
    return notesToReturn;
  }

  @override
  Future<List<UserModel>> listPoets({
    required String sort,
    required int limit,
    required int offset,
    String? school,
  }) async {
    _log('listPoets:$sort:$limit:$offset:${school ?? ''}');
    var poets =
        usersToReturn.where((u) => u.userType == UserType.poet).toList();
    final schoolSafe = school?.trim().toLowerCase() ?? '';
    if (schoolSafe.isNotEmpty) {
      poets = poets
          .where((u) => u.poeticSchools
              .any((s) => s.toLowerCase().contains(schoolSafe)))
          .toList();
    }
    if (sort == 'active') {
      poets.sort((a, b) => b.poemsCount.compareTo(a.poemsCount));
    } else {
      poets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return poets.skip(offset).take(limit).toList();
  }

  @override
  Future<UserModel?> findUserByUsername(String username) async {
    _log('findUserByUsername:$username');
    final q = username.trim().toLowerCase();
    for (final u in usersToReturn) {
      if ((u.username ?? '').toLowerCase() == q) return u;
    }
    return null;
  }

  // ==================== Notifications ====================
  @override
  Future<List<NotificationRemoteItem>> getNotifications(String userId) async {
    _log('getNotifications:$userId');
    return notificationsToReturn;
  }

  // ==================== Settings ====================
  @override
  Future<Map<String, String>> getSettings(String userId) async {
    _log('getSettings:$userId');
    return settingsToReturn;
  }

  @override
  Future<void> putSetting(String userId, String key, String value) async {
    _log('putSetting:$userId:$key=$value');
  }
}

/// بيئة اختبار: قاعدة in-memory + سحابة وهمية + مستودعات جاهزة.
class RepoTestEnv {
  RepoTestEnv._(this.db, this.cloud);

  final AppDatabase db;
  final FakeCloud cloud;

  static Future<RepoTestEnv> create() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    // بذور المستخدم الحالي — جداول كثيرة مرتبطة بـ FK (users)
    await db.into(db.users).insert(UsersCompanion.insert(
          id: 'user-1',
          createdAt: 0,
          updatedAt: 0,
          syncStatus: const Value('synced'),
        ));
    final cloud = FakeCloud();
    final locator = ServiceLocator.instance;
    await locator.initForTesting(
      database: db,
      poems: cloud,
      users: cloud,
      comments: cloud,
      interactions: cloud,
      archive: cloud,
      notifications: cloud,
      settings: cloud,
    );
    // poemsRepository مربوط بمالك قصائد الاختبار (samplePoem poet-1) حتى
    // لا تصطدم حراس الملكية الجديدة في PoemsRepository ببيانات الاختبار.
    locator.poemsRepository.currentUserId = 'poet-1';
    locator.socialRepository.currentUserId = 'user-1';
    locator.archiveRepository.currentUserId = 'user-1';
    locator.usersRepository.currentUserId = 'user-1';
    locator.notificationsRepository.currentUserId = 'user-1';
    locator.miscRepository.currentUserId = 'user-1';
    return RepoTestEnv._(db, cloud);
  }

  ServiceLocator get locator => ServiceLocator.instance;

  ConnectivityService get connectivity => ConnectivityService();

  /// استرجاع صفوف الطابور كـ raw (للفحص)
  Future<List<SyncQueueItem>> queueRows() => (db.select(db.syncQueue)
        ..orderBy([(q) => OrderingTerm.desc(q.createdAt)]))
      .get();

  Future<int> drainOnce() => locator.syncManager.drain();

  void dispose() {
    ServiceLocator.instance.syncManager.dispose();
    db.close();
  }
}

/// مولّد قصيدة للاختبار
PoemModel samplePoem({
  String id = 'poem-1',
  String poetId = 'poet-1',
  String title = 'عنوان',
}) {
  return PoemModel(
    id: id,
    poetId: poetId,
    poetName: 'شاعر',
    title: title,
    content: 'محتوى القصيدة',
    poemType: PoemType.free,
    createdAt: DateTime.utc(2026, 1, 1),
    tags: const ['حب'],
  );
}
