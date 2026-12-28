import 'package:qased/core/models/comment_model.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/models/user_model.dart';

/// الطبقات التجريدية للمصادر البعيدة (Cloud-Ready).
///
/// التطبيق الحالي: تنفيذ Supabase (supabase_remote_data_sources.dart)
/// — مُفعَّل خلف نفس الواجهات في ServiceLocator دون أي تعديل في
/// المستودعات أو الشاشات (بوابة SupabaseConfig مشروطة).
abstract class PoemsRemoteDataSource {
  Future<List<PoemModel>> getAllPoems({int limit});
  Future<PoemModel?> getPoem(String poemId);
  Future<List<PoemModel>> getPoetPoems(String poetId, {int limit});
  Future<List<PoemModel>> searchPoems(String query, {int limit});
  Future<void> createPoem(PoemModel poem);
  Future<void> updatePoem(PoemModel poem);
  Future<void> deletePoem(String poemId);
}

abstract class UsersRemoteDataSource {
  Future<UserModel?> getUser(String userId);
  Future<void> createUser(UserModel user);
  Future<void> updateUser(UserModel user);
  Future<List<UserModel>> searchUsers(String query, {int limit});

  /// بحث دقيق باسم المستخدم (غير حساس للحالة) — لفحص التفرد قبل الحفظ.
  Future<UserModel?> findUserByUsername(String username);

  /// صفحة شعراء لـ«اكتشف الشعراء» — sort: 'new' | 'active'
  /// [school]: ترشيح حسب المدرسة الشعرية (poetic_schools JSON contains) — اختياري.
  Future<List<UserModel>> listPoets({
    required String sort,
    required int limit,
    required int offset,
    String? school,
  });
}

abstract class CommentsRemoteDataSource {
  Future<List<CommentModel>> getComments(String poemId);
  Future<void> addComment(CommentModel comment);
  Future<void> deleteComment(String poemId, String commentId);
  Future<void> likeComment(
      String commentId, String poemId, String userId);
  Future<void> unlikeComment(
      String commentId, String poemId, String userId);
}

/// صف متابعة من الخادم مربوط بهوية العرض — أساس قوائم المتابعين/المتابَعين
/// عبر الأجهزة (لا أسماء نصية — الكل بمعرّفات).
class RemoteFollowRow {
  const RemoteFollowRow({
    required this.followerId,
    required this.followingId,
    required this.createdAt,
    required this.user,
  });

  final String followerId;
  final String followingId;
  final DateTime createdAt;

  /// مستخدم كامل من الخادم (users.*) — آمن للترطيب محليًا.
  final UserModel user;
}

abstract class InteractionsRemoteDataSource {
  Future<void> likePoem(String poemId, String userId);
  Future<void> unlikePoem(String poemId, String userId);
  Future<void> savePoem(String poemId, String userId);
  Future<void> unsavePoem(String poemId, String userId);
  Future<void> sharePoem(String poemId, String userId);
  Future<void> recordView(String poemId, String userId);
  Future<void> follow(String followerId, String followingId);
  Future<void> unfollow(String followerId, String followingId);

  /// صفحة علاقات متابعة من الخادم (الأحدث أولًا).
  /// [direction]: 'followers' = المتابِعون لـ [userId]، 'following' = المتابَعون.
  /// [query]: ترشيح على name/username (ilike) — يُقتطع داخليًا للحد الأمثل.
  /// يُفترض أن يعيد الصفوف بنفس ترتيب `follows.created_at desc`.
  Future<List<RemoteFollowRow>> fetchFollowList({
    required String userId,
    required String direction,
    required int limit,
    required int offset,
    String query,
  });
}

abstract class ArchiveRemoteDataSource {
  Future<void> createNote(PoetryNote note);
  Future<void> updateNote(PoetryNote note);
  Future<void> deleteNote(String noteId);
  Future<List<PoetryNote>> getNotes();
}

abstract class NotificationsRemoteDataSource {
  Future<List<NotificationRemoteItem>> getNotifications(String userId);
}

/// عنصر إشعار من الخادم (مجرّد عن جدول drift)
class NotificationRemoteItem {
  const NotificationRemoteItem({
    required this.id,
    required this.recipientId,
    required this.senderId,
    required this.type,
    this.referenceId,
    required this.title,
    required this.body,
    this.content,
    required this.isRead,
    required this.createdAt,
  });

  final String id;
  final String recipientId;
  final String senderId;
  final String type;
  final String? referenceId;
  final String title;
  final String body;
  final String? content;
  final bool isRead;
  final DateTime createdAt;
}

abstract class SettingsRemoteDataSource {
  Future<Map<String, String>> getSettings(String userId);
  Future<void> putSetting(String userId, String key, String value);
}
