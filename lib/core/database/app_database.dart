import 'dart:io';

import 'package:drift/drift.dart';
import 'package:meta/meta.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database_tables/archive_tables.dart';
import 'database_tables/poems_tables.dart';
import 'database_tables/social_tables.dart';
import 'database_tables/sync_tables.dart';
import 'database_tables/users_tables.dart';
import 'migrations/migration_strategy.dart';

part 'app_database.g.dart';

/// قاعدة البيانات المحلية الأساسية — Local-First (SQLite عبر Drift)
///
/// جميع عمليات التطبيق (قراءة/كتابة/بحث/أرشفة) تمر من هنا عبر
/// طبقة Repositories (Phase 3) — لا تستدعيها الشاشات مباشرة.
///
/// قواعد التخزين:
/// - معرفات UUID نصية مشتركة مع PostgreSQL المستقبلي
/// - التواريخ epoch ms UTC (دقة المللي ثانية لعلاج LWW)
/// - الحذف Tombstone (is_deleted + deleted_at) — لا حذف فوري للبيانات
/// - الحذف الفعلي يمر بمعاملات ولديه قواعد cascade موثقة
@DriftDatabase(tables: [
  // المستخدمون والجلسات والإعدادات
  Users,
  LocalSessions,
  UserSettings,
  // القصائد والوسائط
  Poems,
  PoemMedia,
  // الاجتماعي
  Comments,
  CommentLikes,
  Likes,
  SavedPoems,
  Shares,
  Views,
  Follows,
  Notifications,
  // الأرشيف والمسودات والبحث
  PoetryNotes,
  Collections,
  CollectionPoems,
  Drafts,
  SearchHistory,
  // المزامنة والترحيل
  SyncQueue,
  SyncMetadata,
  SyncConflicts,
  MigrationLog,
])
class AppDatabase extends _$AppDatabase {
  /// إنشاء قاعدة حية (ملف qased.db داخل مجلد التطبيق)
  AppDatabase() : super(_openConnection());

  /// إنشاء للاختبارات (ذاكرة/ملف مؤقت)
  AppDatabase.forTesting(super.executor);

  static AppDatabase? _instance;

  /// نسخة واحدة للتطبيق (تُحقن عبر ServiceLocator في Phase 3)
  static AppDatabase get instance => _instance ??= AppDatabase();

  /// تصفير النسخة (للاختبارات وتبديل الإعدادات)
  static void resetInstance() {
    _instance = null;
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => QasedMigration.strategy(this);

  /// مسح الطابور بالكامل (للاختبارات فقط — لا يُستخدم في الإنتاج)
  @visibleForTesting
  Future<void> resetForTesting() => customStatement('DELETE FROM sync_queue');
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final path = p.join(dir.path, 'qased.db');
    // WAL لتحسين أداء القراءة المتزامنة مع الكتابة على الأجهزة
    return NativeDatabase.createInBackground(
      File(path),
      setup: (db) => db.execute('PRAGMA journal_mode = WAL'),
    );
  });
}
