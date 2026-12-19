import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/database/app_database.dart';

import 'database_test_base.dart';

/// اختبارات سلامة البيانات: القيود الفريدة، FK، CHECK، NOT NULL (Phase 2)
void main() {
  late AppDatabase db;
  final t0 = DateTime.utc(2026, 1, 1).millisecondsSinceEpoch;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  Future<void> seedPoem() async {
    await db.into(db.users).insert(UsersCompanion.insert(
          id: 'u1',
          name: const Value('شاعر'),
          createdAt: t0,
          updatedAt: t0,
        ));
    await db.into(db.poems).insert(PoemsCompanion.insert(
          id: 'p1',
          poetId: 'u1',
          title: 'قصيدة',
          content: 'محتوى',
          createdAt: t0,
          updatedAt: t0,
        ));
  }

  group('Unique constraints (Set semantics)', () {
    test('same user cannot like the same poem twice', () async {
      await seedPoem();
      await db.into(db.likes).insert(LikesCompanion.insert(
            id: 'l1',
            userId: 'u1',
            poemId: 'p1',
            createdAt: t0,
          ));

      // محاولة إعجاب مكرر بمعرّف مختلف — يجب أن يفشل
      await expectLater(
        db.into(db.likes).insert(LikesCompanion.insert(
              id: 'l2',
              userId: 'u1',
              poemId: 'p1',
              createdAt: t0 + 1,
            )),
        throwsA(isA<SqliteException>()),
      );

      final likes = await db.select(db.likes).get();
      expect(likes, hasLength(1));
    });

    test('same pair cannot follow twice', () async {
      await db.into(db.follows).insert(FollowsCompanion.insert(
            id: 'f1',
            followerId: 'a',
            followingId: 'b',
            createdAt: t0,
          ));
      await expectLater(
        db.into(db.follows).insert(FollowsCompanion.insert(
              id: 'f2',
              followerId: 'a',
              followingId: 'b',
              createdAt: t0,
            )),
        throwsA(isA<SqliteException>()),
      );
      // الترتيب المعاكس مسموح (a→b ≠ b→a)
      await db.into(db.follows).insert(FollowsCompanion.insert(
            id: 'f3',
            followerId: 'b',
            followingId: 'a',
            createdAt: t0,
          ));
      expect(await db.select(db.follows).get(), hasLength(2));
    });

    test('poem cannot be added to the same collection twice', () async {
      await seedPoem();
      await db.into(db.collections).insert(CollectionsCompanion.insert(
            id: 'col1',
            userId: 'u1',
            title: 'مفضلتي',
            createdAt: t0,
            updatedAt: t0,
          ));
      await db.into(db.collectionPoems)
          .insert(CollectionPoemsCompanion.insert(
            collectionId: 'col1',
            poemId: 'p1',
            addedAt: t0,
          ));
      await expectLater(
        db.into(db.collectionPoems).insert(CollectionPoemsCompanion.insert(
              collectionId: 'col1',
              poemId: 'p1',
              addedAt: t0 + 1,
            )),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('Check constraints', () {
    test('negative likesCount is rejected', () async {
      await seedPoem();
      await expectLater(
        db.into(db.poems).insert(PoemsCompanion.insert(
              id: 'p2',
              poetId: 'u1',
              title: 'x',
              content: 'y',
              createdAt: t0,
              updatedAt: t0,
              likesCount: const Value(-1),
            )),
        throwsA(isA<SqliteException>()),
      );
    });

    test('invalid poem_type is rejected', () async {
      await seedPoem();
      await expectLater(
        db.into(db.poems).insert(PoemsCompanion.insert(
              id: 'p2',
              poetId: 'u1',
              title: 'x',
              content: 'y',
              createdAt: t0,
              updatedAt: t0,
              poemType: const Value('bogus_type'),
            )),
        throwsA(isA<SqliteException>()),
      );
    });

    test('invalid sync status is rejected', () async {
      await seedPoem();
      await expectLater(
        db.into(db.poems).insert(PoemsCompanion.insert(
              id: 'p2',
              poetId: 'u1',
              title: 'x',
              content: 'y',
              createdAt: t0,
              updatedAt: t0,
              syncStatus: const Value('not_a_status'),
            )),
        throwsA(isA<SqliteException>()),
      );
    });

    test('negative retry_count in sync queue is rejected', () async {
      await expectLater(
        db.into(db.syncQueue).insert(SyncQueueCompanion.insert(
              id: 'op1',
              entityType: 'poem',
              entityId: 'p1',
              operation: 'create',
              payload: '{}',
              createdAt: t0,
              retryCount: const Value(-5),
            )),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('Foreign keys & cascades', () {
    test('deleting a poem cascades to comments, likes and media', () async {
      await seedPoem();
      await db.into(db.comments).insert(CommentsCompanion.insert(
            id: 'c1',
            poemId: 'p1',
            userId: 'u1',
            content: 'تعليق',
            createdAt: t0,
            updatedAt: t0,
          ));
      await db.into(db.likes).insert(LikesCompanion.insert(
            id: 'l1',
            userId: 'u1',
            poemId: 'p1',
            createdAt: t0,
          ));
      await db.into(db.poemMedia).insert(PoemMediaCompanion.insert(
            id: 'm1',
            poemId: 'p1',
            mediaType: 'audio',
            createdAt: t0,
            updatedAt: t0,
          ));

      await (db.delete(db.poems)..where((p) => p.id.equals('p1'))).go();

      expect(await db.select(db.comments).get(), isEmpty);
      expect(await db.select(db.likes).get(), isEmpty);
      expect(await db.select(db.poemMedia).get(), isEmpty);
      expect(await db.select(db.users).get(), hasLength(1)); // المستخدم سليم
    });

    test('deleting a user cascades to their sessions, notes and history',
        () async {
      await seedPoem();
      await db.into(db.localSessions).insert(LocalSessionsCompanion.insert(
            userId: 'u1',
            createdAt: t0,
            updatedAt: t0,
            authState: const Value('signed_in_cloud'),
          ));
      await db.into(db.searchHistory).insert(SearchHistoryCompanion.insert(
            id: 's1',
            userId: 'u1',
            query: 'بحث',
            createdAt: t0,
          ));

      await (db.delete(db.users)..where((u) => u.id.equals('u1'))).go();

      expect(await db.select(db.localSessions).get(), isEmpty);
      expect(await db.select(db.searchHistory).get(), isEmpty);
    });

    test('poem insert with unknown poet fails when FK on poet existed '
        '(poet_id intentionally has no FK — documented decision)', () async {
      await seedPoem();
      // poet_id بلا FK — قصيدة شاعر غير محلي مسموحة (Feed)
      await db.into(db.poems).insert(PoemsCompanion.insert(
            id: 'p_stranger',
            poetId: 'غير_محلي_999',
            title: 'قصيدة غريبة',
            content: '...',
            createdAt: t0,
            updatedAt: t0,
          ));
      expect(await db.select(db.poems).get(), hasLength(2));
    });
  });

  group('Nullability', () {
    test('required columns without value fail at insert', () async {
      await expectLater(
        db.into(db.poems).insert(PoemsCompanion.insert(
              id: 'p1',
              poetId: 'u1',
              title: 'بدون محتوى',
              content: 'x',
              createdAt: t0,
              updatedAt: t0,
            )),
        completes,
      );
      // title/content مطلوبة — حذفها عبر update عام لـ NULL مرفوض
      await expectLater(
        db.into(db.poems).insert(const PoemsCompanion(
          id: Value('p2'),
          poetId: Value('u1'),
          createdAt: Value(1),
          updatedAt: Value(1),
        )),
        throwsA(anything),
      );
    });
  });

  group('Sync queue partial unique index', () {
    Future<void> enqueue(String opId, {String status = 'pending'}) async {
      await db.into(db.syncQueue).insert(SyncQueueCompanion.insert(
            id: opId,
            entityType: 'poem',
            entityId: 'px',
            operation: 'update',
            payload: '{}',
            createdAt: t0,
            status: Value(status),
          ));
    }

    test('only one active (pending) op per entity+operation', () async {
      await enqueue('op1');
      await expectLater(enqueue('op2'), throwsA(isA<SqliteException>()));

      // بعد اكتمال الأولى — يُسمح بصف نشط جديد
      await (db.update(db.syncQueue)
            ..where((q) => q.id.equals('op1')))
          .write(const SyncQueueCompanion(
            status: Value('done'),
            sentAt: Value(1),
          ));
      await enqueue('op2');
      expect(await db.select(db.syncQueue).get(), hasLength(2));
    });

    test('different operations on same entity are both allowed', () async {
      await enqueue('op_create'); // operation=create? no — helper uses update
      // عملية مختلفة على نفس الكيان:
      await db.into(db.syncQueue).insert(SyncQueueCompanion.insert(
            id: 'op_delete',
            entityType: 'poem',
            entityId: 'px',
            operation: 'delete',
            payload: '{}',
            createdAt: t0 + 1,
          ));
      expect(await db.select(db.syncQueue).get(), hasLength(2));
    });
  });
}
