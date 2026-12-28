import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:qased/core/data/datasources/remote/remote_data_sources.dart';
import 'package:qased/core/data/mappers/supabase_row_mappers.dart';
import 'package:qased/core/models/comment_model.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/models/poetry_note_model.dart';
import 'package:qased/core/models/user_model.dart';
import 'package:qased/core/services/app_logger.dart';
import 'package:qased/core/services/supabase_service.dart';

/// الأعمدة الاختيارية التي تتطلب migrations قد لا تكون مطبقة على الخادم
/// بعد (0005 صور، 0008 وسائط الفيديو). عند غياب العمود عن مخطط الخادم
/// يرمي PostgREST خطأ «عمود غير موجود» (PGRST204 / 42703) — وليس فشلًا
/// عابرًا. بدل أن تسقط كل مزامنة قصيدة إلى الأبد، نعيد المحاولة **مرة**
/// بدون هذه الأعمدة (تدهور رشيق: تصل القصيدة، وتُفقد فقط بيانات الوسائط
/// التفصيلية على الخادم — تبقى محليًا وتعود مع أي سحب بعد تطبيق الترحيل).
/// لا يدّعي هذا الكود أن الترحيل مطبّق — بل لا يفترض شيئًا.
const _kOptionalMediaColumns = <String>[
  'video_aspect_ratio',
  'video_width',
  'video_height',
  'video_duration_ms',
  'video_thumbnail',
  'images',
];

bool _isMissingColumnError(Object error) {
  final msg = error.toString().toLowerCase();
  final hintsMissing = msg.contains('pgrst204') ||
      msg.contains('42703') ||
      (msg.contains('column') &&
          (msg.contains('schema') || msg.contains('could not find')));
  if (!hintsMissing) return false;
  // نقصر التحويل: يجب أن يذكر الخطأ أحد أعمدة الوسائط الاختيارية
  return _kOptionalMediaColumns.any(msg.contains) ||
      msg.contains('poems');
}

Map<String, dynamic> _stripOptionalMediaColumns(Map<String, dynamic> row) {
  final out = Map<String, dynamic>.from(row);
  for (final c in _kOptionalMediaColumns) {
    out.remove(c);
  }
  return out;
}

/// تنفيذ مصار البوابة البعيدة مع إعادة محاولة واحدة بلا أعمدة الوسائط
/// عند خطأ «عمود غير موجود». يعيد true إن نجحت المحاولة المختزلة.
Future<T> _withOptionalMediaFallback<T>(
  Future<T> Function(Map<String, dynamic> payload) send,
  Map<String, dynamic> payload, {
  required String op,
}) async {
  try {
    return await send(payload);
  } catch (e) {
    if (!_isMissingColumnError(e)) rethrow;
    final reduced = _stripOptionalMediaColumns(payload);
    AppLogger.info(
        '⚠️ Remote $op: خادم بلا أعمدة وسائط اختيارية — تُعيد المحاولة بدونها (تظهر بعد تطبيق 0005/0008)');
    return await send(reduced);
  }
}

/// تنفيذ المصادر البعيدة فوق Supabase (PostgreSQL) — نفس واجهات
/// `remote_data_sources.dart` تمامًا: لا تغيير في المستودعات أو الشاشات.
///
/// - البوابة: أي نداء قبل التفعيل يرمي [SupabaseNotConfiguredException]
///   (التطبيق محلي 100%، والطابور يعيد المحاولة لاحقًا).
/// - العدّادات تُرفع عبر RPC `bump_counter` (SECURITY DEFINER) **فقط عند
///   الإدراج الفعلي** → إعادة المحاولة لا تضاعف العدّاد أبدًا.
/// - الحذف = tombstone (`is_deleted`) مطابقًا لسلوك SQLite المحلي.
abstract class _SupabaseRemoteBase {
  _SupabaseRemoteBase({SupabaseClient? client}) : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  /// العميل — يرمي SupabaseNotConfiguredException عند عدم التفعيل.
  SupabaseClient get _c => _clientOverride ?? SupabaseService().client;

  /// رفع عدّاد بجدول/عمود مصرَّح بهما في دالة SQL (migrations/0003).
  Future<void> _bump(String kind, String id, int delta) async {
    if (delta == 0) return;
    await _c.rpc('bump_counter', params: {
      'p_kind': kind,
      'p_id': id,
      'p_delta': delta,
    });
  }
}

// ==================== القصائد ====================

class SupabasePoemsRemote extends _SupabaseRemoteBase
    implements PoemsRemoteDataSource {
  SupabasePoemsRemote({super.client});

  @override
  Future<List<PoemModel>> getAllPoems({int limit = 20}) async {
    final rows = await _c
        .from('poems')
        .select()
        .eq('is_deleted', false)
        .order('created_at', ascending: false)
        .limit(limit);
    return rows.map(poemFromRow).toList();
  }

  @override
  Future<PoemModel?> getPoem(String poemId) async {
    final row =
        await _c.from('poems').select().eq('id', poemId).maybeSingle();
    if (row == null || row['is_deleted'] == true) return null;
    return poemFromRow(row);
  }

  @override
  Future<List<PoemModel>> getPoetPoems(String poetId, {int limit = 20}) async {
    final rows = await _c
        .from('poems')
        .select()
        .eq('poet_id', poetId)
        .eq('is_deleted', false)
        .order('created_at', ascending: false)
        .limit(limit);
    return rows.map(poemFromRow).toList();
  }

  @override
  Future<List<PoemModel>> searchPoems(String query, {int limit = 20}) async {
    final q = sanitizeSearchQuery(query);
    if (q.isEmpty) return [];
    final rows = await _c
        .from('poems')
        .select()
        .eq('is_deleted', false)
        .or('title.ilike.%$q%,content.ilike.%$q%,tags.ilike.%$q%')
        .order('created_at', ascending: false)
        .limit(limit);
    return rows.map(poemFromRow).toList();
  }

  @override
  Future<void> createPoem(PoemModel poem) async {
    // إدراج idempotent (ON CONFLICT DO NOTHING): إعادة المحاولة لا تعيد
    // الإنشاء ولا ترفع العدّاد مرتين — يُعاد فقط ما أُدرج فعليًا للتو
    final row = poemToRow(poem);
    final inserted = await _withOptionalMediaFallback(
      (payload) async => _c
          .from('poems')
          .upsert(payload, onConflict: 'id', ignoreDuplicates: true)
          .select('id'),
      row,
      op: 'createPoem',
    );
    if (inserted.isNotEmpty) {
      await _bump('user_poems', poem.poetId, 1);
    }
  }

  @override
  Future<void> updatePoem(PoemModel poem) async {
    final fields = poemUpdateFields(poem);
    await _withOptionalMediaFallback(
      (payload) async => _c
          .from('poems')
          .update(payload)
          .eq('id', poem.id)
          .eq('is_deleted', false),
      fields,
      op: 'updatePoem',
    );
  }

  @override
  Future<void> deletePoem(String poemId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _c.from('poems').update({
      'is_deleted': true,
      'deleted_at': now,
      'updated_at': now,
      'sync_status': 'synced',
    }).eq('id', poemId);
  }
}

// ==================== المستخدمون ====================

class SupabaseUsersRemote extends _SupabaseRemoteBase
    implements UsersRemoteDataSource {
  SupabaseUsersRemote({super.client});

  @override
  Future<UserModel?> getUser(String userId) async {
    final row = await _c
        .from('users')
        .select()
        .eq('id', userId)
        .eq('is_deleted', false)
        .maybeSingle();
    return row == null ? null : userFromRow(row);
  }

  @override
  Future<void> createUser(UserModel user) async {
    await _c
        .from('users')
        .upsert(userToRow(user), onConflict: 'id', ignoreDuplicates: true)
        .select('id');
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await _c
        .from('users')
        .update(userUpdateFields(user))
        .eq('id', user.id);
  }

  @override
  Future<List<UserModel>> searchUsers(String query, {int limit = 20}) async {
    final q = sanitizeSearchQuery(query);
    if (q.isEmpty) return [];
    final rows = await _c
        .from('users')
        .select()
        .eq('is_deleted', false)
        .or('name.ilike.%$q%,email.ilike.%$q%,username.ilike.%$q%')
        .order('name')
        .limit(limit);
    return rows.map(userFromRow).toList();
  }

  @override
  Future<List<UserModel>> listPoets({
    required String sort,
    required int limit,
    required int offset,
    String? school,
  }) async {
    final orderColumn = sort == 'active' ? 'poems_count' : 'created_at';
    final schoolSafe =
        school?.replaceAll(RegExp(r'[%_,()."]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
    var q = _c
        .from('users')
        .select()
        .eq('user_type', 'poet')
        .eq('is_deleted', false);
    if (schoolSafe.isNotEmpty) {
      q = q.ilike('poetic_schools', '%$schoolSafe%');
    }
    final rows = await q
        .order(orderColumn, ascending: false)
        .range(offset, offset + limit - 1);
    return rows.map((r) => userFromRow(Map<String, dynamic>.from(r as Map))).toList();
  }

  @override
  Future<UserModel?> findUserByUsername(String username) async {
    final q = sanitizeSearchQuery(username);
    if (q.isEmpty) return null;
    final rows = await _c
        .from('users')
        .select()
        .eq('is_deleted', false)
        .ilike('username', q)
        .limit(3);
    for (final r in rows) {
      final u = userFromRow(Map<String, dynamic>.from(r as Map));
      if ((u.username ?? '').toLowerCase() == q.toLowerCase()) return u;
    }
    return null;
  }
}

// ==================== التعليقات ====================

class SupabaseCommentsRemote extends _SupabaseRemoteBase
    implements CommentsRemoteDataSource {
  SupabaseCommentsRemote({super.client});

  @override
  Future<List<CommentModel>> getComments(String poemId) async {
    final rows = await _c
        .from('comments')
        .select('*, comment_likes(user_id)')
        .eq('poem_id', poemId)
        .eq('is_deleted', false)
        .order('created_at', ascending: true);
    return rows
        .map((r) => commentFromRow(Map<String, dynamic>.from(r)))
        .toList();
  }

  @override
  Future<void> addComment(CommentModel comment) async {
    final inserted = await _c
        .from('comments')
        .upsert(commentToRow(comment), onConflict: 'id',
            ignoreDuplicates: true)
        .select('id');
    if (inserted.isNotEmpty) {
      await _bump('poem_comments', comment.poemId, 1);
    }
  }

  @override
  Future<void> deleteComment(String poemId, String commentId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final updated = await _c
        .from('comments')
        .update({
          'is_deleted': true,
          'deleted_at': now,
          'updated_at': now,
          'sync_status': 'synced',
        })
        .eq('id', commentId)
        .eq('is_deleted', false)
        .select('id');
    if (updated.isNotEmpty && poemId.isNotEmpty) {
      await _bump('poem_comments', poemId, -1);
    }
  }

  @override
  Future<void> likeComment(
      String commentId, String poemId, String userId) async {
    final inserted = await _c
        .from('comment_likes')
        .upsert({
          'id': commentLikeRowId(commentId, userId),
          'comment_id': commentId,
          'user_id': userId,
          'created_at': DateTime.now().millisecondsSinceEpoch,
          'sync_status': 'synced',
        }, onConflict: 'comment_id,user_id', ignoreDuplicates: true)
        .select('id');
    if (inserted.isNotEmpty) {
      await _bump('comment_likes', commentId, 1);
    }
  }

  @override
  Future<void> unlikeComment(
      String commentId, String poemId, String userId) async {
    final deleted = await _c
        .from('comment_likes')
        .delete()
        .eq('comment_id', commentId)
        .eq('user_id', userId)
        .select('id');
    if (deleted.isNotEmpty) {
      await _bump('comment_likes', commentId, -1);
    }
  }
}

// ==================== التفاعلات ====================

class SupabaseInteractionsRemote extends _SupabaseRemoteBase
    implements InteractionsRemoteDataSource {
  SupabaseInteractionsRemote({super.client});

  Future<bool> _insertSet(String table, Map<String, dynamic> row) async {
    final inserted = await _c
        .from(table)
        .upsert(row, onConflict: 'user_id,poem_id', ignoreDuplicates: true)
        .select('id');
    return inserted.isNotEmpty;
  }

  Future<bool> _deleteSet(String table, String poemId, String userId) async {
    final deleted = await _c
        .from(table)
        .delete()
        .eq('poem_id', poemId)
        .eq('user_id', userId)
        .select('id');
    return deleted.isNotEmpty;
  }

  int _now() => DateTime.now().millisecondsSinceEpoch;

  @override
  Future<void> likePoem(String poemId, String userId) async {
    final inserted = await _insertSet('likes', {
      'id': likeRowId(poemId, userId),
      'user_id': userId,
      'poem_id': poemId,
      'created_at': _now(),
      'sync_status': 'synced',
    });
    if (inserted) await _bump('poem_likes', poemId, 1);
  }

  @override
  Future<void> unlikePoem(String poemId, String userId) async {
    final removed = await _deleteSet('likes', poemId, userId);
    if (removed) await _bump('poem_likes', poemId, -1);
  }

  @override
  Future<void> savePoem(String poemId, String userId) async {
    await _insertSet('saved_poems', {
      'id': savedRowId(poemId, userId),
      'user_id': userId,
      'poem_id': poemId,
      'created_at': _now(),
      'sync_status': 'synced',
    });
  }

  @override
  Future<void> unsavePoem(String poemId, String userId) async {
    await _deleteSet('saved_poems', poemId, userId);
  }

  @override
  Future<void> sharePoem(String poemId, String userId) async {
    final inserted = await _insertSet('shares', {
      'id': shareRowId(poemId, userId),
      'user_id': userId,
      'poem_id': poemId,
      'created_at': _now(),
      'sync_status': 'synced',
    });
    if (inserted) await _bump('poem_shares', poemId, 1);
  }

  @override
  Future<void> recordView(String poemId, String userId) async {
    final inserted = await _insertSet('views', {
      'id': viewRowId(poemId, userId),
      'user_id': userId,
      'poem_id': poemId,
      'created_at': _now(),
      'sync_status': 'synced',
    });
    if (inserted) await _bump('poem_views', poemId, 1);
  }

  @override
  Future<void> follow(String followerId, String followingId) async {
    final inserted = await _c
        .from('follows')
        .upsert({
          'id': followRowId(followerId, followingId),
          'follower_id': followerId,
          'following_id': followingId,
          'created_at': _now(),
          'sync_status': 'synced',
        }, onConflict: 'follower_id,following_id', ignoreDuplicates: true)
        .select('id');
    if (inserted.isNotEmpty) {
      await _bump('user_following', followerId, 1);
      await _bump('user_followers', followingId, 1);
    }
  }

  @override
  Future<void> unfollow(String followerId, String followingId) async {
    final deleted = await _c
        .from('follows')
        .delete()
        .eq('follower_id', followerId)
        .eq('following_id', followingId)
        .select('id');
    if (deleted.isNotEmpty) {
      await _bump('user_following', followerId, -1);
      await _bump('user_followers', followingId, -1);
    }
  }

  /// تعقيم قيمة ilike (تزيل محارف بناء or(...) وفرم LIKE) — لا حقن بناء.
  static String _likeSafe(String q) {
    var out = q.replaceAll(RegExp(r'[,()."*%_\\]'), ' ');
    out = out.replaceAll(RegExp(r'\s+'), ' ').trim();
    return out;
  }

  @override
  Future<List<RemoteFollowRow>> fetchFollowList({
    required String userId,
    required String direction,
    required int limit,
    required int offset,
    String query = '',
  }) async {
    final followColumn = direction == 'followers' ? 'following_id' : 'follower_id';
    final otherColumn = direction == 'followers' ? 'follower_id' : 'following_id';

    // 1) عند البحث: حدّد المستخدمين المطابقين أولًا (حد أقصى 200) — لا مسح شامل.
    List<String>? matchedIds;
    final safe = _likeSafe(query);
    if (safe.isNotEmpty) {
      final q = safe;
      final rows = await _c
          .from('users')
          .select('id')
          .or('name.ilike.%$q%,username.ilike.%$q%')
          .limit(200);
      matchedIds = (rows as List)
          .map((r) => '${Map<String, dynamic>.from(r as Map)['id']}')
          .toList();
      if (matchedIds.isEmpty) return const [];
    }

    // 2) صفحة العلاقات من الخادم (الأحدث أولًا)
    var sel = _c
        .from('follows')
        .select('follower_id,following_id,created_at')
        .eq(followColumn, userId);
    if (matchedIds != null) {
      sel = sel.inFilter(otherColumn, matchedIds);
    }
    final followRows = await sel
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    if (followRows.isEmpty) return const [];
    final otherIds = (followRows as List)
        .map((r) =>
            '${Map<String, dynamic>.from(r as Map)[otherColumn]}')
        .toList();

    // 3) ترطيب الهوية دفعة واحدة (لا N+1)
    final userRows =
        await _c.from('users').select().inFilter('id', otherIds);
    final byId = <String, UserModel>{};
    for (final r in (userRows as List)) {
      final m = userFromRow(Map<String, dynamic>.from(r as Map));
      byId[m.id] = m;
    }

    return [
      for (final r in followRows)
        () {
          final row = Map<String, dynamic>.from(r as Map);
          final other = '${row[otherColumn]}';
          return RemoteFollowRow(
            followerId: '${row['follower_id']}',
            followingId: '${row['following_id']}',
            createdAt: DateTime.fromMillisecondsSinceEpoch(
                (row['created_at'] as num?)?.toInt() ?? 0,
                isUtc: true),
            user: byId[other] ??
                UserModel(
                  id: other,
                  name: '',
                  email: '',
                  avatar: '',
                  userType: UserType.reader,
                  createdAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
                ),
          );
        }(),
    ];
  }
}

// ==================== الأرشيف الشعري ====================

class SupabaseArchiveRemote extends _SupabaseRemoteBase
    implements ArchiveRemoteDataSource {
  SupabaseArchiveRemote({super.client});

  /// ملاحظة: الواجهة بلا userId — الهوية من جلسة Supabase الحالية
  /// (نفس سلوك Firebase القديم: الخدمة كانت تعرف المستخدم الحالي).
  String get _authUserId {
    final uid = _c.auth.currentUser?.id;
    if (uid == null || uid.isEmpty) {
      throw StateError('لا جلسة سحابية — سجّل الدخول السحابي أولًا');
    }
    return uid;
  }

  @override
  Future<void> createNote(PoetryNote note) async {
    await _c
        .from('poetry_notes')
        .insert(noteToRow(note))
        .eq('id', note.id)
        .select('id');
  }

  @override
  Future<void> updateNote(PoetryNote note) async {
    await _c
        .from('poetry_notes')
        .update(noteUpdateFields(note))
        .eq('id', note.id)
        .eq('is_deleted', false);
  }

  @override
  Future<void> deleteNote(String noteId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _c.from('poetry_notes').update({
      'is_deleted': true,
      'deleted_at': now,
      'updated_at': now,
      'sync_status': 'synced',
    }).eq('id', noteId);
  }

  @override
  Future<List<PoetryNote>> getNotes() async {
    final rows = await _c
        .from('poetry_notes')
        .select()
        .eq('user_id', _authUserId)
        .eq('is_deleted', false)
        .order('updated_at', ascending: false);
    return rows.map(noteFromRow).toList();
  }
}

// ==================== الإشعارات ====================

class SupabaseNotificationsRemote extends _SupabaseRemoteBase
    implements NotificationsRemoteDataSource {
  SupabaseNotificationsRemote({super.client});

  @override
  Future<List<NotificationRemoteItem>> getNotifications(
      String userId) async {
    final rows = await _c
        .from('notifications')
        .select()
        .eq('recipient_id', userId)
        .order('created_at', ascending: false)
        .limit(50);
    return rows.map(notificationFromRow).toList();
  }
}

// ==================== الإعدادات ====================

class SupabaseSettingsRemote extends _SupabaseRemoteBase
    implements SettingsRemoteDataSource {
  SupabaseSettingsRemote({super.client});

  @override
  Future<Map<String, String>> getSettings(String userId) async {
    final rows =
        await _c.from('user_settings').select().eq('user_id', userId);
    return {
      for (final r in rows)
        '${r['key']}': '${r['value']}',
    };
  }

  @override
  Future<void> putSetting(String userId, String key, String value) async {
    await _c.from('user_settings').upsert({
      'user_id': userId,
      'key': key,
      'value': value,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
      'sync_status': 'synced',
    }, onConflict: 'user_id,key');
  }
}
