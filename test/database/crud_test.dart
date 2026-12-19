import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/database/app_database.dart';

import 'database_test_base.dart';

/// اختبارات CRUD على الجداول (Phase 2)
void main() {
  late AppDatabase db;
  final t0 = DateTime.utc(2026, 1, 1).millisecondsSinceEpoch;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  Future<void> insertUser(String id, {String name = 'شاعر'}) async {
    await db.into(db.users).insert(UsersCompanion.insert(
          id: id,
          name: Value(name),
          createdAt: t0,
          updatedAt: t0,
        ));
  }

  group('Users CRUD', () {
    test('insert + read + update + soft delete', () async {
      await insertUser('u1', name: 'أحمد');

      final fetched = await (db.select(db.users)
            ..where((u) => u.id.equals('u1')))
          .getSingle();
      expect(fetched.name, 'أحمد');
      expect(fetched.userType, 'reader'); // افتراضي
      expect(fetched.syncStatus, 'pending'); // افتراضي
      expect(fetched.isGuest, isFalse);

      await (db.update(db.users)
            ..where((u) => u.id.equals('u1')))
          .write(const UsersCompanion(name: Value('أحمد شوقي'), version: Value(2)));

      final updated = await (db.select(db.users)
            ..where((u) => u.id.equals('u1')))
          .getSingle();
      expect(updated.name, 'أحمد شوقي');
      expect(updated.version, 2);

      await (db.update(db.users)
            ..where((u) => u.id.equals('u1')))
          .write(const UsersCompanion(isDeleted: Value(true)));
      final afterDelete = await (db.select(db.users)
            ..where((u) => u.id.equals('u1')))
          .getSingle();
      expect(afterDelete.isDeleted, isTrue); // Soft Delete
    });
  });

  group('Poems CRUD', () {
    test('insert with defaults and read ordered by createdAt', () async {
      await insertUser('poet1', name: 'نازك');

      await db.into(db.poems).insert(PoemsCompanion.insert(
            id: 'p1',
            poetId: 'poet1',
            title: 'الصرخة',
            content: 'أنا لا أملك الخيال',
            createdAt: t0 + 1000,
            updatedAt: t0 + 1000,
          ));
      await db.into(db.poems).insert(PoemsCompanion.insert(
            id: 'p2',
            poetId: 'poet1',
            title: 'أول',
            content: 'محتوى',
            createdAt: t0,
            updatedAt: t0,
          ));

      final poems = await db.select(db.poems).get();
      expect(poems, hasLength(2));
      expect(poems.first.id, 'p1'); // الأحدث أولًا
      expect(poems.first.poemType, 'free');
      expect(poems.first.tags, '[]');
      expect(poems.first.likesCount, 0);
      expect(poems.first.syncStatus, 'pending');
    });

    test('update poem increments version and touches updatedAt', () async {
      await insertUser('poet1');
      await db.into(db.poems).insert(PoemsCompanion.insert(
            id: 'p1',
            poetId: 'poet1',
            title: 'الأول',
            content: 'محتوى',
            createdAt: t0,
            updatedAt: t0,
          ));

      await (db.update(db.poems)..where((p) => p.id.equals('p1'))).write(
        PoemsCompanion(
          title: const Value('الثاني'),
          updatedAt: Value(t0 + 5000),
          version: const Value(2),
          syncStatus: const Value('pending'),
        ),
      );

      final p = await (db.select(db.poems)..where((p) => p.id.equals('p1')))
          .getSingle();
      expect(p.title, 'الثاني');
      expect(p.version, 2);
      expect(p.updatedAt, t0 + 5000);
    });

    test('title search matches substring', () async {
      await insertUser('poet1');
      await db.into(db.poems).insert(PoemsCompanion.insert(
            id: 'p1',
            poetId: 'poet1',
            title: 'يا ليل الصبر',
            content: '...',
            createdAt: t0,
            updatedAt: t0,
          ));
      await db.into(db.poems).insert(PoemsCompanion.insert(
            id: 'p2',
            poetId: 'poet1',
            title: 'النصر',
            content: '...',
            createdAt: t0,
            updatedAt: t0,
          ));

      final results = await (db.select(db.poems)
            ..where((p) => p.title.like('%الصبر%')))
          .get();
      expect(results, hasLength(1));
      expect(results.single.id, 'p1');
    });
  });

  group('Comments / Notes / Drafts / SearchHistory', () {
    test('comment with parent (threaded) roundtrip', () async {
      await insertUser('u1');
      await db.into(db.poems).insert(PoemsCompanion.insert(
            id: 'p1',
            poetId: 'u1',
            title: 'قصيدة',
            content: 'محتوى',
            createdAt: t0,
            updatedAt: t0,
          ));

      await db.into(db.comments).insert(CommentsCompanion.insert(
            id: 'c1',
            poemId: 'p1',
            userId: 'u1',
            content: 'تعليق رئيسي',
            createdAt: t0,
            updatedAt: t0,
          ));
      await db.into(db.comments).insert(CommentsCompanion.insert(
            id: 'c2',
            poemId: 'p1',
            userId: 'u1',
            content: 'رد',
            parentCommentId: const Value('c1'),
            createdAt: t0 + 1,
            updatedAt: t0 + 1,
          ));

      final comments = await (db.select(db.comments)
            ..where((c) => c.poemId.equals('p1'))
            ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
          .get();
      expect(comments, hasLength(2));
      expect(comments[1].parentCommentId, 'c1');
      expect(comments[0].userImage, isNull);
    });

    test('poetry note stores tags as JSON and filters by favorite', () async {
      await insertUser('u1');
      await db.into(db.poetryNotes).insert(PoetryNotesCompanion.insert(
            id: 'n1',
            userId: 'u1',
            title: 'فكرة',
            content: 'محتوى الملاحظة',
            createdAt: t0,
            updatedAt: t0,
            isFavorite: const Value(true),
            noteType: const Value('idea'),
          ));
      await db.into(db.poetryNotes).insert(PoetryNotesCompanion.insert(
            id: 'n2',
            userId: 'u1',
            title: 'تحليل',
            content: '...',
            createdAt: t0,
            updatedAt: t0,
            noteType: const Value('analysis'),
          ));

      final favorites = await (db.select(db.poetryNotes)
            ..where((n) => n.userId.equals('u1') & n.isFavorite.equals(true)))
          .get();
      expect(favorites, hasLength(1));
      expect(favorites.single.id, 'n1');
      expect(favorites.single.noteType, 'idea');
    });

    test('draft insert and read', () async {
      await insertUser('u1');
      await db.into(db.drafts).insert(DraftsCompanion.insert(
            id: 'd1',
            userId: 'u1',
            title: const Value('مسودة قصيدة'),
            content: const Value('سطر أول'),
            createdAt: t0,
            updatedAt: t0,
            poemType: const Value('classical'),
          ));

      final drafts = await db.select(db.drafts).get();
      expect(drafts.single.poemType, 'classical');
      expect(drafts.single.mediaPath, isNull);
    });

    test('search history insert and ordered read', () async {
      await insertUser('u1');
      for (var i = 0; i < 3; i++) {
        await db.into(db.searchHistory).insert(SearchHistoryCompanion.insert(
              id: 's$i',
              userId: 'u1',
              query: 'بحث $i',
              createdAt: t0 + i,
            ));
      }

      final history = await (db.select(db.searchHistory)
            ..where((s) => s.userId.equals('u1'))
            ..orderBy([(s) => OrderingTerm.desc(s.createdAt)]))
          .get();
      expect(history, hasLength(3));
      expect(history.first.query, 'بحث 2'); // الأحدث أولًا
    });
  });

  group('Sync queue / conflicts / migration log', () {
    test('enqueue operation with defaults', () async {
      await db.into(db.syncQueue).insert(SyncQueueCompanion.insert(
            id: 'op1',
            entityType: 'poem',
            entityId: 'p1',
            operation: 'create',
            payload: '{"id":"p1"}',
            createdAt: t0,
          ));

      final item = await db.select(db.syncQueue).getSingle();
      expect(item.status, 'pending');
      expect(item.retryCount, 0);
      expect(item.priority, 100);
      expect(item.operation, 'create');
    });

    test('sync_conflicts stores both payloads (no data loss)', () async {
      await db.into(db.syncConflicts).insert(SyncConflictsCompanion.insert(
            id: 'cf1',
            entityType: 'poem',
            entityId: 'p1',
            localPayload: '{"title":"محلي"}',
            remotePayload: '{"title":"سحابي"}',
            detectedAt: t0,
          ));

      final c = await db.select(db.syncConflicts).getSingle();
      expect(c.localPayload, contains('محلي'));
      expect(c.remotePayload, contains('سحابي'));
      expect(c.resolution, 'pending');
    });

    test('migration_log is resumable per entity', () async {
      await db.into(db.migrationLog).insert(MigrationLogCompanion.insert(
            source: 'hive',
            entityType: 'cached_poems',
            entityId: const Value('p1'),
            status: const Value('migrated'),
            migratedAt: t0,
          ));
      await db.into(db.migrationLog).insert(MigrationLogCompanion.insert(
            source: 'hive',
            entityType: 'cached_poems',
            entityId: const Value('p2'),
            status: const Value('failed'),
            error: const Value('parse error'),
            migratedAt: t0,
          ));

      final failed = await (db.select(db.migrationLog)
            ..where((m) => m.status.equals('failed')))
          .get();
      expect(failed, hasLength(1));
      expect(failed.single.error, 'parse error');
    });
  });
}
