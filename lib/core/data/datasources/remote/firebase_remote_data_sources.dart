import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qased/core/data/datasources/remote/remote_data_sources.dart';
import 'package:qased/core/models/comment_model.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/models/user_model.dart';
import 'package:qased/core/services/firebase_service.dart';
import 'package:qased/core/services/firestore_service.dart';
import 'package:qased/core/services/interactions_service.dart';
import 'package:qased/core/services/notification_service.dart';
import 'package:qased/core/services/poetry_archive_service.dart';

/// تنفيذ المصادر البعيدة فوق Firebase الحالي — أغلفة رقيقة
/// فوق الخدمات الموجودة (لا نقل منطق، لا تغيير سلوكيات الخادم).
///
/// هذه الطبقة هي "نقطة الانتقال" الوحيدة: استبدالها بتنفيذ Supabase
/// لاحقًا لا يمسّ المستودعات ولا الشاشات.
///
/// ملاحظتان على الاتساق:
/// - التعليقات تُنشَأ بمعرّف UUID الخاص بنا (وليس timestamp) لتطابق
///   SQLite/PostgreSQL — نفس نمط الكتابة في Firestore (set + increment).
/// - بعض الخدمات لا تملك نداءات limit → نطبّق `.take()` في الغلاف.
class FirebasePoemsRemote implements PoemsRemoteDataSource {
  FirebasePoemsRemote([FirestoreService? service])
      : _service = service ?? FirestoreService();

  final FirestoreService _service;

  @override
  Future<List<PoemModel>> getAllPoems({int limit = 20}) =>
      _service.getAllPoems(limit: limit);

  @override
  Future<PoemModel?> getPoem(String poemId) => _service.getPoem(poemId);

  @override
  Future<List<PoemModel>> getPoetPoems(String poetId, {int limit = 20}) =>
      _service.getPoetPoems(poetId, limit: limit);

  @override
  Future<List<PoemModel>> searchPoems(String query, {int limit = 20}) async =>
      (await _service.searchPoems(query)).take(limit).toList();

  @override
  Future<void> createPoem(PoemModel poem) => _service.addPoem(poem);

  @override
  Future<void> updatePoem(PoemModel poem) => _service.updatePoem(poem.id, {
        'title': poem.title,
        'content': poem.content,
        'tags': poem.tags,
        'audioUrl': poem.audioUrl,
        'videoUrl': poem.videoUrl,
        'backgroundMusic': poem.backgroundMusic,
        'updatedAt': DateTime.now().toIso8601String(),
      });

  @override
  Future<void> deletePoem(String poemId) => _service.deletePoem(poemId);
}

class FirebaseUsersRemote implements UsersRemoteDataSource {
  FirebaseUsersRemote([FirestoreService? service])
      : _service = service ?? FirestoreService();

  final FirestoreService _service;

  @override
  Future<UserModel?> getUser(String userId) => _service.getUserData(userId);

  @override
  Future<void> createUser(UserModel user) async {
    final data = user.toJson();
    data['id'] = user.id;
    data['profileImage'] = user.profileImage;
    data['country'] = user.country;
    await FirebaseService().firestore
        .collection('users')
        .doc(user.id)
        .set(data, SetOptions(merge: true));
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await _service.updateUserProfile(user.id, {
      'name': user.name,
      'bio': user.bio,
      'avatar': user.avatar,
      'profileImage': user.profileImage,
      'poeticSchools': user.poeticSchools,
      'awards': user.awards,
      'country': user.country,
    });
  }

  @override
  Future<List<UserModel>> searchUsers(String query, {int limit = 20}) async =>
      (await _service.searchUsers(query)).take(limit).toList();
}

class FirebaseCommentsRemote implements CommentsRemoteDataSource {
  FirebaseCommentsRemote([InteractionsService? service])
      : _service = service ?? InteractionsService();

  final InteractionsService _service;

  @override
  Future<List<CommentModel>> getComments(String poemId) =>
      _service.getPoemComments(poemId);

  @override
  Future<void> addComment(CommentModel comment) async {
    // كتابة مباشرة بمعرّف UUID (تطابق SQLite) — نفس سلوك الخادم:
    // set للتعليق ثم increment لعدّاد القصيدة.
    final firestore = FirebaseService().firestore;
    await firestore
        .collection('poems')
        .doc(comment.poemId)
        .collection('comments')
        .doc(comment.id)
        .set(comment.toJson());
    await firestore.collection('poems').doc(comment.poemId).update({
      'commentsCount': FieldValue.increment(1),
    });
  }

  @override
  Future<void> deleteComment(String poemId, String commentId) =>
      _service.deleteComment(poemId, commentId);

  @override
  Future<void> likeComment(String commentId, String poemId, String userId) =>
      _service.likeComment(poemId, commentId, userId);

  @override
  Future<void> unlikeComment(String commentId, String poemId, String userId) =>
      _service.unlikeComment(poemId, commentId, userId);
}

class FirebaseInteractionsRemote implements InteractionsRemoteDataSource {
  FirebaseInteractionsRemote(
      {InteractionsService? interactions, FirestoreService? firestore})
      : _interactions = interactions ?? InteractionsService(),
        _firestore = firestore ?? FirestoreService();

  final InteractionsService _interactions;
  final FirestoreService _firestore;

  @override
  Future<void> likePoem(String poemId, String userId) =>
      _interactions.likePoem(poemId, userId);

  @override
  Future<void> unlikePoem(String poemId, String userId) =>
      _interactions.unlikePoem(poemId, userId);

  @override
  Future<void> savePoem(String poemId, String userId) =>
      _interactions.savePoem(poemId, userId);

  @override
  Future<void> unsavePoem(String poemId, String userId) =>
      _interactions.unsavePoem(poemId, userId);

  @override
  Future<void> sharePoem(String poemId, String userId) =>
      _interactions.sharePoem(poemId, userId);

  @override
  Future<void> recordView(String poemId, String userId) =>
      _interactions.recordView(poemId, userId);

  @override
  Future<void> follow(String followerId, String followingId) =>
      _firestore.followUser(followerId, followingId);

  @override
  Future<void> unfollow(String followerId, String followingId) =>
      _firestore.unfollowUser(followerId, followingId);
}

class FirebaseArchiveRemote implements ArchiveRemoteDataSource {
  FirebaseArchiveRemote([PoetryArchiveService? service])
      : _service = service ?? PoetryArchiveService();

  final PoetryArchiveService _service;

  @override
  Future<void> createNote(PoetryNote note) => _service.addNote(note);

  @override
  Future<void> updateNote(PoetryNote note) => _service.updateNote(note);

  @override
  Future<void> deleteNote(String noteId) => _service.deleteNote(noteId);

  @override
  Future<List<PoetryNote>> getNotes() => _service.getUserNotes();
}

class FirebaseNotificationsRemote implements NotificationsRemoteDataSource {
  FirebaseNotificationsRemote([NotificationService? service])
      : _service = service ?? NotificationService();

  final NotificationService _service;

  @override
  Future<List<NotificationRemoteItem>> getNotifications(String userId) async {
    await _service.loadNotifications(userId);
    return _service.notifications
        .map((n) => NotificationRemoteItem(
              id: n.id,
              recipientId: userId,
              senderId: n.userId ?? '',
              type: n.type.name,
              referenceId: n.relatedPoemId,
              title: n.title,
              body: n.body,
              content: null,
              isRead: n.isRead,
              createdAt: n.createdAt,
            ))
        .toList();
  }
}

class FirebaseSettingsRemote implements SettingsRemoteDataSource {
  FirebaseSettingsRemote();

  /// نفس مسار SettingsProvider الحالي:
  /// users/{userId}/settings/preferences (مجموعة فرعية مستند واحد)
  DocumentReference<Map<String, dynamic>> _prefsRef(String userId) =>
      FirebaseService().firestore
          .collection('users')
          .doc(userId)
          .collection('settings')
          .doc('preferences');

  @override
  Future<Map<String, String>> getSettings(String userId) async {
    final doc = await _prefsRef(userId).get();
    final data = doc.data();
    if (data == null) return {};
    return data.map((k, v) => MapEntry(k, '$v'));
  }

  @override
  Future<void> putSetting(String userId, String key, String value) async {
    await _prefsRef(userId).set(
      {key: value},
      SetOptions(merge: true),
    );
  }
}
