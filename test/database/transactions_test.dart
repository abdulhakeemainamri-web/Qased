import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/database/app_database.dart';

import 'database_test_base.dart';

/// اختبارات المعاملات (Transactions) — ذرّية العمليات المترابطة (Phase 2)
void main() {
  late AppDatabase db;
  final t0 = DateTime.utc(2026, 1, 1).millisecondsSinceEpoch;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  group('Atomicity', () {
    test('multi-row insert commits together', () async {
      await db.transaction(() async {
        await db.into(db.users).insert(UsersCompanion.insert(
              id: 'u1',
              createdAt: t0,
              updatedAt: t0,
            ));
        await db.into(db.poems).insert(PoemsCompanion.insert(
              id: 'p1',
              poetId: 'u1',
              title: 'ت',
              content: 'م',
              createdAt: t0,
              updatedAt: t0,
            ));
        await db.into(db.poems).insert(PoemsCompanion.insert(
              id: 'p2',
              poetId: 'u1',
              title: 'ت2',
              content: 'م2',
              createdAt: t0,
              updatedAt: t0,
            ));
      });

      expect(await db.select(db.users).get(), hasLength(1));
      expect(await db.select(db.poems).get(), hasLength(2));
    });

    test('failed transaction rolls back ALL changes', () async {
      var failed = false;
      try {
        await db.transaction(() async {
          await db.into(db.users).insert(UsersCompanion.insert(
                id: 'u1',
                createdAt: t0,
                updatedAt: t0,
              ));
          await db.into(db.poems).insert(PoemsCompanion.insert(
                id: 'p1',
                poetId: 'u1',
                title: 'ت',
                content: 'م',
                createdAt: t0,
                updatedAt: t0,
              ));
          // إلقاء خطأ بعد الكتابة — يجب التراجع الكامل
          throw StateError('intentional failure');
        });
      } on StateError {
        failed = true;
      }

      expect(failed, isTrue);
      expect(await db.select(db.users).get(), isEmpty,
          reason: 'يجب ألا يبقى مستخدم بعد فشل المعاملة');
      expect(await db.select(db.poems).get(), isEmpty,
          reason: 'يجب ألا تبقى قصيدة بعد فشل المعاملة');
    });

    test('constraint violation inside transaction rolls back siblings',
        () async {
      await db.into(db.users).insert(UsersCompanion.insert(
            id: 'existing',
            createdAt: t0,
            updatedAt: t0,
          ));

      try {
        await db.transaction(() async {
          await db.into(db.poems).insert(PoemsCompanion.insert(
                id: 'p_ok',
                poetId: 'existing',
                title: 'صحيحة',
                content: 'م',
                createdAt: t0,
                updatedAt: t0,
              ));
          // إعجاب أول (معتمد) — ثم محاولة إعجاب مكرر للكيان نفسه
          await db.into(db.likes).insert(LikesCompanion.insert(
                id: 'l1',
                userId: 'u1',
                poemId: 'p_ok',
                createdAt: t0,
              ));
          await db.into(db.likes).insert(LikesCompanion.insert(
                id: 'l2',
                userId: 'u1',
                poemId: 'p_ok',
                createdAt: t0,
              ));
        });
        fail('كان من المفترض أن تفشل المعاملة');
      } on SqliteException {
        // متوقع
      }

      expect(await db.select(db.poems).get(), isEmpty,
          reason: 'قصيدة داخل معاملة فاشلة يجب أن تُتراجع');
      expect(await db.select(db.likes).get(), isEmpty);
    });

    test('publishing a poem + enqueueing sync is one atomic unit', () async {
      // محاكاة: نشر قصيدة + تسجيل طابور مزامنة = معاملة واحدة
      await db.transaction(() async {
        await db.into(db.poems).insert(PoemsCompanion.insert(
              id: 'p_new',
              poetId: 'u1',
              title: 'جديدة',
              content: 'م',
              createdAt: t0,
              updatedAt: t0,
            ));
        await db.into(db.syncQueue).insert(SyncQueueCompanion.insert(
              id: 'op_1',
              entityType: 'poem',
              entityId: 'p_new',
              operation: 'create',
              payload: '{"id":"p_new"}',
              createdAt: t0,
              priority: const Value(30),
            ));
      });

      final poem = await db.select(db.poems).getSingle();
      final op = await db.select(db.syncQueue).getSingle();
      expect(poem.id, 'p_new');
      expect(op.entityId, 'p_new');
      expect(op.status, 'pending');
      expect(op.priority, 30);
    });
  });
}
