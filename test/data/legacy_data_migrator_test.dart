import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/database/app_database.dart';
import 'package:qased/core/data/migration/legacy_data_migrator.dart';
import 'package:qased/core/data/migration/legacy_store.dart';
import 'package:qased/core/models/poem_model.dart';
import 'package:qased/core/models/user_model.dart';

import 'repository_test_base.dart';

void main() {
  late RepoTestEnv env;
  late InMemoryLegacyStore store;

  PoemModel poem(String id, {String title = 'عنوان'}) => PoemModel(
        id: id,
        poetId: 'poet-1',
        poetName: 'شاعر',
        title: title,
        content: 'محتوى $id',
        poemType: PoemType.free,
        createdAt: DateTime.utc(2026, 1, 1),
        tags: const [],
      );

  UserModel user(String id, {String name = 'مستخدم'}) => UserModel.fromJson({
        'id': id,
        'name': name,
        'email': '$id@mail.com',
      });

  /// JSON تعليق بصيغة التخزين القديم (createdAt نص ISO — لا Timestamp)
  Map<String, dynamic> commentJson(String id, {String poemId = 'p1'}) => {
        'id': id,
        'poemId': poemId,
        'userId': 'u9',
        'userName': 'معلّق',
        'userImage': null,
        'content': 'تعليق $id',
        'createdAt': '2026-01-02T00:00:00.000Z',
        'likes': <String>[],
        'replies': <dynamic>[],
      };

  LegacyDataMigrator migrator({String? userId}) =>
      LegacyDataMigrator(db: env.db, store: store, currentUserId: userId);

  Future<int> logCount(String status, {String? entityType}) async {
    final q = env.db.select(env.db.migrationLog)
      ..where((m) => m.status.equals(status));
    if (entityType != null) {
      q.where((m) => m.entityType.equals(entityType));
    }
    return (await q.get()).length;
  }

  setUp(() async {
    env = await RepoTestEnv.create();
    store = InMemoryLegacyStore({
      'cached_poems': [
        jsonEncode(poem('p1', title: 'الأول').toJson()),
        jsonEncode(poem('p2').toJson()),
      ],
      'cached_poems_by_poet_poet-9': [jsonEncode(poem('p3').toJson())],
      'cached_user_u9': jsonEncode(user('u9').toJson()),
      'cached_users': [jsonEncode(user('u8').toJson())],
      'cached_comments_p1': [jsonEncode(commentJson('c1'))],
      'recent_searches': ['قصيدة حب', 'أحمد شوقي'],
      'pending_likes': ['p1:user-1:true', 'p1:other:false'],
      'pending_saves': ['p1:user-1:true'],
      'pending_comments': [jsonEncode(commentJson('c2'))],
      'settings_sync_queue': '{"font_size":"18"}',
      'cache_timestamp_cached_poems': '1700000000000',
      'dark_mode': true,
    });
  });

  tearDown(() => env.dispose());

  group('الترحيل الكامل', () {
    test('ينقل القصائد والمستخدمين والتعليقات مع sync_status=synced',
        () async {
      final s = await migrator(userId: 'user-1').run();

      final poems = await env.db.select(env.db.poems).get();
      expect(poems.map((p) => p.id), containsAll(['p1', 'p2', 'p3']));
      expect(poems.every((p) => p.syncStatus == 'synced'), isTrue,
          reason: 'بيانات مخزنة = سحابية بالفعل');

      final users = await env.db.select(env.db.users).get();
      expect(users.map((u) => u.id), containsAll(['u9', 'u8']));

      final comments = await env.db.select(env.db.comments).get();
      expect(comments.map((c) => c.id), containsAll(['c1', 'c2']));
      expect(
        comments.firstWhere((c) => c.id == 'c1').syncStatus,
        'synced',
        reason: 'تعليقات مخزنة = سحابية',
      );
      expect(
        comments.firstWhere((c) => c.id == 'c2').syncStatus,
        'pending',
        reason: 'تعليق معلّق = بانتظار الرفع',
      );

      expect(s.failed, 0, reason: 'لا أخطاء في بيانات سليمة');
      expect(s.migrated, greaterThan(0));
    });

    test('السجلات المعلقة تتحول إلى صفوف + عمليات مزامنة', () async {
      await migrator(userId: 'user-1').run();

      // إعجاب: صف + عملية create
      final likes = await env.db.select(env.db.likes).get();
      expect(likes, hasLength(1), reason: 'الإعجاب true فقط ينشئ صفًا');
      expect(likes.single.userId, 'user-1');

      // حفظ: صف + عملية create
      final saves = await env.db.select(env.db.savedPoems).get();
      expect(saves, hasLength(1));

      // تعليق معلّق: صف pending + عدّاد + عملية create
      final c2 = await (env.db.select(env.db.comments)
            ..where((c) => c.id.equals('c2')))
          .getSingle();
      expect(c2.syncStatus, 'pending');
      final p1 = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('p1')))
          .getSingle();
      expect(p1.commentsCount, 1);

      // عمليات الطابور: إعجابان (create+delete) + حفظ + تعليق + إعداد
      final queue = await env.queueRows();
      expect(queue.where((q) => q.entityType == 'like'), hasLength(2));
      expect(queue.where((q) => q.entityType == 'saved_poem'), hasLength(1));
      expect(queue.where((q) => q.entityType == 'comment'), hasLength(1));
      expect(queue.where((q) => q.entityType == 'settings'), hasLength(1));
      final likeOps = queue.where((q) => q.entityType == 'like').toList();
      expect(likeOps.map((q) => q.operation),
          containsAll(['create', 'delete']));
    });

    test('سجل البحث والإعدادات تُرحَّل مع وجود المستخدم', () async {
      await migrator(userId: 'user-1').run();

      final searches = await env.db.select(env.db.searchHistory).get();
      expect(searches, hasLength(2));
      expect(searches.every((h) => h.userId == 'user-1'), isTrue);

      final settings = await env.db.select(env.db.userSettings).get();
      expect(settings.single.key, 'font_size');
      expect(settings.single.value, '18');
      expect(settings.single.syncStatus, 'pending');
    });

    test('cache_timestamp وتفضيلات الجهاز تُسجَّل skipped ولا تُنقل',
        () async {
      await migrator(userId: 'user-1').run();

      final skipped = await (env.db.select(env.db.migrationLog)
            ..where((m) =>
                m.status.equals('skipped') & m.entityType.equals('dark_mode')))
          .get();
      expect(skipped, hasLength(1));

      // لا صفوف إعدادات لمفتاح جهازي
      final settings = await env.db.select(env.db.userSettings).get();
      expect(settings.map((s) => s.key), isNot(contains('dark_mode')));
    });
  });

  group('قابلية الاستئناف', () {
    test('تشغيل ثانٍ: لا يكرر البيانات ولا سجلات migrated', () async {
      final first = await migrator(userId: 'user-1').run();
      final poemsAfterFirst = (await env.db.select(env.db.poems).get()).length;
      final migratedLogsFirst = await logCount('migrated');

      final second = await migrator(userId: 'user-1').run();
      final poemsAfterSecond = (await env.db.select(env.db.poems).get()).length;
      final migratedLogsSecond = await logCount('migrated');

      expect(second.migrated, 0, reason: 'كل شيء مرحَّل بالفعل');
      expect(poemsAfterSecond, poemsAfterFirst);
      expect(migratedLogsSecond, migratedLogsFirst,
          reason: 'لا تكرار لسجلات migrated');
      expect(first.migrated, greaterThan(0));
      // لا صفوف إعجاب مكررة
      expect((await env.db.select(env.db.likes).get()), hasLength(1));
    });

    test('مفتاح مرحَّل مسبقًا لا يُعاد (gate عبر migration_log)', () async {
      await env.db.into(env.db.migrationLog).insert(
            MigrationLogCompanion.insert(
              source: 'hive',
              entityType: 'cached_poems',
              entityId: const Value('p1'),
              status: const Value('migrated'),
              migratedAt: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      await migrator(userId: 'user-1').run();

      final p1 = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('p1')))
          .getSingleOrNull();
      expect(p1, isNull, reason: 'السجل يقول مرحَّل — لا يُعاد فتح المصدر');
      final p2 = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('p2')))
          .getSingleOrNull();
      expect(p2, isNotNull, reason: 'بقية العناصر تُرحَّل عاديًا');
    });

    test('الصف الموجود أصلًا في SQLite لا يُستبدل (محلي أولًا)', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await env.db.into(env.db.poems).insert(PoemsCompanion.insert(
            id: 'p1',
            poetId: 'local-poet',
            poetName: Value('محلي'),
            title: 'عنوان محلي حديث',
            content: 'محلي',
            poemType: Value('free'),
            createdAt: now,
            updatedAt: now,
          ));

      await migrator(userId: 'user-1').run();

      final p1 = await (env.db.select(env.db.poems)
            ..where((p) => p.id.equals('p1')))
          .getSingle();
      expect(p1.title, 'عنوان محلي حديث', reason: 'البيانات القديمة لا تطغى');
      final skipped = await (env.db.select(env.db.migrationLog)
            ..where((m) =>
                m.entityType.equals('cached_poems') &
                m.entityId.equals('p1') &
                m.status.equals('skipped')))
          .get();
      expect(skipped, hasLength(1));
    });
  });

  group('الأخطاء لا توقف الجولة', () {
    test('عنصر تالف يُسجَّل failed والباقي يُرحَّل', () async {
      store = InMemoryLegacyStore({
        'cached_poems': ['{json تالف'],
        'cached_users': [jsonEncode(user('u8').toJson())],
      });

      final s = await migrator().run();

      expect(s.failed, greaterThan(0));
      final failed = await (env.db.select(env.db.migrationLog)
            ..where((m) => m.status.equals('failed')))
          .get();
      expect(failed, isNotEmpty);
      expect(failed.first.error, isNotNull);
      // البقية نجحت
      expect(await (env.db.select(env.db.users)
            ..where((u) => u.id.equals('u8')))
          .getSingleOrNull(),
          isNotNull);
    });

    test('صيغة pending_likes خاطئة تُفشل وحدها', () async {
      store = InMemoryLegacyStore({
        // قصيدة يشير إليها الإعجاب (مفتاح خارجي)
        'cached_poems': [jsonEncode(poem('p1').toJson())],
        'pending_likes': ['سطر فاسد', 'p1:user-1:true'],
      });

      final s = await migrator().run();

      expect(s.failed, 1, reason: 'السطر الفاسد فقط');
      expect(s.migrated, 2, reason: 'القصيدة + الإعجاب السليم');
      expect(await env.db.select(env.db.likes).get(), hasLength(1));
    });
  });

  group('أقسام بلا مستخدم', () {
    test('بدون currentUserId: البحث والإعدادات تُترك لجولة قادمة', () async {
      final s = await migrator().run(); // بدون مستخدم
      expect(s.migrated, greaterThan(0), reason: 'بقية الأقسام تعمل');

      expect(await env.db.select(env.db.searchHistory).get(), isEmpty);
      expect(await env.db.select(env.db.userSettings).get(), isEmpty);
      // لم تُسجَّل أبدًا (تنتظر جولة بمستخدم)
      final searchLogs = await (env.db.select(env.db.migrationLog)
            ..where((m) => m.entityType.equals('recent_searches')))
          .get();
      expect(searchLogs, isEmpty);

      // جولة قادمة مع المستخدم تكملها
      final s2 = await migrator(userId: 'user-1').run();
      expect(await env.db.select(env.db.searchHistory).get(), hasLength(2));
      expect(s2.migrated, greaterThan(0));
    });
  });
}
