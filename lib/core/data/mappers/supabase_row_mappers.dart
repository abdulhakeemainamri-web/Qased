/// خرائط صفوف PostgreSQL (snake_case + epoch ms) ↔ نماذج التطبيق.
///
/// دوال نقية بلا اتصال — تُختبر مباشرة. الصياغة مطابقة لمخطط
/// `supabase/migrations/*.sql` (bigint epoch ms UTC، مصفوفات JSON نصية).
/// `isLiked/isSaved` لا وجود لها في السحابة (حالة مستخدم محلي) → false.
library;

import 'dart:convert';

import 'package:qased/core/data/datasources/remote/remote_data_sources.dart';
import 'package:qased/core/models/comment_model.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/models/user_model.dart';

// ==================== مساعدات ====================

int _ms(DateTime? d) => d?.millisecondsSinceEpoch ?? 0;

DateTime? _dtOrNull(Object? ms) {
  if (ms is int) return DateTime.fromMillisecondsSinceEpoch(ms);
  if (ms is num) return DateTime.fromMillisecondsSinceEpoch(ms.toInt());
  return null;
}

DateTime _dt(Object? ms, {DateTime? fallback}) =>
    _dtOrNull(ms) ?? fallback ?? DateTime.fromMillisecondsSinceEpoch(0);

String _encodeList(List<String> items) => jsonEncode(items);

List<String> _decodeList(Object? raw) {
  if (raw is List) return raw.map((e) => '$e').toList();
  if (raw is String && raw.isNotEmpty) {
    try {
      final v = jsonDecode(raw);
      if (v is List) return v.map((e) => '$e').toList();
    } catch (_) {
      return const [];
    }
  }
  return const [];
}

List<String>? _decodeListNullable(Object? raw) {
  if (raw == null) return null;
  final v = _decodeList(raw);
  return v.isEmpty && raw is String && raw.isEmpty ? null : v;
}

double? _toDoubleOrNull(Object? v) {
  if (v is num && v.isFinite && v > 0) return v.toDouble();
  return null;
}

int? _toIntOrNull(Object? v) {
  if (v is num) return v.toInt();
  return null;
}

int? _toBigIntOrNull(Object? v) {
  if (v is num) return v.toInt();
  return null;
}

int _toInt(Object? v, [int fallback = 0]) =>
    v is num ? v.toInt() : fallback;

bool _toBool(Object? v, [bool fallback = false]) =>
    v is bool ? v : fallback;

String? _toStrOrNull(Object? v) => v == null ? null : '$v';

/// روابط سحابية فقط تصل PostgreSQL: المسارات المحلية الدائمة (عرض/
/// تشغيل دون اتصال) تُصفّى هنا حتى لا تُحفظ مسارات جهاز في السحابة.
String? _remoteOrNull(String? v) =>
    (v != null && v.startsWith('http')) ? v : null;

List<String> _remoteList(List<String> items) =>
    items.where((u) => u.startsWith('http')).toList();

// ==================== القصائد ====================

/// صف جاهز للإدراج/التحديث في `poems`.
Map<String, dynamic> poemToRow(PoemModel p) {
  final remoteVideo = _remoteOrNull(p.videoUrl);
  final remoteAudio = _remoteOrNull(p.audioUrl);
  final hasVideo = remoteVideo != null;
  final hasAudio = remoteAudio != null;
  return <String, dynamic>{
    'id': p.id,
    'poet_id': p.poetId,
    'poet_name': p.poetName,
    'poet_image': _remoteOrNull(p.poetImage),
    'title': p.title,
    'content': p.content,
    'poem_type': p.poemType.name,
    'media_type': hasVideo ? 'video' : (hasAudio ? 'audio' : 'none'),
    'audio_url': remoteAudio,
    'background_music': p.backgroundMusic,
    'video_url': remoteVideo,
    'video_aspect_ratio': p.videoAspectRatio,
    'video_width': p.videoWidth,
    'video_height': p.videoHeight,
    'video_duration_ms': p.videoDurationMs,
    'video_thumbnail': _remoteOrNull(p.videoThumbnail),
    'images': _encodeList(_remoteList(p.images)), // يحتاج ترحيل 0005
    'tags': _encodeList(p.tags),
    'likes_count': p.likesCount,
    'comments_count': p.commentsCount,
    'shares_count': p.sharesCount,
    'views_count': p.viewsCount,
    'is_deleted': false,
    'created_at': _ms(p.createdAt),
    'updated_at': _ms(p.updatedAt ?? p.createdAt),
    'version': 1,
    'sync_status': 'synced',
  };
}

/// عمليات `updatePoem` — الطراز القديم (محتوى) + وسائط الفيديو.
/// `video_*` التفصيلية تُرسل فقط عند معرفتها — تحديث جزئي (مثل إعادة
/// بناء النموذج في شاشة التعديل) لا يمسح بيانات الخادم بالأصفار/الفارغ.
Map<String, dynamic> poemUpdateFields(PoemModel p) {
  final fields = <String, dynamic>{
    'title': p.title,
    'content': p.content,
    'tags': _encodeList(p.tags),
    'audio_url': _remoteOrNull(p.audioUrl),
    // رابط الفيديو قابل للإزالة (null يمحو القيمة) — يبقى دائمًا
    'video_url': _remoteOrNull(p.videoUrl),
    'images': _encodeList(_remoteList(p.images)), // يحتاج ترحيل 0005
    'background_music': p.backgroundMusic,
    'updated_at': DateTime.now().millisecondsSinceEpoch,
    'sync_status': 'synced',
  };
  if (p.videoAspectRatio != null) fields['video_aspect_ratio'] = p.videoAspectRatio;
  if (p.videoWidth != null) fields['video_width'] = p.videoWidth;
  if (p.videoHeight != null) fields['video_height'] = p.videoHeight;
  if (p.videoDurationMs != null) fields['video_duration_ms'] = p.videoDurationMs;
  final thumb = _remoteOrNull(p.videoThumbnail);
  if (p.videoThumbnailCleared == true) {
    fields['video_thumbnail'] = null; // العلم يتفوق على أي غلاف قديم
  } else if (thumb != null) {
    fields['video_thumbnail'] = thumb;
  } else if (p.videoUrl == null) {
    // لا يوجد فيديو في هذه النسخة (فيديو أُزيل أو قصيدة بلا فيديو) —
    // لا نُبقي غلاف فيديو يتيمًا على الخادم (video_url تُفرَّغ دائمًا
    // في هذا الفرع، فالغلاف تابع لها).
    fields['video_thumbnail'] = null;
  }
  // خلاف ذلك (فيديو قائم بلا غلاف جديد معلق بعد): لا نرسل الغلاف —
  // يبقى الغلاف القائم على الخادم حتى يصل الغلاف الجديد (تفادٍ لسحابة
  // بلا غلاف أثناء إعادة المحاولة).
  return fields;
}

PoemModel poemFromRow(Map<String, dynamic> row) {
  final createdMs = row['created_at'];
  return PoemModel(
    id: '${row['id']}',
    poetId: '${row['poet_id'] ?? ''}',
    poetName: '${row['poet_name'] ?? ''}',
    poetImage: _toStrOrNull(row['poet_image']),
    title: '${row['title'] ?? ''}',
    content: '${row['content'] ?? ''}',
    poemType: poemTypeFromDb('${row['poem_type'] ?? 'free'}'),
    audioUrl: _toStrOrNull(row['audio_url']),
    backgroundMusic: _toStrOrNull(row['background_music']),
    videoUrl: _toStrOrNull(row['video_url']),
    videoThumbnail: _toStrOrNull(row['video_thumbnail']),
    videoAspectRatio: _toDoubleOrNull(row['video_aspect_ratio']),
    videoWidth: _toIntOrNull(row['video_width']),
    videoHeight: _toIntOrNull(row['video_height']),
    videoDurationMs: _toBigIntOrNull(row['video_duration_ms']),
    images: _decodeList(row['images']),
    tags: _decodeList(row['tags']),
    createdAt: _dt(createdMs),
    updatedAt: _dtOrNull(row['updated_at']),
    likesCount: _toInt(row['likes_count']),
    commentsCount: _toInt(row['comments_count']),
    sharesCount: _toInt(row['shares_count']),
    viewsCount: _toInt(row['views_count']),
  );
}

PoemType poemTypeFromDb(String v) {
  switch (v) {
    case 'classical':
      return PoemType.classical;
    case 'prose':
      return PoemType.prose;
    default:
      return PoemType.free;
  }
}

// ==================== المستخدمون ====================

Map<String, dynamic> userToRow(UserModel u) => <String, dynamic>{
      'id': u.id,
      'name': u.name,
      'email': u.email,
      'avatar': _remoteOrNull(u.avatar) ?? '',
      'profile_image': _remoteOrNull(u.profileImage),
      'user_type': u.userType.name,
      'bio': u.bio,
      'country': u.country,
      'poetic_schools': _encodeList(u.poeticSchools),
      'awards': u.awards == null ? null : jsonEncode(u.awards),
      'joined_at': u.joinedAt?.millisecondsSinceEpoch,
      if (u.username != null) 'username': u.username,
      'followers_count': u.followersCount,
      'following_count': u.followingCount,
      'poems_count': u.poemsCount,
      'is_active': true,
      'is_deleted': false,
      'created_at': _ms(u.createdAt),
      'updated_at': DateTime.now().millisecondsSinceEpoch,
      'version': 1,
      'sync_status': 'synced',
    };

/// عمليات `updateUser` — بيانات الملف الشخصي فقط.
/// صورة محلية معلّقة (لم تُرفع بعد) لا تُرسل: يُحذف الحقلان من
/// الحمولة فيبقى رابط السحابة السابق سليماً حتى تكتمل المزامنة.
Map<String, dynamic> userUpdateFields(UserModel u) {
  final fields = <String, dynamic>{
    'name': u.name,
    'bio': u.bio,
    'avatar': _remoteOrNull(u.avatar),
    'profile_image': _remoteOrNull(u.profileImage),
    'poetic_schools': _encodeList(u.poeticSchools),
    'awards': u.awards == null ? null : jsonEncode(u.awards),
    'country': u.country,
    'updated_at': DateTime.now().millisecondsSinceEpoch,
    'sync_status': 'synced',
  };
  if (u.username != null) {
    fields['username'] = u.username!.trim().isEmpty ? null : u.username;
  }
  if (fields['avatar'] == null) fields.remove('avatar');
  if (fields['profile_image'] == null) fields.remove('profile_image');
  return fields;
}

UserModel userFromRow(Map<String, dynamic> row) => UserModel(
      id: '${row['id']}',
      username: (row['username'] as String?)?.trim().isEmpty == true
          ? null
          : (row['username'] as String?)?.trim(),
      name: '${row['name'] ?? ''}',
      email: '${row['email'] ?? ''}',
      profileImage: _toStrOrNull(row['profile_image']),
      avatar: '${row['avatar'] ?? ''}',
      userType: '${row['user_type'] ?? 'reader'}' == 'poet'
          ? UserType.poet
          : UserType.reader,
      bio: '${row['bio'] ?? ''}',
      poeticSchools: _decodeList(row['poetic_schools']),
      createdAt: _dt(row['created_at']),
      joinedAt: _dtOrNull(row['joined_at']),
      followersCount: _toInt(row['followers_count']),
      followingCount: _toInt(row['following_count']),
      poemsCount: _toInt(row['poems_count']),
      awards: _decodeListNullable(row['awards']),
      country: '${row['country'] ?? ''}',
    );

// ==================== التعليقات ====================

Map<String, dynamic> commentToRow(CommentModel c) => <String, dynamic>{
      'id': c.id,
      'poem_id': c.poemId,
      'user_id': c.userId,
      'user_name': c.userName,
      'user_image': c.userImage,
      'content': c.content,
      'likes_count': c.likes.length,
      'is_deleted': false,
      'created_at': _ms(c.createdAt),
      'updated_at': _ms(c.createdAt),
      'version': 1,
      'sync_status': 'synced',
    };

/// صف تعليق مع إعجاباته المضمّنة (`select('*, comment_likes(user_id)')`).
CommentModel commentFromRow(Map<String, dynamic> row) {
  final embedded = row['comment_likes'];
  final likes = <String>[];
  if (embedded is List) {
    for (final e in embedded) {
      if (e is Map && e['user_id'] != null) likes.add('${e['user_id']}');
    }
  }
  return CommentModel(
    id: '${row['id']}',
    poemId: '${row['poem_id']}',
    userId: '${row['user_id']}',
    userName: '${row['user_name'] ?? ''}',
    userImage: _toStrOrNull(row['user_image']),
    content: '${row['content'] ?? ''}',
    createdAt: _dt(row['created_at']),
    likes: likes,
  );
}

// ==================== الأرشيف الشعري ====================

Map<String, dynamic> noteToRow(PoetryNote n) => <String, dynamic>{
      'id': n.id,
      'user_id': n.userId,
      'title': n.title,
      'content': n.content,
      'note_type': n.type.name,
      'note_category': n.category.name,
      'mood': n.mood,
      'inspiration': n.inspiration,
      'tags': _encodeList(n.tags),
      'related_poem_ids': _encodeList(n.relatedPoemIds),
      'is_favorite': n.isFavorite,
      'is_public': n.isPublic,
      'views_count': n.viewsCount,
      'shares_count': n.sharesCount,
      'is_deleted': false,
      'created_at': _ms(n.createdAt),
      'updated_at': _ms(n.updatedAt),
      'version': 1,
      'sync_status': 'synced',
    };

Map<String, dynamic> noteUpdateFields(PoetryNote n) => <String, dynamic>{
      'title': n.title,
      'content': n.content,
      'note_type': n.type.name,
      'note_category': n.category.name,
      'mood': n.mood,
      'inspiration': n.inspiration,
      'tags': _encodeList(n.tags),
      'related_poem_ids': _encodeList(n.relatedPoemIds),
      'is_favorite': n.isFavorite,
      'is_public': n.isPublic,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
      'sync_status': 'synced',
    };

PoetryNote noteFromRow(Map<String, dynamic> row) => PoetryNote(
      id: '${row['id']}',
      userId: '${row['user_id']}',
      title: '${row['title'] ?? ''}',
      content: '${row['content'] ?? ''}',
      type: noteTypeFromDb('${row['note_type'] ?? 'draft'}'),
      category: noteCategoryFromDb('${row['note_category'] ?? 'personal'}'),
      createdAt: _dt(row['created_at']),
      updatedAt: _dt(row['updated_at'], fallback: _dt(row['created_at'])),
      tags: _decodeList(row['tags']),
      isFavorite: _toBool(row['is_favorite']),
      mood: _toStrOrNull(row['mood']),
      inspiration: _toStrOrNull(row['inspiration']),
      relatedPoemIds: _decodeList(row['related_poem_ids']),
      viewsCount: _toInt(row['views_count']),
      sharesCount: _toInt(row['shares_count']),
      isPublic: _toBool(row['is_public']),
    );

NoteType noteTypeFromDb(String v) {
  for (final t in NoteType.values) {
    if (t.name == v) return t;
  }
  return NoteType.draft;
}

NoteCategory noteCategoryFromDb(String v) {
  for (final c in NoteCategory.values) {
    if (c.name == v) return c;
  }
  return NoteCategory.personal;
}

// ==================== الإشعارات ====================

NotificationRemoteItem notificationFromRow(Map<String, dynamic> row) =>
    NotificationRemoteItem(
      id: '${row['id']}',
      recipientId: '${row['recipient_id']}',
      senderId: '${row['sender_id'] ?? ''}',
      type: '${row['notification_type'] ?? 'system'}',
      referenceId: _toStrOrNull(row['reference_id']),
      title: '${row['title'] ?? ''}',
      body: '${row['body'] ?? ''}',
      content: _toStrOrNull(row['content']),
      isRead: _toBool(row['is_read']),
      createdAt: _dt(row['created_at']),
    );

// ==================== معرّفات تفاعل حتمية (idempotent) ====================
// نفس المعرّف في كل محاولة → on-conflict-do-nothing يمنع التكرار،
// والعدّاد يُرفع فقط عند الإدراج الفعلي (لا ازدواج عند إعادة المحاولة).

String likeRowId(String poemId, String userId) => 'lk_${poemId}_$userId';
String savedRowId(String poemId, String userId) => 'sv_${poemId}_$userId';
String shareRowId(String poemId, String userId) => 'sh_${poemId}_$userId';
String viewRowId(String poemId, String userId) => 'vw_${poemId}_$userId';
String commentLikeRowId(String commentId, String userId) =>
    'cl_${commentId}_$userId';
String followRowId(String followerId, String followingId) =>
    'fl_${followerId}_$followingId';

/// تنظيف نص البحث لاستعلام ilike (منع فواصل وقوس PostgREST في or()
/// ومنع أي رموز wildcard) مع ضغط المسافات المتكررة.
String sanitizeSearchQuery(String q) => q
    .replaceAll(RegExp(r'[,()\\%_]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
