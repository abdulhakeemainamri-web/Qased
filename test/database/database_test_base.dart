import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:qased/core/database/app_database.dart';

/// قاعدة اختبار في الذاكرة (SQLite in-memory)
AppDatabase createTestDatabase() => AppDatabase.forTesting(NativeDatabase.memory());

/// قاعدة اختبار على ملف مؤقت — لاختبارات الاستمرارية بعد إعادة الفتح
/// (تستخدم dart:io مباشرة لتجنب قنوات المنصة في الاختبارات)
Future<({AppDatabase db, File file})> createFileTestDatabase(String name) async {
  final dir = await Directory.systemTemp.createTemp('qased_test_');
  final file = File(p.join(dir.path, 'qased_$name.db'));
  final db = AppDatabase.forTesting(NativeDatabase(file));
  return (db: db, file: file);
}

/// جلب SQL الإنشاء لجدول معيّن من sqlite_master
Future<String?> tableSql(AppDatabase db, String tableName) async {
  final rows = await db
      .customSelect(
        'SELECT sql FROM sqlite_master WHERE type = ? AND name = ?',
        variables: [Variable.withString('table'), Variable.withString(tableName)],
      )
      .getSingleOrNull();
  return rows?.read<String>('sql');
}

/// قائمة أسماء الجداول الموجودة
Future<List<String>> existingTables(AppDatabase db) async {
  final rows = await db
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
      )
      .get();
  return rows.map((r) => r.read<String>('name')).toList()..sort();
}

/// قائمة الفهارس الموجودة (يتضمن الفهارس الفريدة)
Future<List<String>> existingIndexes(AppDatabase db) async {
  final rows = await db
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'index' AND name NOT LIKE 'sqlite_%'",
      )
      .get();
  return rows.map((r) => r.read<String>('name')).toList()..sort();
}

/// محتوى ملف مؤقت يُحذف بعد الاختبار
void cleanupFile(File file) {
  for (final suffix in ['', '-wal', '-shm']) {
    final f = File('${file.path}$suffix');
    if (f.existsSync()) f.deleteSync();
  }
}
