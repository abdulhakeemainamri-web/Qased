import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/database/app_database.dart';

import 'database_test_base.dart';

/// اختبارات إنشاء مخطط قاعدة البيانات (Phase 2 — Database Foundation)
void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  group('Database creation', () {
    // v2 = Phase 5: lastAttemptAt لجدول sync_queue (تأخير أُسّي)
    test('schemaVersion is 2', () {
      expect(db.schemaVersion, 2);
    });

    test('all 22 tables are created', () async {
      final tables = await existingTables(db);
      final expected = [
        'collection_poems',
        'collections',
        'comment_likes',
        'comments',
        'drafts',
        'follows',
        'likes',
        'local_sessions',
        'migration_log',
        'notifications',
        'poem_media',
        'poems',
        'poetry_notes',
        'saved_poems',
        'search_history',
        'shares',
        'sync_conflicts',
        'sync_metadata',
        'sync_queue',
        'user_settings',
        'users',
        'views',
      ];
      expect(tables, unorderedEquals(expected));
    });

    test('expected indexes are created', () async {
      final indexes = await existingIndexes(db);
      expect(
        indexes,
        containsAll([
          'idx_poems_poet_created',
          'idx_poems_created',
          'idx_poems_title',
          'idx_comments_poem_created',
          'idx_notifications_recipient',
          'idx_notes_user_updated',
          'idx_sync_queue_status_priority',
          'idx_sync_queue_active', // الفهرس الفريد الجزئي للطابور
        ]),
      );
    });

    test('sync_queue active index is partial and unique', () async {
      // PRAGMA index_list يعرض unique و partial لكل فهرس
      final rows = await db.customSelect("PRAGMA index_list('sync_queue')").get();
      final active = rows.firstWhere(
          (r) => r.read<String>('name') == 'idx_sync_queue_active');
      expect(active.read<int>('unique'), 1, reason: 'فهرس فريد');
      expect(active.read<int>('partial'), 1, reason: 'فهرس جزئي (WHERE)');

      final sql = await tableSql(db, 'sync_queue');
      expect(sql, isNotNull); // الجدول موجود
      final indexSql = await db.customSelect(
        "SELECT sql FROM sqlite_master WHERE type = 'index' AND name = 'idx_sync_queue_active'",
      ).getSingleOrNull();
      expect(indexSql!.read<String>('sql'), contains('WHERE'));
    });

    test('key columns have NOT NULL and CHECK constraints', () async {
      final poemsSql = await tableSql(db, 'poems');
      expect(poemsSql, isNotNull);
      expect(poemsSql!, contains('sync_status'));
      expect(poemsSql, contains('NOT NULL'));
      expect(poemsSql, contains('CHECK'));
      // قيد عدم السالب للعدّادات
      expect(poemsSql, contains('"likes_count" >= 0'));
      // قيود القوائم المنسقة
      expect(poemsSql, contains('"poem_type" IN (\'free\', \'classical\', \'prose\')'));
      expect(poemsSql, contains('"visibility" IN (\'public\', \'private\', \'followers\')'));
      expect(poemsSql, contains('"media_type" IN (\'none\', \'audio\', \'video\')'));
      expect(poemsSql, contains('DEFAULT'));
    });

    test('users table has enum checks and defaults', () async {
      final sql = await tableSql(db, 'users');
      expect(sql, isNotNull);
      expect(sql!, contains('"user_type" IN (\'poet\', \'reader\')'));
      expect(sql, contains('"sync_status" IN (\'pending\''));
      // لا أعمدة كلمات مرور إطلاقًا
      expect(sql.toLowerCase(), isNot(contains('password')));
      expect(sql.toLowerCase(), isNot(contains('credential')));
    });

    test('local_sessions has no password/secret columns', () async {
      final sql = await tableSql(db, 'local_sessions');
      expect(sql, isNotNull);
      expect(sql!.toLowerCase(), isNot(contains('password')));
      expect(sql, contains('"auth_state" IN (\'signed_in_cloud\''));
    });

    test('foreign keys are declared and enforced', () async {
      // 1) العلاقات معلنة في المخطط
      final fkRows = await db
          .customSelect("PRAGMA foreign_key_list('comments')")
          .get();
      expect(fkRows, isNotEmpty);
      expect(fkRows.first.read<String>('table'), 'poems');

      // 2) FK مفعّلة على الاتصال (beforeOpen)
      final pragma = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(pragma.read<int>('foreign_keys'), 1);
    });

    test('timestamps are stored as integers (epoch ms)', () async {
      final sql = await tableSql(db, 'poems');
      expect(sql, contains('"created_at" INTEGER'));
      expect(sql, contains('"updated_at" INTEGER'));
      // لا يوجد تخزين تواريخ كنص في المخطط
      expect(sql, isNot(contains('"created_at" TEXT')));
    });

    test('primary keys are TEXT uuid (no shared autoincrement)', () async {
      final sql = await tableSql(db, 'poems');
      expect(sql, contains('"id" TEXT NOT NULL'));
      expect(sql, isNot(contains('"id" INTEGER')));
      // migration_log وحده يستخدم ترقيمًا داخليًا (مسموح وموثق)
      final logSql = await tableSql(db, 'migration_log');
      expect(logSql, contains('"id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT'));
    });
  });
}
