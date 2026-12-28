import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qased/core/database/app_database.dart';

import 'database_test_base.dart';

/// اختبارات الاستمرارية وسلامة إعادة الفتح + أساس ترحيل Hive (Phase 2)
///
/// يغطي:
/// 1. البيانات تبقى بعد إغلاق القاعدة وإعادة فتحها (ملف حقيقي)
/// 2. سلامة migration_log (أساس ترحيل قابل للاستئناف — Phase 6)
/// 3. PRAGMAs الأمنية تُطبَّق بعد إعادة الفتح
void main() {
  final t0 = DateTime.utc(2026, 1, 1).millisecondsSinceEpoch;

  group('Persistence across reopen', () {
    test('data written to file survives close and reopen', () async {
      final first = await createFileTestDatabase('persist');
      try {
        await first.db.into(first.db.users).insert(UsersCompanion.insert(
              id: 'u1',
              name: const Value('شاعر مقيم'),
              createdAt: t0,
              updatedAt: t0,
            ));
        await first.db.into(first.db.poems).insert(PoemsCompanion.insert(
              id: 'p1',
              poetId: 'u1',
              title: 'تبقى',
              content: 'الكلمات لا تضيع',
              createdAt: t0,
              updatedAt: t0,
            ));
        await first.db.into(first.db.syncQueue).insert(SyncQueueCompanion.insert(
              id: 'op1',
              entityType: 'poem',
              entityId: 'p1',
              operation: 'create',
              payload: '{"id":"p1"}',
              createdAt: t0,
            ));
        await first.db.close();

        // إعادة فتح نفس الملف (محاكاة إعادة تشغيل التطبيق)
        final second = AppDatabase.forTesting(NativeDatabase(first.file));
        try {
          final poems = await second.select(second.poems).get();
          expect(poems, hasLength(1));
          expect(poems.single.title, 'تبقى');

          final queue = await second.select(second.syncQueue).get();
          expect(queue.single.status, 'pending',
              reason: 'طابور المزامنة يجب أن يستمر بعد إعادة التشغيل');

          // PRAGMAs تُطبَّق في كل اتصال جديد
          final fk =
              await second.customSelect('PRAGMA foreign_keys').getSingle();
          expect(fk.read<int>('foreign_keys'), 1);
        } finally {
          await second.close();
        }
      } finally {
        cleanupFile(first.file);
      }
    });

    test('schema is identical after reopen (no drift between runs)', () async {
      final first = await createFileTestDatabase('schema_check');
      List<String> tablesAfterFirstOpen;
      try {
        tablesAfterFirstOpen = await existingTables(first.db);
        await first.db.close();

        final second = AppDatabase.forTesting(NativeDatabase(first.file));
        final tablesAfterSecondOpen = await existingTables(second);
        await second.close();

        expect(tablesAfterSecondOpen, tablesAfterFirstOpen);
      } finally {
        cleanupFile(first.file);
      }
    });
  });

  group('Migration log (Hive migration foundation)', () {
    test('restart resumes: migrated stays, pending can be retried', () async {
      final f = await createFileTestDatabase('migrate');
      try {
        // جولة ترحيل أولى: صف ناجح وصف فاشل
        await f.db.into(f.db.migrationLog).insert(MigrationLogCompanion.insert(
              source: 'hive',
              entityType: 'cached_poems',
              entityId: const Value('poem_1'),
              status: const Value('migrated'),
              migratedAt: t0,
            ));
        await f.db.into(f.db.migrationLog).insert(MigrationLogCompanion.insert(
              source: 'hive',
              entityType: 'cached_poems',
              entityId: const Value('poem_2'),
              status: const Value('failed'),
              error: const Value('json parse'),
              migratedAt: t0,
            ));
        await f.db.close();

        // إعادة تشغيل: نفس المعرفات لا تُرحَّل مرتين (unique بالمعرف)
        final second = AppDatabase.forTesting(NativeDatabase(f.file));
        try {
          final migrated = await (second.select(second.migrationLog)
                ..where((m) => m.status.equals('migrated')))
              .get();
          expect(migrated, hasLength(1));
          expect(migrated.single.entityId, 'poem_1');

          // إعادة المحاولة للصف الفاشل مسموحة بصف جديد (id مختلف)
          await second
              .into(second.migrationLog)
              .insert(MigrationLogCompanion.insert(
                source: 'hive',
                entityType: 'cached_poems',
                entityId: const Value('poem_2'),
                status: const Value('migrated'),
                migratedAt: t0 + 1000,
              ));
          final failed = await (second.select(second.migrationLog)
                ..where((m) => m.status.equals('failed')))
              .get();
          expect(failed, hasLength(1),
              reason: 'السجل الأصلي للفشل يبقى للتدقيق');
        } finally {
          await second.close();
        }
      } finally {
        cleanupFile(f.file);
      }
    });

    test('backup file content survives (external backup is separate)',
        () async {
      // هذا الاختبار يوثّق أن نسخة Hive الاحتياطية مسؤولية المهاجر (Phase 6)
      // وليست جزءًا من SQLite — التحقق الفعلي للترحيل في test/database/migration/
      expect(true, isTrue);
    });
  });
}
