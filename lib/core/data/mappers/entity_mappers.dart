/// محوّلات: نماذج التطبيق (Models) <-> صفوف قاعدة البيانات (Entities)
/// <-> JSON المزامنة (خالٍ من Timestamps — آمن لـ jsonEncode)
///
/// قواعد التحويل:
/// - التواريخ تُخزَّن epoch ms وتعاد كـ DateTime (الصيغة المشتركة مع PostgreSQL)
/// - قوائم JSON تُخزَّن نصوصاً (tags, awards, poeticSchools, relatedPoemIds)
/// - `*ToSyncJson` لا يحتوي أي نوع غير JSON-safe (لا Timestamps)
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/database/database_constants.dart';
import 'package:qased/core/models/comment_model.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/models/user_model.dart';

// ==================== أدوات عامة ====================

int? dtToMs(DateTime? d) => d?.millisecondsSinceEpoch;
int dtToMsNow(DateTime d) => d.millisecondsSinceEpoch;
DateTime msToDt(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);

/// رابط سحابي فقط لعمود `*_url` المحلي: المسارات المحلية الدائمة
/// للعرض/التشغيل دون اتصال تبقى في `poem_media.localPath` وحدها.
String? remoteUrlOrNull(String? v) =>
    (v != null && v.startsWith('http')) ? v : null;

String listToJson(List<String> items) => jsonEncode(items);
List<String> jsonToList(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is List) return decoded.map((e) => '$e').toList();
  } catch (_) {}
  return const [];
}

// ==================== القصائد ====================

extension PoemModelMapper on PoemModel {
  /// صف قاعدة البيانات (إدراج/استبدال)
  PoemsCompanion toCompanion({String syncStatus = 'pending'}) {
    return PoemsCompanion(
      id: Value(id),
      poetId: Value(poetId),
      poetName: Value(poetName),
      poetImage: Value(poetImage),
      title: Value(title),
      content: Value(content),
      poemType: Value(poemTypeToDb(poemType)),
      visibility: const Value('public'),
      mediaType: Value(_mediaTypeOf(this)),
      audioUrl: Value(remoteUrlOrNull(audioUrl)),
      backgroundMusic: Value(backgroundMusic),
      videoUrl: Value(remoteUrlOrNull(videoUrl)),
      tags: Value(listToJson(tags)),
      likesCount: Value(likesCount),
      commentsCount: Value(commentsCount),
      sharesCount: Value(sharesCount),
      viewsCount: Value(viewsCount),
      createdAt: Value(dtToMs(createdAt) ?? 0),
      updatedAt: Value(dtToMs(updatedAt ?? createdAt) ?? 0),
      syncStatus: Value(syncStatus),
    );
  }

  /// JSON مزامنة آمن (بلا Timestamps)
  Map<String, dynamic> toSyncJson() => {
        'id': id,
        'poetId': poetId,
        'poetName': poetName,
        'poetImage': poetImage,
        'title': title,
        'content': content,
        'poemType': poemTypeToDb(poemType),
        'audioUrl': audioUrl,
        'backgroundMusic': backgroundMusic,
        'videoUrl': videoUrl,
        'videoAspectRatio': videoAspectRatio,
        'videoWidth': videoWidth,
        'videoHeight': videoHeight,
        'videoDurationMs': videoDurationMs,
        'videoThumbnail': videoThumbnail,
        'videoThumbnailCleared': videoThumbnailCleared ?? false,
        'images': images,
        'tags': tags,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': (updatedAt ?? createdAt).toIso8601String(),
        'likesCount': likesCount,
        'commentsCount': commentsCount,
        'sharesCount': sharesCount,
        'viewsCount': viewsCount,
      };

  static String _mediaTypeOf(PoemModel p) {
    if (p.videoUrl != null && p.videoUrl!.isNotEmpty) return 'video';
    if (p.audioUrl != null && p.audioUrl!.isNotEmpty) return 'audio';
    return 'none';
  }
}

extension PoemEntityMapper on PoemEntity {
  PoemModel toModel({bool isLiked = false, bool isSaved = false}) {
    return PoemModel(
      id: id,
      poetId: poetId,
      poetName: poetName,
      poetImage: poetImage,
      title: title,
      content: content,
      poemType: poemTypeFromDb(poemType),
      audioUrl: audioUrl,
      backgroundMusic: backgroundMusic,
      videoUrl: videoUrl,
      tags: jsonToList(tags),
      createdAt: msToDt(createdAt),
      updatedAt: msToDt(updatedAt),
      likesCount: likesCount,
      commentsCount: commentsCount,
      sharesCount: sharesCount,
      viewsCount: viewsCount,
      isLiked: isLiked,
      isSaved: isSaved,
      syncStatus: syncStatus,
    );
  }
}

// ==================== المستخدمون ====================

extension UserModelMapper on UserModel {
  UsersCompanion toCompanion({String syncStatus = 'pending'}) {
    return UsersCompanion(
      id: Value(id),
      name: Value(name),
      email: Value(email),
      avatar: Value(avatar),
      profileImage: Value(profileImage),
      userType: Value(userTypeToDb(userType)),
      bio: Value(bio),
      country: Value(country),
      poeticSchools: Value(listToJson(poeticSchools)),
      awards: Value(awards != null ? listToJson(awards!) : null),
      joinedAt: Value(dtToMs(joinedAt)),
      // لا نكتب null فوق قيمة موجودة — Value.absent يُبقي ما في القاعدة
      username: username == null ? const Value.absent() : Value(username),
      followersCount: Value(followersCount),
      followingCount: Value(followingCount),
      poemsCount: Value(poemsCount),
      createdAt: Value(dtToMs(createdAt) ?? 0),
      updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      syncStatus: Value(syncStatus),
    );
  }

  Map<String, dynamic> toSyncJson() => {
        'id': id,
        'name': name,
        'email': email,
        'avatar': avatar,
        'profileImage': profileImage,
        'userType': userTypeToDb(userType),
        'bio': bio,
        'country': country,
        'poeticSchools': poeticSchools,
        'awards': awards,
        'joinedAt': joinedAt?.toIso8601String(),
        'followersCount': followersCount,
        'followingCount': followingCount,
        'poemsCount': poemsCount,
        'createdAt': createdAt.toIso8601String(),
        'username': username,
      };
}

extension UserEntityMapper on UserEntity {
  UserModel toModel() {
    return UserModel(
      id: id,
      name: name,
      email: email,
      profileImage: profileImage,
      avatar: avatar,
      userType: userTypeFromDb(userType),
      bio: bio,
      poeticSchools: jsonToList(poeticSchools),
      createdAt: msToDt(createdAt),
      joinedAt: joinedAt != null ? msToDt(joinedAt!) : null,
      followersCount: followersCount,
      followingCount: followingCount,
      poemsCount: poemsCount,
      awards: awards != null ? jsonToList(awards) : null,
      country: country,
      username: username,
    );
  }
}

// ==================== التعليقات ====================

extension CommentModelMapper on CommentModel {
  /// صف قاعدة البيانات — العدّاد يأخذ عدد likes الفعلي
  CommentsCompanion toCompanion({String syncStatus = 'pending', bool isDeleted = false}) {
    return CommentsCompanion(
      id: Value(id),
      poemId: Value(poemId),
      userId: Value(userId),
      userName: Value(userName),
      userImage: Value(userImage),
      content: Value(content),
      likesCount: Value(likes.length),
      isDeleted: Value(isDeleted),
      createdAt: Value(dtToMs(createdAt) ?? 0),
      updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      syncStatus: Value(syncStatus),
    );
  }

  /// JSON مزامنة آمن — يعيد الحالة كاملة للخادم
  Map<String, dynamic> toSyncJson() => {
        'id': id,
        'poemId': poemId,
        'userId': userId,
        'userName': userName,
        'userImage': userImage,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
        'likes': likes,
      };
}

extension CommentEntityMapper on CommentEntity {
  /// [knownLikers] معرّفات المعجبين المعروفين محليًا (جدول comment_likes).
  /// تُكمل القائمة بـ '' حتى يبقى `likes.length == likesCount` (عدّاد الموديل).
  CommentModel toModel({List<String> knownLikers = const []}) {
    final padded = knownLikers.length >= likesCount
        ? knownLikers.sublist(0, likesCount)
        : <String>[
            ...knownLikers,
            ...List.filled(likesCount - knownLikers.length, ''),
          ];
    return CommentModel(
      id: id,
      poemId: poemId,
      userId: userId,
      userName: userName,
      userImage: userImage,
      content: content,
      createdAt: msToDt(createdAt),
      likes: padded,
      replies: const [],
    );
  }

  /// من JSON مزامنة (بلا Timestamps)
  static CommentEntity fromSyncJson(Map<String, dynamic> json) {
    return CommentEntity(
      version: 1,
      id: json['id'] as String,
      poemId: json['poemId'] as String,
      userId: json['userId'] as String,
      userName: (json['userName'] as String?) ?? '',
      userImage: json['userImage'] as String?,
      content: json['content'] as String,
      likesCount: ((json['likes'] as List?) ?? const []).length,
      isDeleted: false,
      createdAt: DateTime.parse(json['createdAt'] as String).millisecondsSinceEpoch,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      syncStatus: 'pending',
    );
  }
}

// ==================== الأرشيف (ملاحظات) ====================

extension PoetryNoteMapper on PoetryNote {
  PoetryNotesCompanion toCompanion({String syncStatus = 'pending'}) {
    return PoetryNotesCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      content: Value(content),
      noteType: Value(type.name),
      noteCategory: Value(category.name),
      mood: Value(mood),
      inspiration: Value(inspiration),
      tags: Value(listToJson(tags)),
      relatedPoemIds: Value(listToJson(relatedPoemIds)),
      isFavorite: Value(isFavorite),
      isPublic: Value(isPublic),
      viewsCount: Value(viewsCount),
      sharesCount: Value(sharesCount),
      createdAt: Value(dtToMs(createdAt) ?? 0),
      updatedAt: Value(dtToMs(updatedAt) ?? 0),
      syncStatus: Value(syncStatus),
    );
  }

  Map<String, dynamic> toSyncJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'content': content,
        'type': type.name,
        'category': category.name,
        'mood': mood,
        'inspiration': inspiration,
        'tags': tags,
        'relatedPoemIds': relatedPoemIds,
        'isFavorite': isFavorite,
        'isPublic': isPublic,
        'viewsCount': viewsCount,
        'sharesCount': sharesCount,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}

extension PoetryNoteToEntity on PoetryNote {
  /// كيان قاعدة البيانات من الموديل (مع ترميز القوائم JSON)
  PoetryNoteEntity toEntity({String syncStatus = 'pending'}) {
    return PoetryNoteEntity(
      version: 1,
      id: id,
      userId: userId,
      title: title,
      content: content,
      noteType: type.name,
      noteCategory: category.name,
      mood: mood,
      inspiration: inspiration,
      tags: listToJson(tags),
      relatedPoemIds: listToJson(relatedPoemIds),
      isFavorite: isFavorite,
      isPublic: isPublic,
      viewsCount: viewsCount,
      sharesCount: sharesCount,
      isDeleted: false,
      createdAt: createdAt.millisecondsSinceEpoch,
      updatedAt: updatedAt.millisecondsSinceEpoch,
      syncStatus: syncStatus,
    );
  }
}

extension PoetryNoteEntityMapper on PoetryNoteEntity {
  PoetryNote toModel() {
    return PoetryNote(
      id: id,
      userId: userId,
      title: title,
      content: content,
      type: NoteType.values.firstWhere((e) => e.name == noteType,
          orElse: () => NoteType.draft),
      category: NoteCategory.values.firstWhere((e) => e.name == noteCategory,
          orElse: () => NoteCategory.personal),
      createdAt: msToDt(createdAt),
      updatedAt: msToDt(updatedAt),
      tags: jsonToList(tags),
      isFavorite: isFavorite,
      mood: mood,
      inspiration: inspiration,
      relatedPoemIds: jsonToList(relatedPoemIds),
      viewsCount: viewsCount,
      sharesCount: sharesCount,
      isPublic: isPublic,
    );
  }

  static PoetryNoteEntity fromSyncJson(Map<String, dynamic> json) {
    return PoetryNoteEntity(
      version: 1,
      id: json['id'] as String,
      userId: json['userId'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      noteType: (json['type'] as String?) ?? 'draft',
      noteCategory: (json['category'] as String?) ?? 'personal',
      mood: json['mood'] as String?,
      inspiration: json['inspiration'] as String?,
      tags: listToJson((json['tags'] as List?)?.map((e) => '$e').toList() ?? const []),
      relatedPoemIds: listToJson(
          (json['relatedPoemIds'] as List?)?.map((e) => '$e').toList() ?? const []),
      isFavorite: (json['isFavorite'] as bool?) ?? false,
      isPublic: (json['isPublic'] as bool?) ?? false,
      viewsCount: (json['viewsCount'] as int?) ?? 0,
      sharesCount: (json['sharesCount'] as int?) ?? 0,
      isDeleted: false,
      createdAt: DateTime.parse(json['createdAt'] as String).millisecondsSinceEpoch,
      updatedAt: DateTime.parse(json['updatedAt'] as String).millisecondsSinceEpoch,
      syncStatus: 'pending',
    );
  }
}

// ==================== الإشعارات ====================

/// من/إلى صف قاعدة البيانات — الإشعارات تصل من الخادم (server-authored)
extension NotificationEntityMapper on NotificationEntity {
  Map<String, dynamic> toSyncJson() => {
        'id': id,
        'recipientId': recipientId,
        'senderId': senderId,
        'type': notificationType,
        'referenceId': referenceId,
        'title': title,
        'body': body,
        'content': content,
        'isRead': isRead,
        'createdAt': msToDt(createdAt).toIso8601String(),
      };
}
