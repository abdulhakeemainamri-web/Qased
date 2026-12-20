import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/database/database_constants.dart';
import 'package:qased/core/data/datasources/local/base_local_data_source.dart';
import 'package:qased/core/data/mappers/entity_mappers.dart';
import 'package:qased/core/data/migration/legacy_store.dart';
import 'package:qased/core/models/comment_model.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/models/user_model.dart';
import 'package:qased/core/services/app_logger.dart';

/// نتائج جولة ترحيل واحدة
class MigrationSummary {
  int migrated = 0;
  int skipped = 0;
  int failed = 0;

  @override
  String toString() => 'migrated=$migrated skipped=$skipped failed=$failed';
}

/// ترحيل بيانات التخزين القديم (SharedPreferences + Hive) إلى SQLite —
/// **قابل للاستئناف**: كل صف يُسجَّل مصيره في `migration_log`
/// (source='hive' = أي تخزين محلي قديم)، وإعادة التشغيل تكمل من حيث توقفت
/// دون حذف أو إعادة لبيانات مرحَّلة بالفعل.
///
/// قواعد السلامة:
/// - البيانات الموجودة أصلًا في SQLite لا تُستبدل (الصف المحلي أولًا).
/// - الإدخالات التالفة تُسجَّل failed مع الخطأ ولا توقف الجولة.
/// - مفاتيح التفضيلات الجهازية (dark_mode...) تُسجَّل skipped — مكانها SP.
/// - لا يُحذف أي شيء من التخزين القديم (يبقى كسجل حتى يُستكمل الترحيل).
class LegacyDataMigrator extends BaseLocalDataSource {
  LegacyDataMigrator({
    required AppDatabase db,
    required this.store,
    this.currentUserId,
  }) : super(db);

  final LegacyStore store;

  /// المستخدم الحالي — مطلوب لأقسام recent_searches و settings
  /// (تُترك غير مسجَّلة لاستئنافها لاحقًا عند توفره)
  final String? currentUserId;

  // ==================== المفاتيح المعروفة ====================

  static const _kCachedPoems = 'cached_poems';
  static const _kCachedPoemsByPoet = 'cached_poems_by_poet_';
  static const _kCachedUser = 'cached_user_';
  static const _kCachedUsers = 'cached_users';
  static const _kCachedComments = 'cached_comments_';
  static const _kRecentSearches = 'recent_searches';
  static const _kPendingLikes = 'pending_likes';
  static const _kPendingSaves = 'pending_saves';
  static const _kPendingComments = 'pending_comments';
  static const _kSettingsSync = 'settings_sync_queue';
  static const _kCacheTimestamp = 'cache_timestamp_';

  /// تشغيل الترحيل الكامل — يعيد ملخص العدّادات
  Future<MigrationSummary> run() async {
    final data = store.dump();
    final s = MigrationSummary();

    await _migratePoems(data, s);
    await _migrateUsers(data, s);
    await _migrateComments(data, s);
    await _migrateRecentSearches(data, s);
    await _migratePendingLikes(data, s);
    await _migratePendingSaves(data, s);
    await _migratePendingComments(data, s);
    await _migratePendingSettings(data, s);
    await _skipRemaining(data, s);

    AppLogger.info('📦 Legacy migration: $s');
    return s;
  }

  // ==================== القصائد ====================

  Future<void> _migratePoems(
      Map<String, Object?> data, MigrationSummary s) async {
    for (final entry in data.entries) {
      final isMain = entry.key == _kCachedPoems;
      final isByPoet = entry.key.startsWith(_kCachedPoemsByPoet);
      if (!isMain && !isByPoet) continue;

      for (final item in await _jsonItems(entry.value, s, _kCachedPoems)) {
        if (item == null) continue;
        await _migrateOne(
          s,
          entityType: _kCachedPoems,
          entityId: () => '${item['id'] ?? ''}',
          work: () async {
            final model = PoemModel.fromJson(item);
            if (await _poemExists(model.id)) {
              await _log(_kCachedPoems, model.id, 'skipped');
              s.skipped++;
              return;
            }
            await db
                .into(db.poems)
                .insert(model.toCompanion(syncStatus: 'synced'));
            await _log(_kCachedPoems, model.id, 'migrated');
            s.migrated++;
          },
        );
      }
    }
  }

  // ==================== المستخدمون ====================

  Future<void> _migrateUsers(
      Map<String, Object?> data, MigrationSummary s) async {
    for (final entry in data.entries) {
      final isList = entry.key == _kCachedUsers;
      final isSingle = entry.key.startsWith(_kCachedUser);
      if (!isList && !isSingle) continue;

      for (final item in await _jsonItems(entry.value, s, _kCachedUsers)) {
        if (item == null) continue;
        await _migrateOne(
          s,
          entityType: _kCachedUsers,
          entityId: () => '${item['id'] ?? ''}',
          work: () async {
            final model = UserModel.fromJson(item);
            if (await _userExists(model.id)) {
              await _log(_kCachedUsers, model.id, 'skipped');
              s.skipped++;
              return;
            }
            await db
                .into(db.users)
                .insert(model.toCompanion(syncStatus: 'synced'));
            await _log(_kCachedUsers, model.id, 'migrated');
            s.migrated++;
          },
        );
      }
    }
  }

  // ==================== التعليقات المخزنة ====================

  Future<void> _migrateComments(
      Map<String, Object?> data, MigrationSummary s) async {
    for (final entry in data.entries) {
      if (!entry.key.startsWith(_kCachedComments)) continue;

      for (final item in await _jsonItems(entry.value, s, _kCachedComments)) {
        if (item == null) continue;
        await _migrateOne(
          s,
          entityType: _kCachedComments,
          entityId: () => '${item['id'] ?? ''}',
          work: () async {
            final model = _commentFromLegacy(item);
            if (await _commentExists(model.id)) {
              await _log(_kCachedComments, model.id, 'skipped');
              s.skipped++;
              return;
            }
            await db
                .into(db.comments)
                .insert(model.toCompanion(syncStatus: 'synced'));
            await _log(_kCachedComments, model.id, 'migrated');
            s.migrated++;
          },
        );
      }
    }
  }

  // ==================== سجل البحث ====================

  Future<void> _migrateRecentSearches(
      Map<String, Object?> data, MigrationSummary s) async {
    final value = data[_kRecentSearches];
    if (value is! List) return;
    final userId = currentUserId;
    if (userId == null) return; // يُترك لجولة قادمة بعد تسجيل الدخول
    if (!await _userExists(userId)) return;

    for (final raw in value) {
      final query = '$raw'.trim();
      if (query.isEmpty) continue;
      await _migrateOne(
        s,
        entityType: _kRecentSearches,
        entityId: () => query,
        work: () async {
          final existing = await (db.select(db.searchHistory)
                ..where((h) =>
                    h.userId.equals(userId) & h.query.equals(query)))
              .get();
          if (existing.isNotEmpty) {
            await _log(_kRecentSearches, query, 'skipped');
            s.skipped++;
            return;
          }
          await db.into(db.searchHistory).insert(
                SearchHistoryCompanion.insert(
                  id: BaseLocalDataSource.newId(),
                  userId: userId,
                  query: query,
                  createdAt: DateTime.now().millisecondsSinceEpoch,
                ),
              );
          await _log(_kRecentSearches, query, 'migrated');
          s.migrated++;
        },
      );
    }
  }

  // ==================== إعجابات معلقة ====================

  Future<void> _migratePendingLikes(
      Map<String, Object?> data, MigrationSummary s) async {
    final value = data[_kPendingLikes];
    if (value is! List) return;

    for (final raw in value) {
      final parts = '$raw'.split(':');
      if (parts.length < 3) {
        await _log(_kPendingLikes, '$raw', 'failed', error: 'صيغة غير متوقعة');
        s.failed++;
        continue;
      }
      final poemId = parts[0];
      final userId = parts[1];
      final isLike = parts[2] == 'true';
      final entityId = '$poemId:$userId';

      await _migrateOne(
        s,
        entityType: _kPendingLikes,
        entityId: () => entityId,
        work: () async {
          if (isLike) {
            final existing = await (db.select(db.likes)
                  ..where((l) =>
                      l.poemId.equals(poemId) & l.userId.equals(userId)))
                .get();
            if (existing.isEmpty) {
              await db.into(db.likes).insert(LikesCompanion.insert(
                    id: BaseLocalDataSource.newId(),
                    poemId: poemId,
                    userId: userId,
                    createdAt: DateTime.now().millisecondsSinceEpoch,
                  ));
            }
          }
          await enqueue(
            entityType: 'like',
            entityId: entityId,
            operation: isLike ? SyncOperation.create : SyncOperation.delete,
            payload: {'poemId': poemId, 'userId': userId},
            priority: SyncPriority.interactions,
            userId: userId,
          );
          await _log(_kPendingLikes, entityId, 'migrated');
          s.migrated++;
        },
      );
    }
  }

  // ==================== حفظات معلقة ====================

  Future<void> _migratePendingSaves(
      Map<String, Object?> data, MigrationSummary s) async {
    final value = data[_kPendingSaves];
    if (value is! List) return;

    for (final raw in value) {
      final parts = '$raw'.split(':');
      if (parts.length < 3) {
        await _log(_kPendingSaves, '$raw', 'failed', error: 'صيغة غير متوقعة');
        s.failed++;
        continue;
      }
      final poemId = parts[0];
      final userId = parts[1];
      final isSave = parts[2] == 'true';
      final entityId = '$poemId:$userId';

      await _migrateOne(
        s,
        entityType: _kPendingSaves,
        entityId: () => entityId,
        work: () async {
          if (isSave) {
            final existing = await (db.select(db.savedPoems)
                  ..where((sv) =>
                      sv.poemId.equals(poemId) & sv.userId.equals(userId)))
                .get();
            if (existing.isEmpty) {
              await db.into(db.savedPoems).insert(SavedPoemsCompanion.insert(
                    id: BaseLocalDataSource.newId(),
                    poemId: poemId,
                    userId: userId,
                    createdAt: DateTime.now().millisecondsSinceEpoch,
                  ));
            }
          }
          await enqueue(
            entityType: 'saved_poem',
            entityId: entityId,
            operation: isSave ? SyncOperation.create : SyncOperation.delete,
            payload: {'poemId': poemId, 'userId': userId},
            priority: SyncPriority.interactions,
            userId: userId,
          );
          await _log(_kPendingSaves, entityId, 'migrated');
          s.migrated++;
        },
      );
    }
  }

  // ==================== تعليقات معلقة ====================

  Future<void> _migratePendingComments(
      Map<String, Object?> data, MigrationSummary s) async {
    final value = data[_kPendingComments];
    if (value is! List) return;

    for (final raw in value) {
      final Map<String, dynamic> json;
      try {
        json = raw is String
            ? (jsonDecode(raw) as Map<String, dynamic>)
            : (raw as Map).cast<String, dynamic>();
      } catch (e) {
        await _log(_kPendingComments, null, 'failed', error: '$e');
        s.failed++;
        continue;
      }

      await _migrateOne(
        s,
        entityType: _kPendingComments,
        entityId: () => '${json['id'] ?? ''}',
        work: () async {
          final model = _commentFromLegacy(json);
          if (model.id.isEmpty) {
            await _log(_kPendingComments, null, 'failed',
                error: 'تعليق بلا معرّف');
            s.failed++;
            return;
          }
          final exists = await _commentExists(model.id);
          if (!exists) {
            await db
                .into(db.comments)
                .insert(model.toCompanion(syncStatus: 'pending'));
            // عدّاد محلي يعكس التعليق المُرحَّل (كما لو أُضيف للتو)
            await db.customUpdate(
              'UPDATE poems SET comments_count = comments_count + 1 WHERE id = ?',
              variables: [Variable.withString(model.poemId)],
              updates: {db.poems},
            );
          }
          await enqueue(
            entityType: 'comment',
            entityId: model.id,
            operation: SyncOperation.create,
            payload: _commentPayload(model),
            priority: SyncPriority.comments,
            userId: model.userId,
          );
          await _log(
              _kPendingComments, model.id, exists ? 'skipped' : 'migrated');
          if (exists) {
            s.skipped++;
          } else {
            s.migrated++;
          }
        },
      );
    }
  }

  // ==================== إعدادات معلقة ====================

  Future<void> _migratePendingSettings(
      Map<String, Object?> data, MigrationSummary s) async {
    final value = data[_kSettingsSync];
    if (value is! String || value.isEmpty) return;
    final userId = currentUserId;
    if (userId == null) return; // يُترك لجولة قادمة بعد تسجيل الدخول
    if (!await _userExists(userId)) return;

    final Map<String, dynamic> map;
    try {
      map = jsonDecode(value) as Map<String, dynamic>;
    } catch (e) {
      await _log(_kSettingsSync, null, 'failed', error: '$e');
      s.failed++;
      return;
    }

    for (final entry in map.entries) {
      final key = entry.key;
      final val = '${entry.value}';
      final entityId = '$userId:$key';
      await _migrateOne(
        s,
        entityType: _kSettingsSync,
        entityId: () => entityId,
        work: () async {
          final existing = await (db.select(db.userSettings)
                ..where((us) =>
                    us.userId.equals(userId) & us.key.equals(key)))
              .get();
          if (existing.isNotEmpty) {
            await _log(_kSettingsSync, entityId, 'skipped');
            s.skipped++;
            return;
          }
          await db.into(db.userSettings).insert(
                UserSettingsCompanion.insert(
                  userId: userId,
                  key: key,
                  value: val,
                  updatedAt: DateTime.now().millisecondsSinceEpoch,
                ),
              );
          await enqueue(
            entityType: 'settings',
            entityId: entityId,
            operation: SyncOperation.update,
            payload: {'userId': userId, 'key': key, 'value': val},
            priority: SyncPriority.settings,
            userId: userId,
          );
          await _log(_kSettingsSync, entityId, 'migrated');
          s.migrated++;
        },
      );
    }
  }

  // ==================== باقي المفاتيح ====================

  /// المفاتيح غير المعالجة: cache_timestamp_* + تفضيلات جهازية + مجهولة
  /// — تُسجَّل skipped (مكانها التخزين القديم، لا يُنقل شيء منها)
  Future<void> _skipRemaining(
      Map<String, Object?> data, MigrationSummary s) async {
    const handledPrefixes = [
      _kCachedPoemsByPoet,
      _kCachedUser,
      _kCachedComments,
      _kCacheTimestamp,
    ];
    const handledExact = {
      _kCachedPoems,
      _kCachedUsers,
      _kRecentSearches,
      _kPendingLikes,
      _kPendingSaves,
      _kPendingComments,
      _kSettingsSync,
    };

    for (final key in data.keys) {
      if (handledExact.contains(key)) continue;
      if (handledPrefixes.any(key.startsWith)) continue;
      // تفضيلات جهازية أو مفاتيح مجهولة — تبقى في مكانها
      await _log(key, null, 'skipped');
      s.skipped++;
    }
  }

  // ==================== أدوات ====================

  /// ينفذ العمل إذا لم يُرحَّل من قبل (gate عبر migration_log)
  /// ويحوّل أي خطأ إلى صف failed لا يوقف الجولة.
  Future<void> _migrateOne(
    MigrationSummary s, {
    required String entityType,
    required String Function() entityId,
    required Future<void> Function() work,
  }) async {
    String id;
    try {
      id = entityId();
    } catch (e) {
      await _log(entityType, null, 'failed', error: '$e');
      s.failed++;
      return;
    }
    try {
      if (await _isMigrated(entityType, id)) return; // مرحَّل — لا تكرار
      await db.transaction(() => work());
    } catch (e) {
      await _log(entityType, id.isEmpty ? null : id, 'failed', error: '$e');
      s.failed++;
      AppLogger.info('❌ Migration failed [$entityType/$id]: $e');
    }
  }

  Future<bool> _isMigrated(String entityType, String entityId) async {
    if (entityId.isEmpty) return false;
    final row = await (db.select(db.migrationLog)
          ..where((m) =>
              m.source.equals('hive') &
              m.entityType.equals(entityType) &
              m.entityId.equals(entityId) &
              m.status.equals('migrated'))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  Future<void> _log(
    String entityType,
    String? entityId,
    String status, {
    String? error,
  }) async {
    // لا نكرر نفس السجل (نفس المفتاح والحالة) عند إعادة التشغيل
    final cond = entityId == null
        ? db.migrationLog.entityId.isNull()
        : db.migrationLog.entityId.equals(entityId);
    final dup = await (db.select(db.migrationLog)
          ..where((m) =>
              m.source.equals('hive') &
              m.entityType.equals(entityType) &
              cond &
              m.status.equals(status))
          ..limit(1))
        .getSingleOrNull();
    if (dup != null) return;

    await db.into(db.migrationLog).insert(MigrationLogCompanion.insert(
          source: 'hive',
          entityType: entityType,
          entityId: entityId == null ? const Value(null) : Value(entityId),
          status: Value(status),
          error: error == null ? const Value(null) : Value(error),
          migratedAt: DateTime.now().millisecondsSinceEpoch,
        ));
  }

  /// تحويل تعليق من التخزين القديم — متسامح مع createdAt (String/ Timestamp
  /// محتمل) لأن CommentModel.fromJson يتطلب Timestamp من Firebase تحديدًا.
  CommentModel _commentFromLegacy(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] as String,
      poemId: json['poemId'] as String,
      userId: json['userId'] as String,
      userName: (json['userName'] as String?) ?? '',
      userImage: json['userImage'] as String?,
      content: json['content'] as String,
      createdAt: _legacyTime(json['createdAt']),
      likes: List<String>.from(json['likes'] as List? ?? const []),
      replies: const [],
    );
  }

  /// payload مسطَّح بدون Timestamp — jsonEncode آمن ومتوقع في معالج المزامنة
  Map<String, dynamic> _commentPayload(CommentModel m) => {
        'id': m.id,
        'poemId': m.poemId,
        'userId': m.userId,
        'userName': m.userName,
        'userImage': m.userImage,
        'content': m.content,
        'createdAt': m.createdAt.toIso8601String(),
        'likes': m.likes,
        'replies': <dynamic>[],
      };

  DateTime _legacyTime(Object? v) {
    if (v is String) return DateTime.tryParse(v) ?? DateTime.now();
    try {
      final d = (v as dynamic).toDate();
      if (d is DateTime) return d;
    } catch (_) {}
    return DateTime.now();
  }

  Future<bool> _poemExists(String id) async {
    final row = await (db.select(db.poems)
          ..where((p) => p.id.equals(id))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  Future<bool> _userExists(String id) async {
    final row = await (db.select(db.users)
          ..where((u) => u.id.equals(id))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  Future<bool> _commentExists(String id) async {
    final row = await (db.select(db.comments)
          ..where((c) => c.id.equals(id))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  /// عناصر JSON: قائمة نصوص (SharedPreferences) أو قائمة كائنات (Hive).
  /// العنصر التالف → null (يُسجَّل failed في هذا المكان نفسه).
  Future<List<Map<String, dynamic>?>> _jsonItems(
      Object? value, MigrationSummary s, String entityType) async {
    // قيمة مفردة (cached_user_<id>) أو قائمة (cached_poems ...)
    final items = <Object?>[];
    if (value is String) {
      items.add(value);
    } else if (value is List) {
      items.addAll(value);
    } else {
      return [];
    }
    final out = <Map<String, dynamic>?>[];
    for (final item in items) {
      try {
        if (item is String) {
          out.add(jsonDecode(item) as Map<String, dynamic>);
        } else if (item is Map) {
          out.add(item.cast<String, dynamic>());
        } else {
          out.add(null);
          await _log(entityType, null, 'failed', error: 'نوع غير متوقع');
          s.failed++;
        }
      } catch (e) {
        out.add(null);
        await _log(entityType, null, 'failed', error: '$e');
        s.failed++;
      }
    }
    return out;
  }
}
